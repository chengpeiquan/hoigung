import SwiftUI

struct LinkedRepositoryPicker: View {
    let repositories: [Repository]
    let selectedRoots: Set<String>
    let choose: (Repository) -> Void

    @State private var query = ""
    @State private var toggled: Set<String> = []
    @State private var hovered: String?

    var body: some View {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = repositories.filter { $0.matches(term, group: "") }
        let rows = RepositoryOutline.rows(matches, toggled: toggled, searching: !term.isEmpty)
        VStack(spacing: 8) {
            SearchField(query: $query, placeholder: String(localized: "Search repositories"))
            if rows.isEmpty {
                Text(String(localized: "No results")).foregroundStyle(.secondary).frame(height: 72)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(rows) { row in repositoryRow(row) }
                    }
                }
                .id(term)
                .frame(height: CGFloat(min(rows.count, 8)) * 32)
            }
        }
        .padding(10).frame(width: 380)
    }

    private func repositoryRow(_ row: RepositoryOutline.Row) -> some View {
        let repo = row.repository
        let selected = selectedRoots.contains(repo.root)
        return HStack(spacing: 2) {
            if let expanded = row.expanded {
                Button {
                    if !toggled.insert(row.id).inserted { toggled.remove(row.id) }
                } label: {
                    Image(systemName: expanded ? "chevron.down" : "chevron.right")
                        .font(.caption.bold()).foregroundStyle(.secondary)
                        .frame(width: 22, height: 28).contentShape(Rectangle())
                }
                .accessibilityLabel(String(localized: "Nested repositories") + ": " + repo.name)
            } else {
                Color.clear.frame(width: 22, height: 1)
            }
            Button { choose(repo) } label: {
                HStack(spacing: 7) {
                    Image(systemName: repo.isSubmodule ? "shippingbox" : "folder.fill").foregroundStyle(.tint)
                    Text(repo.name).lineLimit(1).truncationMode(.middle)
                    Spacer(minLength: 0)
                    if selected {
                        Text(String(localized: "Already selected")).font(.caption)
                    } else if repo.isSubmodule {
                        Text(String(localized: "Submodule")).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .frame(height: 32).contentShape(Rectangle())
            }
            .disabled(selected).help(repo.root)
        }
        .buttonStyle(.plain)
        .padding(.leading, CGFloat(row.depth) * 14).padding(.trailing, 12)
        .background(.primary.opacity(hovered == row.id && !selected ? 0.08 : 0), in: .rect(cornerRadius: 6))
        .onHover { hovered = $0 ? row.id : nil }
    }
}
