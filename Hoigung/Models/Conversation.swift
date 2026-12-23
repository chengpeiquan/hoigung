import Foundation

struct Conversation: Identifiable, Sendable {
    let threadID: String
    let title: String
    let path: String
    let updated: Date
    var hostId: String?
    var hostName: String?
    var id: WorkspaceLocation { WorkspaceLocation(hostId: hostId, path: threadID) }
}
