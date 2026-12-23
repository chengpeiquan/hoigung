import AppKit
import Observation

@MainActor @Observable final class Store {
    let updates = UpdateChecker()
    private(set) var data = AppData()
    private(set) var trees: [Worktree] = []
    private(set) var repositoryTrees: [String: [Worktree]] = [:]
    private(set) var discovered: [Repository] = []
    private var discoveryTask: Task<Void, Never>?
    var discovering: Bool { discoveryTask != nil }
    private(set) var hasLoadedRepositories = false
    private(set) var discoveryError: String?
    private(set) var failed: [String: String] = [:]
    private(set) var scanning = false
    private(set) var checkingCard = false
    private(set) var safeToSave = true
    private(set) var editors: [EditorService.Reference] = []
    var issue: String?
    var editing: CardEditSession?
    var deletingCard: Card?
    var section = SectionID.all
    var query = ""
    var showManager: (SectionID, CardEditSession?) -> Void = { _, _ in }
    var showNewCardMenu: () -> Void = {}
    @ObservationIgnored weak var newCardMenuAnchor: NSView?
    var closePanel: () -> Void = {}
    var registerShortcut: (String) -> Bool = { _ in false }
    init() {
        do { data = try Storage.load() } catch {
            issue = error.localizedDescription
            safeToSave = false
        }
        refreshEditors()
    }

    var active: [Card] { data.cards.filter { $0.archived != true } }

    var repositories: [Repository] {
        let known = Set(discovered.map(\.id))
        let manual = data.repositories.filter { !known.contains($0.id) }
        return (discovered + manual).sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    func tree(for card: Card) -> Worktree? {
        trees.first { $0.id == card.location && (card.repositoryRoot == nil || card.repositoryRoot == $0.repository) }
    }

    func repositoryID(for card: Card) -> String? {
        guard let root = card.repositoryRoot ?? tree(for: card)?.repository else { return nil }
        return WorkspaceLocation(hostId: card.hostId, path: root).key
    }

    func host(for card: Card) -> RemoteHost? {
        guard let hostId = card.hostId else { return nil }
        return discovered.first { $0.host?.id == hostId }?.host
            ?? data.repositories.first { $0.host?.id == hostId }?.host
    }

    @discardableResult func discoverRepositories() -> Task<Void, Never> {
        if ProcessInfo.processInfo.environment["HOIGUNG_SKIP_CODEX_DISCOVERY"] == "1" {
            discovered = []
            hasLoadedRepositories = true
            return Task {}
        }
        if let discoveryTask { return discoveryTask }
        discoveryError = nil
        let task = Task {
            defer {
                hasLoadedRepositories = true
                discoveryTask = nil
            }
            let result = await Task.detached {
                var items: [Repository] = []
                var errors: [String] = []
                do { items += try CodexService.repositories() } catch { errors.append(error.localizedDescription) }
                do { items += try CodexService.remoteRepositories() } catch { errors.append(error.localizedDescription) }
                return (items, errors)
            }.value
            discovered = result.0
            discoveryError = result.1.isEmpty ? nil : result.1.joined(separator: "\n")
        }
        discoveryTask = task
        return task
    }

    func refresh() {
        guard !scanning else { return }
        scanning = true
        let roots = data.repositories
        Task {
            let registered = roots.contains(where: { $0.host != nil })
                ? await Task.detached { (try? CodexService.remoteRepositories()) ?? [] }.value : []
            var found: [String: [Worktree]] = [:]
            var failures: [String: String] = [:]
            await withTaskGroup(of: (String, [Worktree], String?).self) { group in
                for repository in roots {
                    group.addTask {
                        do {
                            let current = try repository.resolved(in: registered)
                            return (repository.id, try GitService.trees(in: current), nil)
                        } catch {
                            return (repository.id, [], error.localizedDescription)
                        }
                    }
                }
                for await (root, items, failure) in group {
                    found[root] = items
                    failures[root] = failure
                }
            }
            scanning = false
            if data.repositories != roots {
                refresh()
                return
            }
            trees = roots.flatMap { found[$0.id] ?? [] }
            repositoryTrees = found
            failed = failures
        }
    }

    func loadTrees(for repository: Repository) async -> [Worktree] {
        if let cached = repositoryTrees[repository.id] { return cached }
        do {
            let result = try await Task.detached {
                let current = try repository.resolved(in: repository.host == nil ? [] : CodexService.remoteRepositories())
                return try GitService.trees(in: current)
            }.value
            repositoryTrees[repository.id] = result
            failed[repository.id] = nil
            return result
        } catch {
            failed[repository.id] = error.localizedDescription
            return []
        }
    }

    @discardableResult func modify(_ edit: (inout AppData) -> Void) -> Bool {
        guard safeToSave else {
            issue = String(localized: "Could not read the existing configuration. Saving is disabled.")
            return false
        }
        var next = data
        edit(&next)
        do {
            let cardDataChanged = next.cardData != data.cardData
            let settingsDataChanged = next.settingsData != data.settingsData
            if cardDataChanged { try Storage.saveCards(next.cardData) }
            do {
                if settingsDataChanged { try Storage.saveSettings(next.settingsData) }
            } catch {
                if cardDataChanged { try? Storage.saveCards(data.cardData) }
                throw error
            }
            data = next
            return true
        } catch {
            issue = error.localizedDescription
            return false
        }
    }

    func addRepository(createCard: Bool = false) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.prompt = String(localized: "Add Repository")
        guard panel.runModal() == .OK, let selected = panel.url else { return }
        Task {
            do {
                let root = try await Task.detached {
                    guard let main = try GitService.trees(in: selected.path).first else {
                        throw AppError(String(localized: "This repository has no available branches."))
                    }
                    return main.path
                }.value
                guard !data.repositories.contains(where: { $0.id == root }) else {
                    issue = String(localized: "This repository has already been added.")
                    return
                }
                let repository = Repository(root: root, name: URL(filePath: root).lastPathComponent)
                guard modify({ $0.repositories.append(repository) }) else { return }
                refresh()
                if createCard { newCard(in: repository) }
            } catch { issue = error.localizedDescription }
        }
    }

