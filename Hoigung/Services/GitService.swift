import Foundation

enum GitService {
    static func trees(in repository: Repository) throws -> [Worktree] {
        if let host = repository.host { return try SSHService.trees(host, in: repository.root) }
        return try trees(in: repository.root)
    }

    static func validate(_ card: Card, tree: Worktree, host: RemoteHost?) throws {
        guard card.hostId == host?.id, card.location == tree.id, card.branch == tree.branch,
            card.repositoryRoot == nil || card.repositoryRoot == tree.repository
        else { throw AppError(String(localized: "The worktree has changed. Select it again.")) }
        let current: [Worktree]
        if let host {
            try SSHService.check(card, on: host)
            current = try SSHService.trees(host, in: tree.repository)
        } else {
            try check(card)
            current = try trees(in: tree.repository)
        }
        guard current.contains(tree) else {
            throw AppError(String(localized: "This worktree now belongs to a different repository. Refresh the list."))
        }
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
