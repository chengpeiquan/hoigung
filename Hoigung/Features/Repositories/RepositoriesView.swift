import SwiftUI

enum RepositoryOutline {
    struct Row: Identifiable {
        let repository: Repository
        let depth: Int
        let expanded: Bool?
        var id: String { repository.id }
    }

    static func rows(_ repositories: [Repository], toggled: Set<String>, searching: Bool) -> [Row] {
        var children = [String: [Repository]]()
        for repository in repositories {
            let parent = repositories.filter {
                repository.host == nil && $0.project == repository.project && repository.root.hasPrefix($0.root + "/")
            }.max { $0.root.count < $1.root.count }
            children[parent?.id ?? "", default: []].append(repository)
        }
        var result: [Row] = []
        func append(_ key: String, depth: Int) {
            for repo in children[key] ?? [] {
                let nested = children[repo.id] ?? []
                let initial = nested.contains { !$0.isSubmodule }
                let expanded = searching || initial != toggled.contains(repo.id)
                result.append(Row(repository: repo, depth: depth, expanded: nested.isEmpty || searching ? nil : expanded))
                if expanded { append(repo.id, depth: depth + 1) }
            }
        }
        append("", depth: 0)
        return result
    }
}

struct RepositoriesView: View {
    let store: Store
    @State private var grouping: Repository?
    @State private var query = ""
    @AppStorage("repositoriesByProject") private var byProject = true
    @State private var toggled: Set<String> = []

    private var filteredGroups: [String: [Repository]] {
        var result: [String: [Repository]] = [:]
        for repository in store.repositories {
            let parent = repository.isSubmodule ? store.discovered.filter {
                !$0.isSubmodule && $0.project == repository.project && repository.root.hasPrefix($0.root + "/")
            }.max { $0.root.count < $1.root.count } : nil
            let group = store.group(for: repository) ?? parent.flatMap { store.group(for: $0) } ?? ""
            if repository.matches(query, group: group.isEmpty ? String(localized: "Ungrouped") : group) {
                let key = byProject ? repository.project?.root ?? repository.host?.name ?? group : group
                result[key, default: []].append(repository)
            }
        }
        return result
    }

    private func repositoryRow(_ row: RepositoryOutline.Row) -> some View {
        let repository = row.repository
        return HStack(spacing: 12) {
            if let expanded = row.expanded {
                Button {
                    if !toggled.insert(row.id).inserted { toggled.remove(row.id) }
                } label: {
                    Image(systemName: expanded ? "chevron.down" : "chevron.right").frame(width: 12)
                }.buttonStyle(.plain).accessibilityLabel(String(localized: "Nested repositories"))
            }
            Image(systemName: repository.host == nil ? "folder.fill" : "network").font(.title2).foregroundStyle(.tint)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(repository.name).fontWeight(.medium).lineLimit(1)
                    if repository.isSubmodule {
                        Text(String(localized: "Submodule")).font(.caption).foregroundStyle(.secondary)
                    } else if !byProject, let project = repository.project, project.root != repository.root {
                        Text(project.name).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    if byProject, let group = store.group(for: repository) {
                        Text(group).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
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
        }.padding(.vertical, 4).padding(.leading, CGFloat(row.depth) * 24 + (row.expanded == nil ? 24 : 0))
    }

    var body: some View {
        let sections = filteredGroups
        let names = byProject ? sections.keys.sorted {
            (sections[$0]?.first?.project?.name ?? $0).localizedStandardCompare(sections[$1]?.first?.project?.name ?? $1) == .orderedAscending
        } : store.orderedGroups(Set(sections.keys))
        let visible = names.flatMap { sections[$0] ?? [] }
        ScrollViewReader { proxy in
            repositoryList(sections: sections, names: names, visible: visible)
                .onChange(of: query) {
                    if let first = names.first { proxy.scrollTo(first, anchor: .top) }
                }
                .onChange(of: store.discovered) { previous, current in
                    guard !previous.isEmpty, store.discoveryError == nil else { return }
                    let added = Set(current.map(\.id)).subtracting(previous.map(\.id))
                    if let first = visible.first(where: { added.contains($0.id) }) {
                        proxy.scrollTo(first.id, anchor: .center)
                    }
                }
        }
        .searchable(text: $query, placement: .toolbar, prompt: String(localized: "Search repositories"))
        .toolbar {
            Picker(String(localized: "Repositories"), selection: $byProject) {
                Text(String(localized: "By project")).tag(true)
                Text(String(localized: "By group")).tag(false)
            }.pickerStyle(.segmented).labelsHidden()
        }
        .opacity(store.hasLoadedRepositories ? 1 : 0)
        .allowsHitTesting(store.hasLoadedRepositories)
        .accessibilityHidden(!store.hasLoadedRepositories)
        .onAppear { store.discoverRepositories() }
        .sheet(item: $grouping) { repository in
            GroupEditor(store: store, repository: repository)
        }
    }

    private func repositoryList(sections: [String: [Repository]], names: [String], visible: [Repository]) -> some View {
        DetailPage {
            ForEach(names, id: \.self) { name in
                let repositories = sections[name] ?? []
                let title = byProject ? repositories.first?.project?.name ?? name : name
                let entries = RepositoryOutline.rows(repositories, toggled: toggled, searching: !query.isEmpty)
                DetailSection(title.isEmpty ? String(localized: "Ungrouped") : title) {
                    ForEach(entries) { row in
                        if row.id != entries.first?.id { Divider() }
                        repositoryRow(row).id(row.id)
                    }
                }
            }
            if visible.isEmpty && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ContentUnavailableView {
                    Label(String(localized: "No results"), systemImage: "magnifyingglass")
                } actions: {
                    Button(String(localized: "Clear Search")) { query = "" }
                }
            } else {
                Text(String(localized: "Repositories come from Codex. Add a project in Codex, then refresh this list."))
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let error = store.discoveryError {
                HStack {
                    Text(error).foregroundStyle(.secondary)
                    Spacer()
                    Button(String(localized: "Retry")) { store.discoverRepositories() }
                }
            }
            if visible.contains(where: { $0.host != nil && store.failed[$0.id] != nil }) {
                DetailSection(String(localized: "SSH")) {
                    Text(String(localized: "Check the remote project in Codex and verify SSH access in Terminal."))
                    Button(String(localized: "Retry")) { store.refresh() }.disabled(store.scanning)
                }
            }
            if visible.contains(where: { $0.host == nil && store.failed[$0.id] != nil }) {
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
    }
}
