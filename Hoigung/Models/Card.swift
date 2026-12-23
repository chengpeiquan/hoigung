import Foundation

struct ContextLink: Codable, Hashable, Identifiable {
    var id = UUID().uuidString
    var label = ""
    var url = ""

    var validURL: URL? {
        let value = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let link = URL(string: value), let scheme = link.scheme?.lowercased(),
            scheme == "http" || scheme == "https", link.host?.isEmpty == false,
            link.user == nil, link.password == nil
        else { return nil }
        return link
    }
}

struct Card: Codable, Identifiable, Hashable {
    var id = UUID().uuidString
    var name = ""
    var group = ""
    var path = ""
    var branch = ""
    var contextLinks: [ContextLink] = []
    var favorite: Bool?
    var pinnedAt: Date?
    var archived: Bool?
    var lastOpened: Date?
    var repositoryRoot: String?
    var hostId: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, path, branch, contextLinks, favorite, pinnedAt, archived, lastOpened
        case group = "category"
        case repositoryRoot = "projectRoot"
        case hostId = "hostID"
    }

    var directory: String { URL(filePath: path).lastPathComponent }
    var isRemote: Bool { hostId != nil }
    var location: WorkspaceLocation { WorkspaceLocation(hostId: hostId, path: path) }
    var validContextLinks: [ContextLink] { contextLinks.filter { $0.validURL != nil } }

    func matches(_ query: String, hostName: String? = nil) -> Bool {
        let haystack = [name, group, path, branch, hostName ?? ""].joined(separator: " ")
        return query.split(whereSeparator: \.isWhitespace).allSatisfy { haystack.localizedStandardContains(String($0)) }
    }
}
