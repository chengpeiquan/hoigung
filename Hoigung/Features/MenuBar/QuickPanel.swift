import SwiftUI

struct QuickPanel: View {
    let store: Store
    @State private var query = ""
    @State private var filter = SectionID.all
    @State private var history = false
    @State private var selected: Card?
    @State private var historyReload = 0
    @State private var historyLoading = false
    private var showingHistory: Bool { history || selected != nil }
    private var refreshTitle: String {
        showingHistory ? String(localized: "Refresh chat history") : String(localized: "Refresh worktrees")
    }

    var body: some View {
        VStack(spacing: PanelLayout.gap) {
            HStack(spacing: PanelLayout.gap) {
                if let selected {
                    Button {
                        self.selected = nil
                        history = false
                        historyLoading = false
                    } label: {
                        ActionIcon(symbol: "chevron.left", tone: .primary)
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel(String(localized: "Back"))
                        .help(String(localized: "Back to worktrees"))
                    Text(selected.name).font(.headline).lineLimit(1)
                } else {
                    Picker(String(localized: "View"), selection: $history) {
                        Text(String(localized: "Worktree")).tag(false)
                        Text(String(localized: "Recent Chats")).tag(true)
                    }.labelsHidden().pickerStyle(.segmented).controlHover()
                }
                Spacer(minLength: 0)
                Button {
                    if showingHistory { historyReload += 1 } else { store.refresh() }
                } label: {
                    ActionIcon(symbol: "arrow.clockwise", tone: .primary)
                }.buttonStyle(.plain).disabled(showingHistory ? historyLoading : store.scanning)
                    .accessibilityLabel(refreshTitle).help(refreshTitle)
                Button {
                    store.showManager(.all, nil)
                } label: {
                    ActionIcon(symbol: "gearshape", tone: .primary)
                }.buttonStyle(.plain).accessibilityLabel(String(localized: "Open Hoigung")).help(
                    String(localized: "Open Hoigung"))
            }.frame(height: PanelLayout.controlHeight).padding(.horizontal, PanelLayout.inset)
            if showingHistory {
                let paths = selected.map { [$0.path] } ?? Array(Set(store.active.map(\.path))).sorted()
                ConversationList(store: store, paths: paths, panelReload: historyReload, panelLoading: $historyLoading)
            } else {
                quickList
            }
            if let issue = store.issue {
                HStack {
                    Text(issue).font(.caption).foregroundStyle(.red).lineLimit(3)
                    Spacer()
                    Button(String(localized: "Close"), systemImage: "xmark") { store.issue = nil }.labelStyle(.iconOnly)
                        .buttonStyle(.plain).controlHover()
                }.padding(.horizontal, PanelLayout.inset)
            }
        }
        .padding(.top, PanelLayout.gap)
        .padding(.bottom, PanelLayout.listInset)
        .onChange(of: store.activeGroups) { _, groups in
            if case .group(let name) = filter, !groups.contains(name) { filter = .all }
        }
        .onDisappear {
            selected = nil
            query = ""
            history = false
        }
    }

    @ViewBuilder private var quickList: some View {
        let matches = store.cards(.all, search: query)
        let counts = matches.reduce(into: [String: Int]()) { $0[$1.group, default: 0] += 1 }
        let cards = matches.filter { filter == .all || filter == .group($0.group) }
        if store.active.count >= PanelLayout.searchThreshold {
            SearchField(query: $query).padding(.horizontal, PanelLayout.inset)
        }
        ScrollView(.horizontal) {
            HStack(spacing: 3) {
                ForEach([SectionID.all] + store.activeGroups.map(SectionID.group), id: \.self) { group in
                    let current = group == filter
                    Button {
                        filter = group
                    } label: {
                        Text(
                            "\(group == .all ? String(localized: "All") : group.title)  \(group == .all ? matches.count : counts[group.title, default: 0])"
                        )
                        .font(.callout).padding(.horizontal, PanelLayout.rowInset).frame(
                            height: PanelLayout.controlHeight
                        )
                        .background(current ? Color.primary.opacity(0.1) : .clear, in: .rect(cornerRadius: 6))
                        .controlHover()
                    }.buttonStyle(.plain).foregroundStyle(current ? .primary : .secondary)
                }
            }
        }.scrollIndicators(.hidden).frame(height: PanelLayout.controlHeight)
            .padding(.horizontal, PanelLayout.inset)
        Divider().frame(height: PanelLayout.dividerHeight).opacity(0.5)
        if cards.isEmpty {
            PanelEmptyState(
                message: query.isEmpty ? String(localized: "No data") : String(localized: "No results"),
                systemImage: "square.stack.3d.up")
        } else {
            PanelRows(items: cards) { card in
                CardView(store: store, card: card, compact: true) { selected = card }
            }.id(filter)
        }
    }
}
