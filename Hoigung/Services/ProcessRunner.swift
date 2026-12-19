import Foundation

enum ProcessRunner {
    static func run(_ tool: String, _ args: [String], input: Pipe? = nil) throws -> (Process, FileHandle) {
        let task = Process()
        task.executableURL = URL(filePath: tool)
        task.arguments = args
        task.currentDirectoryURL = .homeDirectory
        if let input { task.standardInput = input } else { task.standardInput = FileHandle.nullDevice }
        task.standardError = FileHandle.nullDevice
        let pipe = Pipe()
        task.standardOutput = pipe
        var env = ProcessInfo.processInfo.environment
        for key in env.keys where key.hasPrefix("GIT_") { env.removeValue(forKey: key) }
        env["GIT_TERMINAL_PROMPT"] = "0"
        task.environment = env
        try task.run()
        DispatchQueue.global().asyncAfter(deadline: .now() + (input == nil ? 10 : 15)) { [weak task] in
            if let task, task.isRunning { task.terminate() }
        }
        return (task, pipe.fileHandleForReading)
    }
}
