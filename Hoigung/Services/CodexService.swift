import Foundation

enum CodexService {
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

    static func repositories() throws -> [Repository] {
        let rows = try CodexClient.rows(method: "project/list", params: ["limit": 100], paginate: true)
        var result: [Repository] = []
        var seen: Set<String> = []
        for row in rows {
            guard let name = row["name"] as? String, let roots = row["roots"] as? [[String: Any]] else { continue }
            for entry in roots {
                guard let path = entry["path"] as? String, path.hasPrefix("/"),
                    FileManager.default.fileExists(atPath: URL(filePath: path).appending(path: ".git").path),
                    let listing = try? GitService.git(path, ["worktree", "list", "--porcelain", "-z"]),
                    let first = listing.split(separator: "\0").first, first.hasPrefix("worktree ")
                else { continue }
                let root = String(first.dropFirst(9))
                guard seen.insert(root).inserted else { continue }
                let label = roots.count > 1 ? "\(name) · \(URL(filePath: root).lastPathComponent)" : name
                result.append(Repository(root: root, name: label))
            }
        }
        return result
    }

    static func history(_ paths: [String], trees: [Worktree], cards: [Card], template: String) throws -> [Conversation] {
        guard !paths.isEmpty else { return [] }
        let requested = Set(paths)
        let roots = Set(trees.filter { requested.contains($0.path) }.map(\.repository))
        var openings: [String: [String: String]] = [:]
        if template.contains("{{worktree}}") || template.contains("{{path}}") {
            let workspaces = Dictionary(uniqueKeysWithValues: trees.map { ($0.path, $0.repository) })
            for card in cards {
                guard let root = workspaces[card.path], roots.contains(root), root != card.path,
                    let opening = try? PromptTemplate.opening(card, template: template, workspace: root)
                else { continue }
                openings[root, default: [:]][opening] = card.path
            }
        }
        let params: [String: Any] = [
            "cwd": requested.union(roots).sorted(), "limit": 100, "sortKey": "updated_at", "useStateDbOnly": true,
            "modelProviders": [], "sourceKinds": ["appServer", "cli", "vscode"],
        ]
        return try CodexClient.rows(method: "thread/list", params: params).compactMap { row in
            guard let cwd = row["cwd"] as? String,
                let path = historyPath(
                    cwd: cwd, preview: row["preview"] as? String ?? "", paths: requested, trees: trees,
                    openings: openings[cwd] ?? [:]),
                let identifier = row["id"] as? String, UUID(uuidString: identifier) != nil
            else { return nil }
            let title = row["name"] as? String ?? row["preview"] as? String ?? ""
            return Conversation(
                id: identifier, title: title.isEmpty ? String(localized: "Untitled Chat") : String(title.prefix(200)),
                path: path,
                updated: Date(timeIntervalSince1970: row["updatedAt"] as? Double ?? 0))
        }
    }
}
