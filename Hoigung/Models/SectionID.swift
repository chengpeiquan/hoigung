import Foundation

enum SectionID: Hashable {
    case all, favorites, recent, archived, repositories, template, settings
    case group(String)

    var supportsNewCardMenu: Bool {
        switch self {
        case .all, .group: true
        default: false
        }
    }

    var title: String {
        switch self {
        case .all: String(localized: "All Worktrees")
        case .favorites: String(localized: "Favorites")
        case .recent: String(localized: "Recent")
        case .archived: String(localized: "Archived")
        case .repositories: String(localized: "Repositories")
        case .template: String(localized: "Prompt Template")
        case .settings: String(localized: "Settings")
        case .group(let name): name
        }
    }
}