    private func validatedHost(for card: Card, tree: Worktree) async throws -> RemoteHost? {
        try await Task.detached {
            let host = try CodexService.registeredHost(for: card)
            try GitService.validate(card, tree: tree, host: host)
            return host
        }.value
    }

    func perform(_ action: CardAction, on card: Card, onCopy: @escaping () -> Void) {
        guard !checkingCard, card.archived != true else { return }
        checkingCard = true
        Task {
            defer { checkingCard = false }
            do {
                guard let tree = tree(for: card) else {
                    throw AppError(String(localized: "Worktree not found. Refresh and try again."))
                }
                let remoteHost = try await validatedHost(for: card, tree: tree)
                guard data.cards.contains(card), trees.contains(tree) else {
                    throw AppError(String(localized: "The card has changed. Try again."))
                }
                let workspace = workspace(for: card)
                switch action {
                case .codex:
                    let link: URL
                    if let remoteHost {
                        let template = data.template
                        link = try await Task.detached {
                            try CodexService.remoteDraft(card, host: remoteHost, workspace: workspace, template: template)
                        }.value
                    } else {
                        link = try PromptTemplate.draft(card, template: data.template, workspace: workspace)
                    }
                    guard data.cards.contains(card), trees.contains(tree) else {
                        throw AppError(String(localized: "The card has changed. Try again."))
                    }
                    guard NSWorkspace.shared.open(link) else {
                        throw AppError(String(localized: "No Codex desktop app is available to open this link."))
                    }
                    closePanel()
                case .copyPrompt:
                    let text = try PromptTemplate.clipboardText(card, template: data.template, workspace: workspace)
                    guard !text.isEmpty else {
                        throw AppError(String(localized: "The prompt is empty. Check the prompt template."))
                    }
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    guard pasteboard.setString(text, forType: .string) else {
                        throw AppError(String(localized: "Could not copy the prompt to the clipboard."))
                    }
                    onCopy()
                }
                var updated = card
                updated.lastOpened = .now
                save(updated)
            } catch {
                issue = error.localizedDescription
                refresh()
            }
        }
    }

    func resume(_ thread: Conversation) {
        guard let link = try? PromptTemplate.chatLink(threadID: thread.threadID, hostID: thread.hostId),
            NSWorkspace.shared.open(link)
        else {
            issue = String(localized: "Could not open the Codex chat."); return
        }
        closePanel()
    }

    func refreshEditors() {
        editors = EditorService.discover(additional: data.additionalEditors ?? [])
    }

    func editorIdentifier(for card: Card) -> String? {
        let scope = repositoryID(for: card)
        let group = scope.flatMap { data.repositoryGroups?[$0] } ?? card.group
        return data.editorIdentifier(repositoryRoot: scope, group: group)
    }

    func editor(for card: Card) -> EditorService.Reference? {
        EditorService.resolve(preferred: editorIdentifier(for: card), installed: editors)
    }

    func openInEditor(_ card: Card) {
        refreshEditors()
        guard let editor = editor(for: card) else {
            issue = editorIdentifier(for: card) == nil
                ? String(localized: "No code editor found. Choose an app in Settings.")
                : String(localized: "The selected editor is not installed.")
            return
        }
        guard !checkingCard else { return }
        checkingCard = true
        Task {
            defer { checkingCard = false }
            do {
                var host: RemoteHost?
                if card.isRemote {
                    guard let tree = tree(for: card) else {
                        throw AppError(String(localized: "Worktree not found. Refresh and try again."))
                    }
                    host = try await validatedHost(for: card, tree: tree)
                    guard data.cards.contains(card), trees.contains(tree) else {
                        throw AppError(String(localized: "The card has changed. Try again."))
                    }
                }
                try await Task.detached { [host] in
                    try EditorService.open(path: card.path, with: editor, host: host)
                }.value
                closePanel()
            } catch { issue = error.localizedDescription }
        }
    }

    func chooseEditor(for scope: EditorScope = .global) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.application]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.directoryURL = URL(filePath: "/Applications", directoryHint: .isDirectory)
        panel.prompt = String(localized: "Choose Another App…")
        guard panel.runModal() == .OK, let selected = panel.url else { return }
        guard let editor = EditorService.reference(at: selected) else {
            issue = String(localized: "Choose an application.")
            return
        }
        modify { next in
            if !EditorService.knownOrder.contains(editor.bundleIdentifier) {
                var extras = next.additionalEditors ?? []
                extras.removeAll { $0.bundleIdentifier == editor.bundleIdentifier }
                extras.append(editor)
                next.additionalEditors = extras
            }
            next[editor: scope] = editor.bundleIdentifier
        }
        refreshEditors()
    }

    func removeEditor(_ identifier: String) {
        modify { next in
            next.additionalEditors?.removeAll { $0.bundleIdentifier == identifier }
            next.groupEditors = next.groupEditors?.filter { $0.value != identifier }
            next.repositoryEditors = next.repositoryEditors?.filter { $0.value != identifier }
            next.editorBundleIdentifier = nil
        }
        refreshEditors()
    }
}
