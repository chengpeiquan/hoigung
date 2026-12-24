import Foundation

struct Worktree: Identifiable, Hashable, Sendable {
    let path: String
    let branch: String
    let repository: String
    var hostId: String?
    var projectRoot: String?
    var workspace: String { projectRoot ?? repository }
    var id: WorkspaceLocation { WorkspaceLocation(hostId: hostId, path: path) }
    var suggestedName: String {
        let parts = branch.split(separator: "/")
        let name = parts.count > 1 ? parts.dropFirst().joined(separator: " / ") : branch
        return name.replacingOccurrences(of: "-", with: " ").replacingOccurrences(of: "_", with: " ")
    }
}
