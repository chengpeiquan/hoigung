import Foundation

struct RemoteHost: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String
    let hostName: String
    let port: Int?
    let sshAlias: String?
    var destination: String { sshAlias.flatMap { $0.isEmpty ? nil : $0 } ?? hostName }
    func validate() throws {
        guard id.hasPrefix("remote-ssh-codex-managed:"), !destination.isEmpty, !destination.hasPrefix("-"),
            (1...65535).contains(port ?? 22),
            destination.utf8.allSatisfy({ (33...126).contains($0) && !"/\\?#%".utf8.contains($0) })
        else { throw AppError(String(localized: "The remote SSH host is invalid. Reconnect it in Codex.")) }
    }

    private enum CodingKeys: String, CodingKey {
        case id, name = "displayName", hostName = "hostname", port = "sshPort", sshAlias = "alias"
    }
}

struct WorkspaceLocation: Hashable, Sendable {
    let hostId: String?
    let path: String
    var key: String { hostId.map { "\($0)|\(path)" } ?? path }
}
