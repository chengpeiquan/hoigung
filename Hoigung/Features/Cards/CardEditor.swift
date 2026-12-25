import SwiftUI

struct CardEditor: View {
    let store: Store
    private let afterCardID: String?
    @State var card: Card
    @Environment(\.dismiss) private var dismiss
    @State private var deleting = false
    @State private var checking = false
    @State private var error = ""
    @State private var choices: [Worktree] = []
    @State private var loading = false
    @State private var pendingLink: Repository?
    @State private var showingRepositories = false
    @State private var linkChoices: [Worktree] = []
    @State private var suggested = ""
    @State private var contextLinkRows: [ContextLink]
    @State private var showingContextHelp = false
    private var existing: Bool { store.data.cards.contains { $0.id == card.id } }
    private var repository: Repository? {
        let identifier = store.repositoryID(for: card)
        return store.repositories.first { $0.id == identifier }
    }
    private var selected: Worktree? { choices.first { $0.path == card.path && $0.branch == card.branch } }
    private var hasOnlyEmptyContextLink: Bool {
        guard contextLinkRows.count == 1, let link = contextLinkRows.first else { return false }
        return link.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && link.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(store: Store, session: CardEditSession) {
        self.store = store
        afterCardID = session.afterCardID
        let card = session.card
        _card = State(initialValue: card)
        _contextLinkRows = State(initialValue: card.contextLinks.isEmpty ? [ContextLink()] : card.contextLinks)
    }

    private func choose(_ repository: Repository) {
        guard repository.id != store.repositoryID(for: card) else { return }
        card.repositoryRoot = repository.root
        card.hostId = repository.host?.id
        card.group = store.group(for: repository) ?? ""
        card.path = ""
        card.branch = ""
        card.linkedWorktrees = nil
        pendingLink = nil
        choices = []
        error = ""
    }

    private func choose(_ tree: Worktree) {
        if !existing && (card.name.isEmpty || card.name == suggested) {
            suggested = tree.suggestedName
            card.name = suggested
        }
        card.path = tree.path
        card.branch = tree.branch
        error = ""
    }

    private func loadTrees() async {
        error = ""
        guard let repository else {
            loading = false
            error = String(localized: "Repository not found. Check its path in Repositories.")
            return
        }
        loading = true
        let available = await store.loadTrees(for: repository)
        guard !Task.isCancelled, self.repository?.id == repository.id else { return }
        loading = false
        choices = available
        if available.isEmpty {
            error = store.failed[repository.id] ?? String(localized: "This repository has no available worktrees.")
        } else if !existing, available.count == 1, let only = available.first {
            choose(only)
        } else if existing && selected == nil {
            error = String(localized: "The worktree or branch has changed. Select it again.")
        }
    }

    @ViewBuilder private var repositoryField: some View {
        let available = existing ? [] : store.cardRepositories(prioritizing: card.group)
        let current = available.first { $0.id == store.repositoryID(for: card) }
        if available.count > 1 || (current == nil && !available.isEmpty) {
            Picker(
                String(localized: "Repository"),
                selection: Binding(
                    get: { current?.id ?? "" },
                    set: { root in
                        if let target = available.first(where: { $0.id == root }) { choose(target) }
                    })
            ) {
                if current == nil { Text(String(localized: "Unavailable")).tag("").disabled(true) }
                ForEach(available) { repo in Text(repo.displayName).tag(repo.id) }
            }
            .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
            .help(current?.root ?? "")
        } else {
            Text(repository?.displayName ?? String(localized: "Not linked")).fontWeight(.medium).lineLimit(1).help(
                repository?.root ?? "")
        }
    }

    private func addLink(_ tree: Worktree) {
        card.linkedWorktrees = card.links + [LinkedWorktree(tree)]
        pendingLink = nil
        error = ""
    }

    @ViewBuilder private var linkedField: some View {
        let projectRepositories = store.repositories.filter { candidate in
            candidate.host == nil && candidate.project != nil && candidate.project == repository?.project
        }
        let selectedRoots = Set(card.links.map(\.repository) + [repository?.root].compactMap { $0 })
        let hasChoices = projectRepositories.contains { !selectedRoots.contains($0.root) }
        if !card.links.isEmpty || hasChoices {
            GridRow(alignment: .top) {
                Text(String(localized: "Linked worktrees")).padding(.top, 3)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(card.links) { link in
                        HStack {
                            Text(PromptTemplate.targetPath(link.path, workspace: repository?.project?.root ?? ""))
                                .lineLimit(1).truncationMode(.middle).help(link.path)
                            Text(String(link.branch.prefix(18))).font(.caption).foregroundStyle(.secondary).help(link.branch)
                            Button {
                                card.linkedWorktrees = card.links.filter { $0.id != link.id }
                                error = ""
                            } label: { Image(systemName: "minus.circle") }.buttonStyle(.borderless)
                        }
                    }
                    if let pendingLink {
                        HStack {
                            Menu(pendingLink.name) {
                                ForEach(linkChoices) { tree in
                                    Button("\(tree.branch) · \(tree.path)") { addLink(tree) }
                                }
                            }.disabled(linkChoices.isEmpty)
                            Button(String(localized: "Cancel")) { self.pendingLink = nil }
                        }
                    } else if hasChoices {
                        HStack(spacing: 8) {
                            Button(String(localized: "Link another repository"), systemImage: "plus") {
                                showingRepositories = true
                            }
                            .disabled(selected == nil)
                            .popover(isPresented: $showingRepositories, arrowEdge: .bottom) {
                                LinkedRepositoryPicker(repositories: projectRepositories, selectedRoots: selectedRoots) { repo in
                                    showingRepositories = false
                                    linkChoices = []
                                    pendingLink = repo
                                }
                            }
                            if card.links.isEmpty {
                                Text(String(localized: "Optional")).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .task(id: pendingLink?.id) {
                    guard let pendingLink else { return }
                    let loaded = await store.loadTrees(for: pendingLink)
                    guard !Task.isCancelled, self.pendingLink == pendingLink else { return }
                    if loaded.isEmpty {
                        error = store.failed[pendingLink.id] ?? String(localized: "This repository has no available worktrees.")
                        self.pendingLink = nil
                    } else if loaded.count == 1 { addLink(loaded[0]) }
                    else { linkChoices = loaded }
                }
            }
        }
    }

    var body: some View {
        FormSheet(title: existing ? String(localized: "Edit Card") : String(localized: "New Card"), width: 490) {
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 15) {
                GridRow {
                    Text(String(localized: "Repository"))
                    repositoryField
                }
                GridRow {
                    Text(String(localized: "Worktree"))
                    Picker(
                        String(localized: "Worktree"),
                        selection: Binding(
                            get: { selected?.path ?? "" },
                            set: { path in
                                if let tree = choices.first(where: { $0.path == path }) { choose(tree) }
                            })
                    ) {
                        Text(loading ? String(localized: "Loading…") : String(localized: "Select Worktree")).tag("")
                            .disabled(true)
                        ForEach(choices) { tree in Text(tree.branch).tag(tree.path) }
                    }.labelsHidden().disabled(loading || choices.isEmpty)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if !card.path.isEmpty {
                    GridRow {
                        Color.clear.frame(width: 1, height: 1)
                        Text(card.path).font(.caption).foregroundStyle(.secondary).lineLimit(2).truncationMode(.middle)
                    }
                }
                linkedField
                GridRow {
                    Text(String(localized: "Task Name"))
                    TextField(String(localized: "Filled in when you select a worktree"), text: $card.name)
                }
                GridRow(alignment: .top) {
                    HStack(spacing: 5) {
                        Text(String(localized: "Context Links"))
                        Button {
                            showingContextHelp.toggle()
                        } label: {
                            Image(systemName: "questionmark.circle")
                                .foregroundStyle(.secondary)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .controlHover()
                        .help(String(localized: "Optional. Add links to PRDs, designs, issues, or project trackers so AI can quickly understand your business context."))
                        .popover(isPresented: $showingContextHelp) {
                            Text(String(localized: "Optional. Add links to PRDs, designs, issues, or project trackers so AI can quickly understand your business context."))
                                .frame(width: 260, alignment: .leading)
                                .padding(12)
                        }
                    }.padding(.top, 4)
                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(contextLinkRows.indices, id: \.self) { index in
                            HStack(spacing: 6) {
                                TextField(String(localized: "Label (optional)"), text: $contextLinkRows[index].label)
                                    .frame(width: 104)
                                TextField(String(localized: "HTTP or HTTPS URL"), text: $contextLinkRows[index].url)
                                Button {
                                    removeContextLink(at: index)
                                } label: {
                                    Image(systemName: "minus.circle")
                                }
                                .buttonStyle(.borderless)
                                .foregroundStyle(.secondary)
                                .help(String(localized: "Remove Link"))
                                .disabled(hasOnlyEmptyContextLink)
                            }
                        }
                        Button {
                            guard contextLinkRows.count < 5 else { return }
                            contextLinkRows.append(ContextLink())
                        } label: {
                            Text("+ \(String(localized: "Add Link"))")
                        }
                        .buttonStyle(.borderless)
                        .disabled(contextLinkRows.count >= 5)
                    }
                }
                GridRow {
                    Text(String(localized: "List Options"))
                    HStack(spacing: 18) {
                        Toggle(
                            String(localized: "Pin"),
                            isOn: Binding(get: { card.pinnedAt != nil }, set: { card.pinnedAt = $0 ? .now : nil }))
                        Toggle(
                            String(localized: "Favorites"),
                            isOn: Binding(get: { card.favorite == true }, set: { card.favorite = $0 }))
                    }.toggleStyle(.checkbox)
                }
            }.textFieldStyle(.roundedBorder)
            if !error.isEmpty { Text(error).foregroundStyle(.red).font(.callout) }
        } actions: {
            if existing {
                Button(role: .destructive) { deleting = true } label: {
                    Text(String(localized: "Delete Card")).foregroundStyle(.red)
                }
            }
            Spacer()
            Button(String(localized: "Cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
            Button(String(localized: "Save"), action: commit).keyboardShortcut(.defaultAction).disabled(
                loading || selected == nil || pendingLink != nil)
        }
        .disabled(checking)
        .task(id: repository?.id) { await loadTrees() }
        .sheet(isPresented: $deleting) {
            if let saved = store.data.cards.first(where: { $0.id == card.id }) {
                DeleteCardSheet(store: store, card: saved) { dismiss() }
            }
        }
    }

    private func commit() {
        guard let repository, let selected, selected.repository == repository.root, selected.hostId == repository.host?.id else {
            error = String(localized: "Select a worktree in this repository.")
            return
        }
        card.repositoryRoot = repository.root
        card.hostId = repository.host?.id
        card.name = card.name.trimmingCharacters(in: .whitespacesAndNewlines)
        contextLinkRows = contextLinkRows.map {
            ContextLink(id: $0.id, label: $0.label.trimmingCharacters(in: .whitespacesAndNewlines), url: $0.url.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        guard !card.name.isEmpty else {
            error = String(localized: "Enter a task name.")
            return
        }
        for link in contextLinkRows {
            if link.url.isEmpty {
                if !link.label.isEmpty {
                    error = String(localized: "Enter a URL for each labeled context link, or remove the empty URL.")
                    return
                }
            } else if link.validURL == nil {
                error = String(localized: "Enter a valid HTTP or HTTPS context link, or leave it blank.")
                return
            }
        }
        card.contextLinks = contextLinkRows.filter { !$0.url.isEmpty }
        let value = card
        let repositories = store.discovered
        checking = true
        Task {
            defer { checking = false }
            do {
                _ = try await Task.detached {
                    try GitService.validateSelection(value, tree: selected, repositories: repositories)
                }.value
                if store.saveCard(value, in: repository, after: afterCardID) {
                    store.query = ""
                    if store.section == .repositories { store.section = value.group.isEmpty ? .all : .group(value.group) }
                    dismiss()
                } else {
                    error = store.issue ?? String(localized: "Could not save changes.")
                }
            } catch { self.error = error.localizedDescription }
        }
    }

    private func removeContextLink(at index: Int) {
        guard contextLinkRows.indices.contains(index) else { return }
        if contextLinkRows.count == 1 {
            contextLinkRows[index].label = ""
            contextLinkRows[index].url = ""
        } else {
            contextLinkRows.remove(at: index)
        }
    }

}
