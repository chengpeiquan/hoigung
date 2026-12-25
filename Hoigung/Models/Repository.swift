import Foundation

struct Repository: Codable, Identifiable, Hashable, Sendable {
    let root: String
    let name: String
    var host: RemoteHost?
    var project: CodexProject?
    var discoveryPath: String?
    var isSubmodule = false
    var id: String { WorkspaceLocation(hostId: host?.id, path: root).key }
    var displayName: String {
        if let host { return "\(host.name) · \(name)" }
        if let project, project.root != root { return "\(project.name) › \(name)" }
        return name
    }

    func matches(_ query: String, group: String) -> Bool {
        let fields = [name, root, group, project?.name, host?.name, host?.hostName, host?.sshAlias]
            .compactMap { $0 }
        return query.split(whereSeparator: \.isWhitespace).allSatisfy { term in
            fields.contains { $0.localizedStandardContains(String(term)) }
        }
    }

    func resolved(in registered: [Repository]) throws -> Repository {
        guard let current = registered.first(where: { $0.id == id }) else {
            throw AppError(String(localized: "Project unavailable. Check the project in Codex and refresh."))
        }
        return current
    }

    init(root: String, name: String, host: RemoteHost? = nil) {
        self.root = root
        self.name = name
        self.host = host
    }

    private enum CodingKeys: String, CodingKey { case root, name, host }

    init(from decoder: any Decoder) throws {
        if let value = try? decoder.singleValueContainer().decode(String.self) {
            self.init(root: value, name: URL(filePath: value).lastPathComponent)
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            root: try container.decode(String.self, forKey: .root),
            name: try container.decode(String.self, forKey: .name),
            host: try container.decode(RemoteHost.self, forKey: .host))
    }

    func encode(to encoder: any Encoder) throws {
        if host == nil {
            var container = encoder.singleValueContainer()
            try container.encode(root)
        } else {
            var keyed = encoder.container(keyedBy: CodingKeys.self)
            try keyed.encode(root, forKey: .root)
            try keyed.encode(name, forKey: .name)
            try keyed.encodeIfPresent(host, forKey: .host)
        }
    }
}
