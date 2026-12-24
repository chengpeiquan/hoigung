import Foundation

struct CodexProject: Hashable, Sendable {
    let name: String
    let root: String
    let rootCount: Int
    let desktopID: String?
}

enum ProjectDiscovery {
    static let skipped: Set<String> = [
        "node_modules", "vendor", "Pods", "DerivedData", "build", "dist", "out", "target", "coverage",
        "__pycache__", "venv", "Carthage", "bower_components",
    ]

    static func projects(rows: [[String: Any]], desktop: [String: Any]?) -> [CodexProject] {
        var projects: [CodexProject] = []
        for row in rows {
            guard let name = row["name"] as? String, let entries = row["roots"] as? [[String: Any]] else { continue }
            let paths = entries.compactMap { $0["path"] as? String }.filter { $0.hasPrefix("/") }
            guard !paths.isEmpty else { continue }
            let matches = desktop?.compactMap { identifier, value -> String? in
                guard let item = value as? [String: Any], item["rootPaths"] as? [String] == paths,
                    item["name"] as? String == name, !identifier.isEmpty else { return nil }
                return identifier
            } ?? []
            for path in paths {
                let root = URL(filePath: path, directoryHint: .isDirectory).standardizedFileURL.path
                projects.append(CodexProject(name: name, root: root, rootCount: paths.count,
                    desktopID: matches.count == 1 ? matches.first : nil))
            }
        }
        return projects.sorted { first, second in
            if first.rootCount != second.rootCount { return first.rootCount < second.rootCount }
            if first.root != second.root { return first.root < second.root }
            return first.name < second.name
        }
    }

    static func repositories(in projects: [CodexProject]) -> [Repository] {
        var result: [Repository] = []
        var seen = Set<String>()
        let manager = FileManager.default
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isSymbolicLinkKey, .isPackageKey]
        func folder(_ url: URL) -> Bool {
            guard let values = try? url.resourceValues(forKeys: keys) else { return false }
            return values.isDirectory == true && values.isSymbolicLink != true && values.isPackage != true
        }
        var pending: [(URL, Int)] = []
        func visit(_ directory: URL, owner: CodexProject, depth: Int, module: Bool = false) {
            let marker = directory.appending(path: ".git", directoryHint: .notDirectory)
            if let values = try? marker.resourceValues(forKeys: keys) {
                guard values.isSymbolicLink != true, module || depth == 0 || values.isDirectory == true else { return }
                let root: String
                if module {
                    guard let top = try? GitService.git(directory.path, ["rev-parse", "--show-toplevel"]),
                        top == directory.path + "\n" else { return }
                    root = directory.path
                } else {
                    guard let listing = try? GitService.git(directory.path, ["worktree", "list", "--porcelain", "-z"]),
                        let first = listing.split(separator: "\0").first, first.hasPrefix("worktree ") else { return }
                    root = String(first.dropFirst(9))
                }
                guard root.hasPrefix("/"), seen.insert(root).inserted else { return }
                let name = depth == 0 ? (owner.rootCount > 1 ? "\(owner.name) · \(directory.lastPathComponent)" : owner.name)
                    : PromptTemplate.targetPath(directory.path, workspace: owner.root)
                var repository = Repository(root: root, name: name)
                repository.project = owner
                repository.discoveryPath = directory.path
                repository.isSubmodule = module
                result.append(repository)

                let manifest = directory.appending(path: ".gitmodules")
                if depth < 8, (try? manifest.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true,
                    let paths = try? GitService.git(directory.path, ["config", "--no-includes", "-z", "-f", ".gitmodules", "--get-regexp", "^submodule\\..*\\.path$"]) {
                    for entry in paths.split(separator: "\0") {
                        guard let split = entry.firstIndex(of: "\n") else { continue }
                        let path = entry[entry.index(after: split)...]
                        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
                        var child = directory
                        guard parts.allSatisfy({ part in
                            guard !part.isEmpty, !part.hasPrefix("."), !skipped.contains(String(part)) else { return false }
                            child.append(component: String(part), directoryHint: .isDirectory)
                            return folder(child)
                        }) else { continue }
                        visit(child, owner: owner, depth: depth + 1, module: true)
                    }
                }
                if module { return }
            } else if module { return }
            guard depth < 4, directory.path != "/", directory.path != manager.homeDirectoryForCurrentUser.path else { return }
            pending.append((directory, depth))
        }
        for project in projects.sorted(by: { $0.root.count > $1.root.count }) {
            pending.removeAll(keepingCapacity: true)
            visit(URL(filePath: project.root, directoryHint: .isDirectory), owner: project, depth: 0)
            var index = 0
            while index < pending.count && index < 256 {
                let (directory, depth) = pending[index]
                index += 1
                guard let children = try? manager.contentsOfDirectory(at: directory, includingPropertiesForKeys: Array(keys),
                    options: [.skipsHiddenFiles, .skipsPackageDescendants]) else { continue }
                for child in children.sorted(by: { $0.path < $1.path }) where !skipped.contains(child.lastPathComponent) && folder(child) {
                    visit(child, owner: project, depth: depth + 1)
                }
            }
        }
        return result
    }

    static func closestProject(to path: String, in projects: [CodexProject]) -> CodexProject? {
        projects.filter { path == $0.root || path.hasPrefix($0.root + "/") }
            .max { $0.root.count < $1.root.count }
    }

    static func owner(of repository: Repository, projects: [CodexProject]) throws -> CodexProject {
        guard let owner = repository.project, projects.contains(owner),
            owner.desktopID != nil || projects.filter({ $0.root == owner.root }).count == 1,
            closestProject(to: repository.discoveryPath ?? repository.root, in: projects) == owner,
            FileManager.default.fileExists(atPath: owner.root) else {
            throw AppError(String(localized: "Project unavailable. Check the project in Codex and refresh."))
        }
        return owner
    }
}
