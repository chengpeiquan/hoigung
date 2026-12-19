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

    static func open(path: String, with editor: Reference) throws {
        guard FileManager.default.fileExists(atPath: path) else {
            throw AppError(String(format: String(localized: "Could not open the worktree in %@."), editor.name))
        }
        guard FileManager.default.fileExists(atPath: editor.path) else {
            throw AppError(String(localized: "The selected editor is not installed."))
        }
        let task = Process()
        task.executableURL = URL(filePath: "/usr/bin/open")
        task.arguments = command(path: path, editor: editor)
        task.standardInput = FileHandle.nullDevice
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        try task.run()
        task.waitUntilExit()
        guard task.terminationStatus == 0 else {
            throw AppError(String(format: String(localized: "Could not open the worktree in %@."), editor.name))
        }
    }

    static func command(path: String, editor: Reference) -> [String] {
        ["-a", editor.path, path]
    }
}
