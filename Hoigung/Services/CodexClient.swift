import Foundation

final class CodexClient {
    private let input = Pipe()
    private let task: Process
    private let output: FileHandle
    private var pending = Data()
    private var requestID = 0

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

    init(host: RemoteHost? = nil) throws {
        if let host {
            let args = try SSHService.arguments(host, remoteCommand: "exec codex app-server --listen stdio://")
            (task, output) = try ProcessRunner.run("/usr/bin/ssh", args, input: input)
        } else {
            (task, output) = try ProcessRunner.run(Self.codexPath(), ["app-server"], input: input)
        }
        _ = try request("initialize", params: [
            "clientInfo": [
                "name": "hoigung", "title": "Hoigung",
                "version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.3.0",
            ],
            "capabilities": ["experimentalApi": true],
        ])
        try send(["method": "initialized", "params": [:] as [String: Any]])
    }

    deinit {
        try? input.fileHandleForWriting.close()
        if task.isRunning { task.terminate() }
        try? output.close()
    }

    private func send(_ message: [String: Any]) throws {
        var line = try JSONSerialization.data(withJSONObject: message)
        line.append(10)
        try input.fileHandleForWriting.write(contentsOf: line)
    }

    func request(_ method: String, params: [String: Any]) throws -> [String: Any] {
        try Task.checkCancellation()
        requestID += 1
        try send(["id": requestID, "method": method, "params": params])
        while !Task.isCancelled {
            while let newline = pending.firstIndex(of: 10) {
                let data = pending.prefix(upTo: newline)
                pending.removeSubrange(...newline)
                guard !data.isEmpty, let reply = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                    reply["id"] as? Int == requestID, reply["method"] == nil
                else { continue }
                guard reply["error"] == nil, let result = reply["result"] as? [String: Any] else {
                    throw AppError(String(localized: "Codex could not complete the request. Check your CLI version."))
                }
                return result
            }
            let chunk = output.availableData
            guard !chunk.isEmpty else { break }
            pending.append(chunk)
        }
        throw AppError(String(localized: "The request timed out or Codex quit. Try again."))
    }

    static func rows(method: String, params: [String: Any], paginate: Bool = false, host: RemoteHost? = nil) throws -> [[String: Any]] {
        let client = try CodexClient(host: host)
        var collected: [[String: Any]] = []
        var cursors: Set<String> = []
        var next = params
        while true {
            let result = try client.request(method, params: next)
            guard let page = result["data"] as? [[String: Any]] else {
                throw AppError(String(localized: "Codex could not complete the request. Check your CLI version."))
            }
            collected += page
            guard paginate, let cursor = result["nextCursor"] as? String, !cursor.isEmpty,
                cursors.insert(cursor).inserted else { return collected }
            next["cursor"] = cursor
        }
    }
}
