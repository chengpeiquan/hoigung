import SwiftUI

struct RepositoriesView: View {
    let store: Store
    @State private var removing: Repository?
    @State private var grouping: Repository?

    private var groups: [String: [Repository]] {
        Dictionary(grouping: store.repositories) { store.group(for: $0) ?? "" }
    }

    private func repositoryRow(_ repository: Repository) -> some View {
        let manual = store.data.repositories.contains { $0.id == repository.id }
        let fromCodex = store.discovered.contains { $0.id == repository.id }
        return HStack(spacing: 12) {
            Image(systemName: repository.host == nil ? "folder.fill" : "network").font(.title2).foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(repository.name).fontWeight(.medium).lineLimit(1)
                    if fromCodex { Text("Codex").font(.caption).foregroundStyle(.secondary) }
                }
                Text(repository.host == nil ? repository.root : "\(repository.host?.name ?? "") · \(repository.root)")
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1).truncationMode(.head).help(
                    repository.root)
            }
            Spacer(minLength: 4)
            if let message = store.failed[repository.id] {
                Text(String(localized: "Unavailable")).foregroundStyle(.orange).help(message)
            }
            Menu {
                Button(String(localized: "Set Group…")) { grouping = repository }
                EditorMenu(store: store, scope: .repository(repository.id), parentGroup: store.group(for: repository))
                if manual && !fromCodex {
                    Button(String(localized: "Remove Repository"), role: .destructive) { removing = repository }
                }
            } label: {
                ActionIcon(symbol: "ellipsis.circle")
            }
            .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
            .accessibilityLabel(String(localized: "Manage \(repository.name)")).help(
                String(localized: "Manage \(repository.name)"))
            Button {
                store.newCard(in: repository)
            } label: {
                ActionIcon(symbol: "plus")
            }.buttonStyle(.plain).accessibilityLabel(String(localized: "Add a card to \(repository.name)"))
                .help(String(localized: "Add a card to \(repository.name)")).disabled(store.scanning)
        }.padding(.vertical, 4)
    }

    var body: some View {
        let sections = groups
        DetailPage {
            ForEach(store.orderedGroups(Set(sections.keys)), id: \.self) { name in
                let repositories = sections[name] ?? []
                DetailSection(name.isEmpty ? String(localized: "Ungrouped") : name) {
                    ForEach(repositories) { repository in
                        if repository.id != repositories.first?.id { Divider() }
                        repositoryRow(repository)
                    }
                }
            }
            DetailSection(
                footer: String(
                    localized: "Click + next to a repository to add a card. The menu bar shows only saved cards.")
            ) {
                Button(String(localized: "Add Local Repository…"), systemImage: "folder.badge.plus") {
                    store.addRepository()
                }
                if store.discovered.contains(where: { $0.host != nil }) {
                    Text(String(localized: "SSH hosts are discovered from Codex. Add a remote project in Codex to see its worktrees here."))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            if let error = store.discoveryError {
                HStack {
                    Text(error).foregroundStyle(.secondary)
                    Spacer()
                    Button(String(localized: "Retry")) { store.discoverRepositories() }
                }
            }
            if store.repositories.contains(where: { $0.host != nil && store.failed[$0.id] != nil }) {
                DetailSection(String(localized: "SSH")) {
                    Text(String(localized: "Check the remote project in Codex and verify SSH access in Terminal."))
                    Button(String(localized: "Retry")) { store.refresh() }.disabled(store.scanning)
                }
            }
            if store.repositories.contains(where: { $0.host == nil && store.failed[$0.id] != nil }) {
                DetailSection(String(localized: "Check Folder Access")) {
                    Text(
                        String(
                            localized:
                                "Check that the repository has not moved. For repositories in Documents, allow Hoigung to access Documents in System Settings → Privacy & Security → Files and Folders, then try again."
                        ))
                    HStack {
                        Button(String(localized: "Retry")) { store.refresh() }.disabled(store.scanning)
                        Button(String(localized: "Open Files and Folders Settings")) {
                            if let url = URL(
                                string:
                                    "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders")
                            {
                                NSWorkspace.shared.open(url)
                            }
                        }
                    }
                }
            }
        }
        .opacity(store.hasLoadedRepositories ? 1 : 0)
        .allowsHitTesting(store.hasLoadedRepositories)
        .accessibilityHidden(!store.hasLoadedRepositories)
        .onAppear { store.discoverRepositories() }
        .sheet(item: $grouping) { repository in
            GroupEditor(store: store, repository: repository)
        }
        .sheet(item: $removing) { repository in
            RemovalSheet(
                title: String(localized: "Remove this repository from the list?"),
                message: String(
                    localized:
                        "\(repository.root)\nExisting cards will be available again when you add this repository back."),
                actionTitle: String(localized: "Remove Repository")
            ) {
                store.modify { $0.repositories.removeAll { $0.id == repository.id } }
                store.refresh()
            }
        }
    }
}
