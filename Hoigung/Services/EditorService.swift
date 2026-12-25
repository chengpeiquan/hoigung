import AppKit

enum EditorService {
    struct Reference: Codable, Hashable, Identifiable {
        var bundleIdentifier: String
        var name: String
        var path: String
        var id: String { bundleIdentifier }
    }

    static let knownOrder = [
        "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders", "dev.zed.Zed",
        "com.todesktop.230313mzl4w4u92", "com.google.antigravity", "com.apple.dt.Xcode", "com.google.android.studio",
        "com.sublimetext.4", "com.panic.Nova", "com.barebones.bbedit",
    ]
    static let defaultRoots = [
        URL(filePath: "/Applications", directoryHint: .isDirectory),
        URL(filePath: "/System/Applications", directoryHint: .isDirectory),
        FileManager.default.homeDirectoryForCurrentUser.appending(
            path: "Applications", directoryHint: .isDirectory),
    ]

    static func reference(at url: URL) -> Reference? {
        let info = url.appending(path: "Contents/Info.plist")
        guard url.pathExtension == "app",
            let data = try? Data(contentsOf: info),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
            let identifier = (plist["CFBundleIdentifier"] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines), !identifier.isEmpty
        else { return nil }
        let display = plist["CFBundleDisplayName"] as? String
        let bundle = plist["CFBundleName"] as? String
        let name = [display, bundle].compactMap { value -> String? in
            let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? nil : trimmed
        }.first ?? url.deletingPathExtension().lastPathComponent
        return Reference(bundleIdentifier: identifier, name: name, path: url.path)
    }

    static func discover(additional: [Reference] = [], roots: [URL] = defaultRoots) -> [Reference] {
        let allowed = Set(knownOrder).union(additional.map(\.bundleIdentifier))
        var found: [String: Reference] = [:]
        for root in roots {
            let apps = (try? FileManager.default.contentsOfDirectory(
                at: root, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []
            for app in apps {
                guard let editor = reference(at: app), allowed.contains(editor.bundleIdentifier) else { continue }
                found[editor.bundleIdentifier] = editor
            }
        }
        for editor in additional where found[editor.bundleIdentifier] == nil {
            if let installed = reference(at: URL(filePath: editor.path)), installed.id == editor.id {
                found[editor.id] = installed
            }
        }
        let known = knownOrder.compactMap { found.removeValue(forKey: $0) }
        let custom = found.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        return known + custom
    }

    static func resolve(preferred: String?, installed: [Reference]) -> Reference? {
        guard let preferred, !preferred.isEmpty else { return installed.first }
        return installed.first { $0.bundleIdentifier == preferred }
    }

    static func supportsCodeWorkspace(at appPath: String) -> Bool {
        let info = URL(filePath: appPath).appending(path: "Contents/Info.plist")
        guard let data = try? Data(contentsOf: info),
            let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
            let types = plist["CFBundleDocumentTypes"] as? [[String: Any]]
        else { return false }
        return types.contains { entry in
            (entry["CFBundleTypeExtensions"] as? [String])?.contains {
                $0.caseInsensitiveCompare("code-workspace") == .orderedSame
            } == true
        }
    }

    static func vsCodeCLI(for editor: Reference) -> URL? {
        let bin = URL(filePath: editor.path).appending(path: "Contents/Resources/app/bin", directoryHint: .isDirectory)
        guard let items = try? FileManager.default.contentsOfDirectory(
            at: bin, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
        else { return nil }
        let executables = items.filter { url in
            let name = url.lastPathComponent
            guard !name.hasSuffix("-tunnel"),
                (try? url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true,
                FileManager.default.isExecutableFile(atPath: url.path)
            else { return false }
            return true
        }
        let stem = URL(filePath: editor.path).deletingPathExtension().lastPathComponent.lowercased()
        if let exact = executables.first(where: { $0.lastPathComponent.lowercased() == stem }) { return exact }
        if let code = executables.first(where: { $0.lastPathComponent == "code" }) { return code }
        return executables.sorted { $0.lastPathComponent < $1.lastPathComponent }.first
    }

    static func workspacePath(for card: Card, editor: Reference) throws -> String {
        guard !card.links.isEmpty else { return card.path }
        guard !card.isRemote, let identifier = UUID(uuidString: card.id),
            supportsCodeWorkspace(at: editor.path)
        else { throw AppError(String(localized: "Choose VS Code or a compatible editor to open multiple worktrees.")) }
        let directory = Storage.directory.appending(path: "Workspaces", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        let paths = [card.path] + card.links.map(\.path)
        let data = try JSONEncoder().encode(["folders": paths.map { ["path": $0] }])
        struct Workspace: Decodable {
            struct Folder: Decodable { let path: String }
            let folders: [Folder]
        }
        let decoder = JSONDecoder()
        decoder.allowsJSON5 = true
        var revision = 0
        while true {
            let suffix = revision == 0 ? "" : "-\(revision)"
            let file = directory.appending(component: identifier.uuidString + suffix + ".code-workspace")
            if !FileManager.default.fileExists(atPath: file.path) {
                try data.write(to: file, options: .withoutOverwriting)
                return file.path
            }
            let saved = try Data(contentsOf: file)
            if let workspace = try? decoder.decode(Workspace.self, from: saved), workspace.folders.map(\.path) == paths {
                return file.path
            }
            revision += 1
        }
    }

    static func open(path: String, with editor: Reference, host: RemoteHost? = nil) throws {
        guard host != nil || FileManager.default.fileExists(atPath: path) else {
            throw AppError(String(format: String(localized: "Could not open the worktree in %@."), editor.name))
        }
        guard FileManager.default.fileExists(atPath: editor.path) else {
            throw AppError(String(localized: "The selected editor is not installed."))
        }
        let launch = try command(path: path, editor: editor, host: host)
        guard FileManager.default.isExecutableFile(atPath: launch.tool) else {
            throw AppError(String(localized: "The selected editor is not installed."))
        }
        let (task, output) = try ProcessRunner.run(launch.tool, launch.arguments)
        _ = try output.readToEnd()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else {
            throw AppError(String(format: String(localized: "Could not open the worktree in %@."), editor.name))
        }
    }

    static func command(path: String, editor: Reference, host: RemoteHost?) throws -> (tool: String, arguments: [String]) {
        guard let host else { return ("/usr/bin/open", ["-a", editor.path, path]) }
        try host.validate()
        guard path.hasPrefix("/"), !path.contains(where: \.isNewline) else {
            throw AppError(String(localized: "The remote repository path is invalid."))
        }
        let launch: (tool: String, arguments: [String])
        if let cli = vsCodeCLI(for: editor) {
            launch = (cli.path, ["--remote", "ssh-remote+\(host.destination)", path])
        } else if editor.bundleIdentifier.hasPrefix("dev.zed.Zed") {
            let cli = URL(filePath: editor.path).appending(path: "Contents/MacOS/cli")
            launch = (cli.path, ["ssh://\(host.destination)\(path)"])
        } else {
            throw AppError(String(localized: "Choose VS Code or a compatible editor for SSH repositories."))
        }
        if let port = host.port {
            let (task, output) = try ProcessRunner.run("/usr/bin/ssh", ["-G", "--", host.destination])
            let config = try output.readToEnd() ?? Data()
            task.waitUntilExit()
            guard task.terminationStatus == 0,
                String(decoding: config, as: UTF8.self).split(separator: "\n").contains("port \(port)")
            else { throw AppError(String(localized: "Match the SSH port in ~/.ssh/config with the port in Codex.")) }
        }
        return launch
    }
}
