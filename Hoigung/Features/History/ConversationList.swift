import SwiftUI

struct ConversationList: View {
    let store: Store
    let selection: [Card]
    var panelReload: Int? = nil
    var panelLoading: Binding<Bool>? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [Conversation] = []
    @State private var query = ""
    @State private var error: String?
    @State private var loading = true
    @State private var reload = 0
    var body: some View {
        VStack(spacing: PanelLayout.gap) {
            HStack(spacing: PanelLayout.gap) {
                SearchField(query: $query, placeholder: String(localized: "Search chat history"))
                if panelReload == nil {
                    Button(String(localized: "Refresh"), systemImage: "arrow.clockwise") { reload += 1 }
                        .labelStyle(.iconOnly).buttonStyle(.plain).controlHover().disabled(loading).help(
                            String(localized: "Refresh chat history"))
                }
            }.padding(.horizontal, PanelLayout.inset)
            if panelReload != nil {
                Divider().frame(height: PanelLayout.dividerHeight).opacity(0.5)
            }
            let matches = rows.filter { query.isEmpty || $0.title.localizedStandardContains(query) }
            if loading && rows.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if matches.isEmpty {
                let message = error ?? (query.isEmpty ? String(localized: "No data") : String(localized: "No results"))
                let icon = error == nil ? "bubble.left.and.bubble.right" : "exclamationmark.triangle"
                if panelReload != nil {
                    PanelEmptyState(message: message, systemImage: icon)
                } else {
                    ContentUnavailableView(message, systemImage: icon)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                if let error {
                    Text(error).font(.caption).foregroundStyle(.orange).lineLimit(2).help(error)
                }
                PanelRows(items: matches) { row in
                    Button {
                        if panelReload == nil { dismiss() }
                        store.resume(row)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(row.title).font(.system(size: 13, weight: .semibold)).lineLimit(panelReload == nil ? 2 : 1)
                            HStack {
                                if let host = row.hostName {
                                    Text(host)
                                    Text("·")
                                }
                                Text(URL(filePath: row.path).lastPathComponent).lineLimit(1).truncationMode(.middle)
                                Spacer()
                                Text(row.updated, format: .dateTime.month().day().hour().minute())
                            }.font(.caption).foregroundStyle(.secondary)
                        }
                    }.buttonStyle(PanelRowStyle())
                }
            }
        }
        .task(id: panelReload ?? reload) {
            loading = true
            panelLoading?.wrappedValue = true
            error = nil
            let trees = store.trees
            let cards = store.data.cards
            let template = store.data.template
            let result = await CodexService.history(selection, trees: trees, cards: cards, template: template)
            guard !Task.isCancelled else { return }
            rows = result.rows
            error = result.errors.isEmpty ? nil : result.errors.joined(separator: "\n")
            loading = false
            panelLoading?.wrappedValue = false
        }
    }
}
