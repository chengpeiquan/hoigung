import SwiftUI

struct SearchField: View {
    @Binding var query: String
    var placeholder = String(localized: "Search cards, groups, branches or paths")
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(placeholder, text: $query).textFieldStyle(.plain)
            if !query.isEmpty {
                Button(String(localized: "Clear"), systemImage: "xmark.circle.fill") { query = "" }
                    .labelStyle(.iconOnly).buttonStyle(.plain).foregroundStyle(.secondary).controlHover()
            }
        }
        .padding(.horizontal, PanelLayout.rowInset).frame(height: PanelLayout.controlHeight)
        .background(.primary.opacity(0.07), in: .rect(cornerRadius: 7))
    }
}
