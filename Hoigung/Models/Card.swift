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

struct LinkedWorktree: Codable, Hashable, Identifiable {
    let repository: String
    let path: String
    let branch: String
    var id: String { repository }

    init(_ tree: Worktree) {
        repository = tree.repository
        path = tree.path
        branch = tree.branch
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
    var linkedWorktrees: [LinkedWorktree]?
    var links: [LinkedWorktree] { linkedWorktrees ?? [] }

    private enum CodingKeys: String, CodingKey {
        case id, name, path, branch, contextLinks, favorite, pinnedAt, archived, lastOpened, linkedWorktrees
        case group = "category"
        case repositoryRoot = "projectRoot"
        case hostId = "hostID"
    }

    var directory: String { URL(filePath: path).lastPathComponent }
    var isRemote: Bool { hostId != nil }
    var location: WorkspaceLocation { WorkspaceLocation(hostId: hostId, path: path) }
    var validContextLinks: [ContextLink] { contextLinks.filter { $0.validURL != nil } }

    func matches(_ query: String, hostName: String? = nil) -> Bool {
        let haystack = ([name, group, path, branch, hostName ?? ""] + links.flatMap { [$0.path, $0.branch] }).joined(separator: " ")
        return query.split(whereSeparator: \.isWhitespace).allSatisfy { haystack.localizedStandardContains(String($0)) }
    }
}
