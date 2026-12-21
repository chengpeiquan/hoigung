import Foundation

enum CodexClient {
    private static func codexPath() throws -> String {
        let candidates = [
            "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
            "/Applications/Codex.app/Contents/Resources/codex", "/opt/homebrew/bin/codex", "/usr/local/bin/codex",
        ]
        guard let binary = candidates.first(where: FileManager.default.isExecutableFile(atPath:)) else {
            throw AppError(String(localized: "Codex CLI not found. Check your Codex installation."))
        }
        return binary
    }

    static func rows(method: String, params: [String: Any], paginate: Bool = false) throws -> [[String: Any]] {
        let input = Pipe()
        let (task, output) = try ProcessRunner.run(codexPath(), ["app-server"], input: input)
        defer {
            try? input.fileHandleForWriting.close()
            if task.isRunning { task.terminate() }
            try? output.close()
        }
        func send(_ message: [String: Any]) throws {
            var line = try JSONSerialization.data(withJSONObject: message)
            line.append(10)
            try input.fileHandleForWriting.write(contentsOf: line)
        }
        try send([
            "id": 1, "method": "initialize",
            "params": [
                "clientInfo": [
                    "name": "hoigung", "title": "Hoigung",
                    "version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.3.0",
                ],
                "capabilities": ["experimentalApi": true],
            ],
        ])
        var pending = Data()
        var collected: [[String: Any]] = []
        var cursors: Set<String> = []
        var pageID = 2
        while !Task.isCancelled {
            let chunk = output.availableData
            guard !chunk.isEmpty else { break }
            pending.append(chunk)
            while let newline = pending.firstIndex(of: 10) {
                let data = pending.prefix(upTo: newline)
                pending.removeSubrange(...newline)
                guard !data.isEmpty, let reply = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                    let request = reply["id"] as? Int
                else { continue }
                guard reply["error"] == nil else {
                    throw AppError(String(localized: "Codex could not complete the request. Check your CLI version."))
                }
                if request == 1 {
                    try send(["method": "initialized"])
                    try send(["id": pageID, "method": method, "params": params])
                } else if request == pageID, let result = reply["result"] as? [String: Any],
                    let rows = result["data"] as? [[String: Any]]
                {
                    collected += rows
                    guard paginate, let cursor = result["nextCursor"] as? String, !cursor.isEmpty,
                        cursors.insert(cursor).inserted
                    else { return collected }
                    pageID += 1
                    var next = params
                    next["cursor"] = cursor
                    try send(["id": pageID, "method": method, "params": next])
                }
            }
        }
        throw AppError(String(localized: "The request timed out or Codex quit. Try again."))
    }
}
