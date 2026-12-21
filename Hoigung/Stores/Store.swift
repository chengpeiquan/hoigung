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
        let known = Set(discovered.map(\.root))
        let manual = data.repositories.filter { !known.contains($0) }.map {
            Repository(root: $0, name: URL(filePath: $0).lastPathComponent)
        }
        return (discovered + manual).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func repositoryRoot(for card: Card) -> String? {
        card.repositoryRoot ?? trees.first(where: { $0.path == card.path })?.repository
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
            do {
                discovered = try await Task.detached { try CodexService.repositories() }.value
            } catch { discoveryError = error.localizedDescription }
        }
        discoveryTask = task
        return task
    }

    func refresh() {
        guard !scanning else { return }
        scanning = true
        let roots = data.repositories
        Task {
            var found: [String: [Worktree]] = [:]
            var failures: [String: String] = [:]
            await withTaskGroup(of: (String, [Worktree], String?).self) { group in
                for root in roots {
                    group.addTask {
                        do { return (root, try GitService.trees(in: root), nil) } catch {
                            return (root, [], error.localizedDescription)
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
            var seen: Set<String> = []
            trees = roots.flatMap { found[$0] ?? [] }.filter { seen.insert($0.path).inserted }
            repositoryTrees = found
            failed = failures
        }
    }

    func loadTrees(for repository: Repository) async -> [Worktree] {
        if let cached = repositoryTrees[repository.root] { return cached }
        let result = (try? await Task.detached { try GitService.trees(in: repository.root) }.value) ?? []
        repositoryTrees[repository.root] = result
        return result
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
                guard !data.repositories.contains(root) else {
                    issue = String(localized: "This repository has already been added.")
                    return
                }
                guard modify({ $0.repositories.append(root) }) else { return }
                refresh()
                if createCard, let repository = repositories.first(where: { $0.root == root }) {
                    newCard(in: repository)
                }
            } catch { issue = error.localizedDescription }
        }
    }

    func perform(_ action: CardAction, on card: Card, onCopy: @escaping () -> Void) {
        guard !checkingCard, card.archived != true else { return }
        checkingCard = true
        Task {
            defer { checkingCard = false }
            do {
                guard let tree = trees.first(where: { $0.path == card.path }) else {
                    throw AppError(String(localized: "Worktree not found. Refresh and try again."))
                }
                try await Task.detached {
                    try GitService.check(card)
                    guard try GitService.trees(in: tree.repository).contains(tree) else {
                        throw AppError(
                            String(localized: "This worktree now belongs to a different repository. Refresh the list."))
                    }
                }.value
                guard data.cards.contains(card), trees.contains(tree) else {
                    throw AppError(String(localized: "The card has changed. Try again."))
                }
                let workspace = workspace(for: card)
                switch action {
                case .codex:
                    let link = try PromptTemplate.draft(card, template: data.template, workspace: workspace)
                    guard NSWorkspace.shared.open(link) else {
                        throw AppError(String(localized: "No Codex desktop app is available to open this link."))
                    }
                    closePanel()
                case .copyPrompt:
                    let text = try PromptTemplate.opening(card, template: data.template, workspace: workspace)
                    guard !text.isEmpty else {
                        if workspace == card.path, PromptTemplate.isDefault(data.template) {
                            issue = String(localized: "No prompt to copy. Add a context link to this card first.")
                            return
                        }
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
        guard UUID(uuidString: thread.id) != nil, let link = URL(string: "codex://threads/\(thread.id)"),
            NSWorkspace.shared.open(link)
        else {
            issue = String(localized: "Could not open the Codex chat.")
            return
        }
        closePanel()
    }

    func refreshEditors() {
        editors = EditorService.discover(additional: data.additionalEditors ?? [])
    }

    func editorIdentifier(for card: Card) -> String? {
        let root = repositoryRoot(for: card)
        let group = root.flatMap { data.repositoryGroups?[$0] } ?? card.group
        return data.editorIdentifier(repositoryRoot: root, group: group)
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
        do {
            try EditorService.open(path: card.path, with: editor)
            closePanel()
        } catch {
            issue = error.localizedDescription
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
