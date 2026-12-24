import Foundation

enum GitService {
    static func trees(in repository: Repository) throws -> [Worktree] {
        if let host = repository.host { return try SSHService.trees(host, in: repository.root) }
        let local: [Worktree]
        if repository.isSubmodule {
            let root = repository.root
            var branch = try git(root, ["rev-parse", "--abbrev-ref", "HEAD"]).trimmingCharacters(in: .newlines)
            if branch == "HEAD" {
                branch = "@" + (try git(root, ["rev-parse", "HEAD"])).trimmingCharacters(in: .newlines)
            }
            local = [Worktree(path: root, branch: branch, repository: root)]
        } else {
            local = try trees(in: repository.root)
        }
        return local.map { item in
            var tree = item
            tree.projectRoot = repository.project?.root
            return tree
        }
    }

    static func validate(_ card: Card, tree: Worktree, host: RemoteHost?, repository: Repository? = nil) throws {
        guard card.hostId == host?.id, card.location == tree.id, card.branch == tree.branch,
            card.repositoryRoot == nil || card.repositoryRoot == tree.repository
        else { throw AppError(String(localized: "The worktree has changed. Select it again.")) }
        let current: [Worktree]
        if let host {
            try SSHService.check(card, on: host)
            current = try SSHService.trees(host, in: tree.repository)
        } else if let repository, repository.isSubmodule {
            guard try git(card.path, ["rev-parse", "--show-toplevel"]) == card.path + "\n" else {
                throw AppError(String(localized: "Worktree unavailable"))
            }
            current = try trees(in: repository)
        } else {
            try check(card)
            current = try trees(in: tree.repository)
        }
        guard current.contains(where: { $0.id == tree.id && $0.branch == tree.branch && $0.repository == tree.repository }) else {
            throw AppError(String(localized: "This worktree now belongs to a different repository. Refresh the list."))
        }
    }

    static func validateSelection(_ card: Card, tree: Worktree, repositories: [Repository]) throws -> RemoteHost? {
        let host = try CodexService.registeredHost(for: card)
        guard let primary = repositories.first(where: { $0.root == tree.repository && $0.host == host }) else {
            throw AppError(String(localized: "Project unavailable. Check the project in Codex and refresh."))
        }
        try validate(card, tree: tree, host: host, repository: primary)
        guard !card.links.isEmpty else { return host }
        var used = Set([primary.root])
        for link in card.links {
            guard host == nil, let project = primary.project, used.insert(link.repository).inserted,
                let repo = repositories.first(where: { $0.host == nil && $0.root == link.repository && $0.project == project }),
                let linked = try trees(in: repo).first(where: { LinkedWorktree($0) == link }) else {
                throw AppError(String(localized: "Check the linked worktree and its branch.") + "\n" + link.path)
            }
            let target = Card(path: link.path, branch: link.branch, repositoryRoot: link.repository)
            try validate(target, tree: linked, host: nil, repository: repo)
        }
        return host
    }

    static func git(_ directory: String, _ arguments: [String]) throws -> String {
        let (task, output) = try ProcessRunner.run("/usr/bin/git", ["-C", directory] + arguments)
        let data = try output.readToEnd() ?? Data()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else {
            throw AppError(String(localized: "Could not read Git repository: \(directory)"))
        }
        return String(decoding: data, as: UTF8.self)
    }

    static func trees(in root: String) throws -> [Worktree] {
        try parseTrees(git(root, ["worktree", "list", "--porcelain", "-z"]), repository: root)
    }

    static func parseTrees(_ listing: String, repository: String, hostId: String? = nil) -> [Worktree] {
        let records = listing.components(separatedBy: "\0\0")
        return records.compactMap { record in
            let fields = record.components(separatedBy: "\0")
            let prefix = "branch refs/heads/"
            guard let first = fields.first, first.hasPrefix("worktree "),
                let reference = fields.first(where: { $0.hasPrefix(prefix) }),
                !fields.contains(where: { $0.hasPrefix("prunable") })
            else { return nil }
            return Worktree(
                path: String(first.dropFirst(9)), branch: String(reference.dropFirst(prefix.count)), repository: repository, hostId: hostId)
        }
    }

    static func check(_ card: Card) throws {
        let result = try git(card.path, ["rev-parse", "--show-toplevel", "--abbrev-ref", "HEAD"])
        guard result == "\(card.path)\n\(card.branch)\n", card.branch != "HEAD" else {
            throw AppError(
                String(localized: "The worktree or branch has changed. Refresh and check the card before opening it."))
        }
    }
}
