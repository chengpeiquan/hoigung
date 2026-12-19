import Foundation

enum GitService {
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
        let records = try git(root, ["worktree", "list", "--porcelain", "-z"]).components(separatedBy: "\0\0")
        return records.compactMap { record in
            let fields = record.components(separatedBy: "\0")
            let prefix = "branch refs/heads/"
            guard let first = fields.first, first.hasPrefix("worktree "),
                let reference = fields.first(where: { $0.hasPrefix(prefix) }),
                !fields.contains(where: { $0.hasPrefix("prunable") })
            else { return nil }
            return Worktree(
                path: String(first.dropFirst(9)), branch: String(reference.dropFirst(prefix.count)), repository: root)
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
