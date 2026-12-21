import SwiftUI

private struct NewCardMenuAnchor: NSViewRepresentable {
    let store: Store

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ view: NSView, context: Context) {
        store.newCardMenuAnchor = view
    }
}

struct ManagerView: View {
    private struct GroupTarget: Identifiable {
        let id: String
    }

    @Bindable var store: Store
    @State private var history: Card?
    @State private var renaming: GroupTarget?
    @State private var deletingGroup: GroupTarget?
    @State private var groupFrames: [SectionID: CGRect] = [:]
    @GestureState private var insertion: GroupInsertion?
    private var refreshing: Bool { store.scanning || store.discovering }

    private func groupDrag(_ source: SectionID, groups: [SectionID]) -> some Gesture {
        DragGesture(minimumDistance: 5, coordinateSpace: .global)
            .updating($insertion) { value, indicator, _ in
                indicator = GroupInsertion(source: source, point: value.location, groups: groups, frames: groupFrames)
            }
            .onEnded { value in
                guard
                    let drop = GroupInsertion(
                        source: source, point: value.location, groups: groups, frames: groupFrames),
                    let from = groups.firstIndex(of: drop.source), let target = groups.firstIndex(of: drop.target),
                    groups == store.sidebarGroups.map(SectionID.group)
                else { return }
                store.moveGroups(from: IndexSet(integer: from), to: target + (drop.below ? 1 : 0))
            }
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $store.section) {
                Section(String(localized: "Workspace")) {
                    Label(String(localized: "All Worktrees"), systemImage: "square.grid.2x2")
                        .badge(store.active.count)
                        .tag(SectionID.all)
                    Label(String(localized: "Favorites"), systemImage: "star").tag(SectionID.favorites)
                    Label(String(localized: "Recent"), systemImage: "clock").tag(SectionID.recent)
                }
                let groups = store.sidebarGroups.map(SectionID.group)
                if !groups.isEmpty {
                    Section(String(localized: "Groups")) {
                        ForEach(groups, id: \.self) { group in
                            let name = group.title
                            Label(name, systemImage: "folder")
                                .badge(store.active.filter { $0.group == name }.count)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                                .onGeometryChange(for: CGRect.self) {
                                    $0.frame(in: .global)
                                } action: { frame in
                                    groupFrames[group] = frame
                                }
                                .onDisappear { groupFrames[group] = nil }
                                .overlay(alignment: insertion?.below == true ? .bottom : .top) {
                                    if insertion?.target == group {
                                        Capsule().fill(.tint).frame(height: 2).allowsHitTesting(false)
                                    }
                                }
                                .highPriorityGesture(groupDrag(group, groups: groups))
                                .contextMenu {
                                    Button(String(localized: "Rename Group…"), systemImage: "pencil") {
                                        renaming = GroupTarget(id: name)
                                    }
                                    EditorMenu(store: store, scope: .group(name))
                                    Divider()
                                    if let index = groups.firstIndex(of: group) {
                                        Button(String(localized: "Move Up"), systemImage: "arrow.up") {
                                            store.moveGroups(from: IndexSet(integer: index), to: index - 1)
                                        }.disabled(index == 0)
                                        Button(String(localized: "Move Down"), systemImage: "arrow.down") {
                                            store.moveGroups(from: IndexSet(integer: index), to: index + 2)
                                        }.disabled(index == groups.count - 1)
                                    }
                                    Divider()
                                    Button(String(localized: "Delete Group"), systemImage: "trash", role: .destructive) {
                                        deletingGroup = GroupTarget(id: name)
                                    }
                                }
                                .tag(group)
                        }
                    }
                }
                Section(String(localized: "Manage")) {
                    Label(String(localized: "Repositories"), systemImage: "folder.badge.gearshape").tag(
                        SectionID.repositories)
                    Label(String(localized: "Prompt Template"), systemImage: "text.quote").tag(SectionID.template)
                    Label(String(localized: "Archived"), systemImage: "archivebox").tag(SectionID.archived)
                    Label(String(localized: "Settings"), systemImage: "gearshape")
                        .badge(store.updates.hasUpdate ? 1 : 0).tag(SectionID.settings)
                }
            }
            .navigationSplitViewColumnWidth(min: 170, ideal: 204, max: 265)
            .navigationTitle("Hoigung")
        } detail: {
            Group {
                switch store.section {
                case .repositories: RepositoriesView(store: store)
                case .template: TemplateEditor(store: store)
                case .settings: SettingsView(store: store)
                default: collection
                }
            }
            .navigationTitle(store.section.title)
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    if store.section.supportsNewCardMenu {
                        Button(action: store.showNewCardMenu) {
                            Image(systemName: "plus")
                        }
                        .background { NewCardMenuAnchor(store: store).allowsHitTesting(false) }
                        .accessibilityLabel(String(localized: "New Card")).help(String(localized: "New Card"))
                    }
                    Button {
                        store.refresh()
                        switch store.section {
                        case .all, .group, .repositories: store.discoverRepositories()
                        default: break
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .opacity(refreshing ? 0 : 1)
                            .overlay { if refreshing { ProgressView().controlSize(.small) } }
                    }
                    .accessibilityLabel(refreshing ? String(localized: "Refreshing") : String(localized: "Refresh"))
                    .disabled(refreshing).help(String(localized: "Refresh repositories and worktrees"))
                }
            }
        }
        .frame(minWidth: 730, minHeight: 510)
        .onChange(of: store.section) { store.query = "" }
        .onChange(of: store.sidebarGroups) { _, groups in
            if case .group(let group) = store.section, !groups.contains(group) {
                store.section = .all
            }
        }
        .sheet(item: $renaming) { target in
            RenameGroupSheet(store: store, original: target.id)
        }
        .sheet(item: $deletingGroup) { target in DeleteGroupSheet(store: store, name: target.id) }
        .sheet(item: $store.editing) { session in CardEditor(store: store, session: session) }
        .sheet(item: $store.deletingCard) { card in DeleteCardSheet(store: store, card: card) }
        .sheet(item: $history) { card in
            VStack(spacing: 14) {
                HStack {
                    Text(card.name).font(.headline).lineLimit(1)
                    Spacer()
                    Button(String(localized: "Done")) { history = nil }.keyboardShortcut(.cancelAction)
                }.padding(.horizontal, PanelLayout.inset)
                ConversationList(store: store, paths: [card.path])
            }.padding(.vertical, 16).frame(width: 490, height: 470)
        }
        .sheet(
            isPresented: Binding(
                get: { store.issue != nil && store.editing == nil }, set: { if !$0 { store.issue = nil } })
        ) {
            FormSheet(title: "Hoigung") {
                Text(store.issue ?? "").fixedSize(horizontal: false, vertical: true)
            } actions: {
                Button(String(localized: "OK")) { store.issue = nil }.keyboardShortcut(.defaultAction)
            }
        }
    }

    @ViewBuilder private var createCardAction: some View {
        if store.discovering {
            ProgressView().controlSize(.small)
        } else if store.section == .all && store.repositories.isEmpty {
            Button(String(localized: "Go to Repositories")) { store.section = .repositories }
                .buttonStyle(.borderedProminent)
        } else {
            Button(String(localized: "New Card"), systemImage: "plus", action: store.showNewCardMenu)
                .buttonStyle(.borderedProminent)
        }
    }

    private var collection: some View {
        let cards = store.cards(store.section, search: store.query)
        return DetailPage {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 282), spacing: 16)], spacing: 16) {
                ForEach(cards) { card in
                    CardView(store: store, card: card) { history = card }
                }
            }
            if !store.failed.isEmpty {
                HStack {
                    Label(
                        String(localized: "Unreadable repositories: \(store.failed.count)"),
                        systemImage: "exclamationmark.triangle")
                    Spacer()
                    Button(String(localized: "Check Repositories")) { store.section = .repositories }
                }
            }
        }
        .id(store.section)
        .overlay {
            if cards.isEmpty {
                ContentUnavailableView {
                    Label(
                        store.query.isEmpty ? String(localized: "No data") : String(localized: "No results"),
                        systemImage: "square.stack.3d.up")
                } actions: {
                    if !store.query.isEmpty {
                        Button(String(localized: "Clear Search")) { store.query = "" }
                    } else if store.section.supportsNewCardMenu {
                        createCardAction
                    }
                }
            }
        }
        .task(id: store.section) {
            guard store.section.supportsNewCardMenu, !store.hasLoadedRepositories else { return }
            store.discoverRepositories()
        }
        .searchable(text: $store.query, placement: .toolbar, prompt: String(localized: "Search worktrees"))
    }
}
