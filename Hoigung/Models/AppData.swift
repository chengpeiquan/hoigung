import Foundation

enum CardAction: String, Codable {
    case codex
    case copyPrompt
}

struct CardData: Codable, Equatable {
    var cards: [Card] = []
    var repositories: [Repository] = []
    var repositoryGroups: [String: String]?
    var groupOrder: [String]?
}

struct SettingsData: Codable, Equatable {
    var template = PromptTemplate.standard
    var shortcut: String = ""
    var defaultCardAction: CardAction?
    var openWorktreeDirectly: Bool?
    var editorBundleIdentifier: String?
    var groupEditors: [String: String]?
    var repositoryEditors: [String: String]?
    var additionalEditors: [EditorService.Reference]?
}

struct AppData {
    var cards: [Card] = []
    var repositories: [Repository] = []
    var template = PromptTemplate.standard
    var shortcut: String = ""
    var defaultCardAction = CardAction.codex
    var openWorktreeDirectly: Bool?
    var repositoryGroups: [String: String]?
    var groupOrder: [String]?
    var editorBundleIdentifier: String?
    var groupEditors: [String: String]?
    var repositoryEditors: [String: String]?
    var additionalEditors: [EditorService.Reference]?

    init() {}

    init(cardData: CardData, settings: SettingsData) {
        cards = cardData.cards
        repositories = cardData.repositories
        repositoryGroups = cardData.repositoryGroups
        groupOrder = cardData.groupOrder
        template = settings.template
        shortcut = settings.shortcut
        defaultCardAction = settings.defaultCardAction ?? .codex
        openWorktreeDirectly = settings.openWorktreeDirectly
        editorBundleIdentifier = settings.editorBundleIdentifier
        groupEditors = settings.groupEditors
        repositoryEditors = settings.repositoryEditors
        additionalEditors = settings.additionalEditors
    }

    var cardData: CardData {
        CardData(
            cards: cards, repositories: repositories, repositoryGroups: repositoryGroups, groupOrder: groupOrder)
    }

    var settingsData: SettingsData {
        SettingsData(
            template: template, shortcut: shortcut, defaultCardAction: defaultCardAction,
            openWorktreeDirectly: openWorktreeDirectly,
            editorBundleIdentifier: editorBundleIdentifier, groupEditors: groupEditors,
            repositoryEditors: repositoryEditors, additionalEditors: additionalEditors)
    }
}

enum EditorScope {
    case global
    case group(String)
    case repository(String)
}

extension AppData {
    subscript(editor scope: EditorScope) -> String? {
        get {
            switch scope {
            case .global: editorBundleIdentifier
            case .group(let name): groupEditors?[name]
            case .repository(let root): repositoryEditors?[root]
            }
        }
        set {
            switch scope {
            case .global:
                editorBundleIdentifier = newValue
            case .group(let name):
                if groupEditors == nil, newValue != nil { groupEditors = [:] }
                groupEditors?[name] = newValue
            case .repository(let root):
                if repositoryEditors == nil, newValue != nil { repositoryEditors = [:] }
                repositoryEditors?[root] = newValue
            }
        }
    }

    func editorIdentifier(repositoryRoot: String? = nil, group: String? = nil) -> String? {
        if let repositoryRoot, let editor = repositoryEditors?[repositoryRoot] { return editor }
        if let group, !group.isEmpty, let editor = groupEditors?[group] { return editor }
        return editorBundleIdentifier
    }
}
