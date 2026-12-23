import Foundation

enum SSHService {
    static func arguments(_ host: RemoteHost, remoteCommand: String) throws -> [String] {
        try host.validate()
        var args = [
            "-T", "-o", "BatchMode=yes", "-o", "ConnectTimeout=8", "-o", "ClearAllForwardings=yes",
            "-o", "StrictHostKeyChecking=yes", "-o", "ForwardAgent=no",
        ]
        if let port = host.port { args += ["-p", String(port)] }
        return args + ["--", host.destination, remoteCommand]
    }

    private static func git(_ host: RemoteHost, _ directory: String, _ options: [String]) throws -> String {
        guard directory.hasPrefix("/"), !directory.contains(where: \.isNewline), !directory.contains("\0") else {
            throw AppError(String(localized: "The remote repository path is invalid."))
        }
        let command = (["git", "-C", directory] + options).map { value in
            "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
        }.joined(separator: " ")
        let args = try arguments(host, remoteCommand: command)
        let (task, output) = try ProcessRunner.run("/usr/bin/ssh", args)
        let data = try output.readToEnd() ?? Data()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else {
            throw AppError(String(localized: "Could not run Git on \(host.name). Check the SSH connection and try again."))
        }
        return String(decoding: data, as: UTF8.self)
    }

    static func trees(_ host: RemoteHost, in root: String) throws -> [Worktree] {
        let listing = try git(host, root, ["worktree", "list", "--porcelain", "-z"])
        return GitService.parseTrees(listing, repository: root, hostId: host.id)
    }

    static func check(_ card: Card, on host: RemoteHost) throws {
        guard card.hostId == host.id else {
            throw AppError(String(localized: "The remote SSH host is unavailable. Check the connection in Codex."))
        }
        let result = try git(host, card.path, ["rev-parse", "--show-toplevel", "--abbrev-ref", "HEAD"])
        guard result == "\(card.path)\n\(card.branch)\n", card.branch != "HEAD" else {
            throw AppError(String(localized: "The worktree or branch has changed. Refresh and check the card before opening it."))
        }
    }
}
