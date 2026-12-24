import Foundation

enum CodexService {
    private static func settings(keys: [String]) throws -> [String: String] {
        let home = ProcessInfo.processInfo.environment["CODEX_HOME"].map { URL(filePath: $0) }
            ?? URL.homeDirectory.appending(path: ".codex")
        let url = home.appending(path: ".codex-global-state.sqlite")
        guard FileManager.default.fileExists(atPath: url.path) else { return [:] }
        let query = """
            SELECT key, value FROM settings WHERE scope = 'global'
            AND key IN (\(keys.map { "'\($0)'" }.joined(separator: ",")));
            """
        let (task, output) = try ProcessRunner.run("/usr/bin/sqlite3", ["-readonly", "-json", url.path, query])
        let data = try output.readToEnd() ?? Data()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else {
            throw AppError(String(localized: "Could not read SSH projects from Codex."))
        }
        guard !data.isEmpty else { return [:] }
        let rows = try JSONDecoder().decode([[String: String]].self, from: data)
        var result: [String: String] = [:]
        for row in rows {
            if let key = row["key"] { result[key] = row["value"] }
        }
        return result
    }

    static func remoteRepositories() throws -> [Repository] {
        guard ProcessInfo.processInfo.environment["HOIGUNG_SKIP_CODEX_DISCOVERY"] != "1" else { return [] }
        let settings = try settings(keys: ["codex-managed-remote-connections", "remote-projects"])
        func entries(_ key: String) throws -> [[String: Any]] {
            guard let value = settings[key] else { return [] }
            return try JSONSerialization.jsonObject(with: Data(value.utf8)) as? [[String: Any]] ?? []
        }
        let hosts = try entries("codex-managed-remote-connections").compactMap { row -> RemoteHost? in
            guard let id = row["hostId"] as? String, id.hasPrefix("remote-ssh-codex-managed:"),
                let name = row["displayName"] as? String, let hostName = row["hostname"] as? String,
                !name.isEmpty, !hostName.isEmpty,
                row["source"] as? String == "codex-managed"
            else { return nil }
            return RemoteHost(id: id, name: name, hostName: hostName, port: row["sshPort"] as? Int,
                sshAlias: row["alias"] as? String)
        }
        var seen: Set<String> = []
        return try entries("remote-projects").compactMap { project in
            guard let hostID = project["hostId"] as? String, let host = hosts.first(where: { $0.id == hostID }),
                let root = project["remotePath"] as? String, root.hasPrefix("/") else { return nil }
            let label = (project["label"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let name = label.isEmpty ? URL(filePath: root).lastPathComponent : label
            let repository = Repository(root: root, name: name, host: host)
            return seen.insert(repository.id).inserted ? repository : nil
        }
    }

    static func registeredHost(for card: Card) throws -> RemoteHost? {
        guard let hostID = card.hostId else { return nil }
        guard let root = card.repositoryRoot,
            let host = try remoteRepositories().first(where: { $0.host?.id == hostID && $0.root == root })?.host
        else { throw AppError(String(localized: "The remote SSH host is unavailable. Check the connection in Codex.")) }
        return host
    }

    static func remoteDraft(_ card: Card, host: RemoteHost, workspace: String, template: String) throws -> URL {
        guard card.hostId == host.id, workspace == card.path || workspace == card.repositoryRoot,
            try remoteRepositories().contains(where: { $0.host == host && $0.root == workspace }) else {
            throw AppError(String(localized: "The remote SSH host is unavailable. Check the connection in Codex."))
        }
        let prompt = try PromptTemplate.opening(card, template: template, workspace: workspace)
        let client = try CodexClient(host: host)
        let result = try client.request("thread/start", params: ["cwd": workspace, "ephemeral": false])
        guard let thread = result["thread"] as? [String: Any], thread["cwd"] as? String == workspace,
            let identifier = thread["id"] as? String, UUID(uuidString: identifier) != nil
        else { throw AppError(String(localized: "Could not create a chat link.")) }
        _ = try client.request("thread/name/set", params: ["threadId": identifier, "name": card.name])
        return try PromptTemplate.chatLink(threadID: identifier, hostID: host.id, prompt: prompt)
    }

    static func historyPath(
        cwd: String, preview: String, paths: Set<String>, trees: [Worktree], openings: [String: String] = [:]
    ) -> String? {
        if let tree = PromptTemplate.matchingWorktree(in: preview, workspace: cwd, trees: trees) {
            return paths.contains(tree.path) ? tree.path : nil
        }
        let matches = openings.keys.filter { preview == $0 || preview.hasPrefix($0 + "\n") }
        if let opening = matches.max(by: { $0.count < $1.count }), let path = openings[opening] {
            return paths.contains(path) ? path : nil
        }
        return paths.contains(cwd) ? cwd : nil
    }

    static func localProjects() throws -> [CodexProject] {
        let rows = try CodexClient.rows(method: "project/list", params: ["limit": 100], paginate: true)
        let stored = try? settings(keys: ["local-projects"])["local-projects"]
        let desktop = stored.flatMap { try? JSONSerialization.jsonObject(with: Data($0.utf8)) as? [String: Any] }
        return ProjectDiscovery.projects(rows: rows, desktop: desktop)
    }

    static func repositories() throws -> [Repository] {
        try ProjectDiscovery.repositories(in: localProjects())
    }

    static func localDraft(_ card: Card, repository: Repository, template: String, direct: Bool) throws -> URL {
        let projects = try localProjects()
        let owner = try ProjectDiscovery.owner(of: repository, projects: projects)
        if !card.links.isEmpty {
            for root in [repository.root] + card.links.map(\.repository) {
                let closest = projects.filter { root == $0.root || root.hasPrefix($0.root + "/") }
                    .max { $0.root.count < $1.root.count }
                guard closest == owner else {
                    throw AppError(String(localized: "Project unavailable. Check the project in Codex and refresh."))
                }
            }
        }
        let target = direct && card.links.isEmpty ? projects.first { $0.root == card.path } ?? owner : owner
        return try PromptTemplate.draft(card, template: template, workspace: target.root, projectID: target.desktopID)
    }

    static func history(_ selection: [Card], trees: [Worktree], cards: [Card], template: String) async
        -> (rows: [Conversation], errors: [String])
    {
        await withTaskGroup(of: ([Conversation], String?).self) { group in
            for (hostID, subset) in Dictionary(grouping: selection, by: \.hostId) {
                group.addTask {
                    do {
                        var host: RemoteHost?
                        if let hostID {
                            let registered = try remoteRepositories().filter { $0.host?.id == hostID }
                            let roots = Set(registered.map(\.root))
                            guard let current = registered.first?.host,
                                subset.allSatisfy({ $0.repositoryRoot.map(roots.contains) == true })
                            else { throw AppError(String(localized: "The remote SSH host is unavailable. Check the connection in Codex.")) }
                            host = current
                        }
                        return (try history(subset, trees: trees, cards: cards, template: template, host: host), nil)
                    } catch { return ([], error.localizedDescription) }
                }
            }
            var rows: [Conversation] = []
            var errors: [String] = []
            for await (items, failure) in group {
                rows += items
                if let failure { errors.append(failure) }
            }
            return (rows.sorted { $0.updated > $1.updated }, errors)
        }
    }

    private static func history(_ selection: [Card], trees: [Worktree], cards: [Card], template: String, host: RemoteHost?) throws -> [Conversation] {
        let requested = Set(selection.filter { $0.hostId == host?.id }.map(\.path))
        guard !requested.isEmpty else { return [] }
        let trees = trees.filter { $0.hostId == host?.id }
        let roots = Set(trees.filter { requested.contains($0.path) }.flatMap { [$0.repository, $0.workspace] })
        var openings: [String: [String: String]] = [:]
        if template.contains("{{worktree}}") || template.contains("{{path}}") {
            let workspaces = Dictionary(grouping: trees, by: \.path)
            for card in cards where card.hostId == host?.id {
                guard let tree = workspaces[card.path]?.first(where: { card.repositoryRoot == nil || $0.repository == card.repositoryRoot }) else { continue }
                for root in Set([tree.repository, tree.workspace]) where roots.contains(root) && root != card.path {
                    guard let opening = try? PromptTemplate.opening(card, template: template, workspace: root), !opening.isEmpty else { continue }
                    openings[root, default: [:]][opening] = card.path
                }
            }
        }
        let params: [String: Any] = [
            "cwd": requested.union(roots).sorted(), "limit": 100, "sortKey": "updated_at", "useStateDbOnly": true,
            "modelProviders": [], "sourceKinds": ["appServer", "cli", "vscode"],
        ]
        return try CodexClient.rows(method: "thread/list", params: params, host: host).compactMap { row in
            guard let cwd = row["cwd"] as? String,
                let path = historyPath(
                    cwd: cwd, preview: row["preview"] as? String ?? "", paths: requested, trees: trees,
                    openings: openings[cwd] ?? [:]),
                let identifier = row["id"] as? String, UUID(uuidString: identifier) != nil
            else { return nil }
            let title = row["name"] as? String ?? row["preview"] as? String ?? ""
            return Conversation(
                threadID: identifier, title: title.isEmpty ? String(localized: "Untitled Chat") : String(title.prefix(200)),
                path: path,
                updated: Date(timeIntervalSince1970: row["updatedAt"] as? Double ?? 0), hostId: host?.id, hostName: host?.name)
        }
    }
}
