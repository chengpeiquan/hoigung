import SwiftUI

struct CardView: View {
    let store: Store
    let card: Card
    var compact = false
    let history: () -> Void
    @State private var copyID: UUID?
    private var pinned: Bool { card.pinnedAt != nil }
    private var defaultAction: CardAction { store.data.defaultCardAction }
    private var actionHelp: String {
        switch defaultAction {
        case .codex: String(localized: "Open a new Codex draft without sending it")
        case .copyPrompt: String(localized: "Check the branch and copy the prompt to the clipboard")
        }
    }

    private func perform(_ action: CardAction) {
        store.perform(action, on: card) { copyID = UUID() }
    }

    private func openEditor(_ draft: Card, after sourceID: String? = nil) {
        let session = CardEditSession(card: draft, afterCardID: sourceID)
        if compact { store.showManager(store.section, session) } else { store.editing = session }
    }

    private func duplicate() {
        Task {
            if !store.hasLoadedRepositories || store.discovering {
                await store.discoverRepositories().value
            }
            guard store.editing == nil, store.deletingCard == nil else { return }
            openEditor(store.duplicateDraft(for: card), after: card.id)
        }
    }

    @ViewBuilder private var actions: some View {
        if card.archived != true {
            Group {
                switch defaultAction {
                case .codex:
                    Button(String(localized: "Copy Prompt"), systemImage: "doc.on.doc") { perform(.copyPrompt) }
                case .copyPrompt:
                    Button(String(localized: "Open in Codex"), systemImage: "arrow.up.forward.app") { perform(.codex) }
                }
            }.disabled(store.unavailable(card) != nil || store.checkingCard)
            Divider()
            Button(
                pinned ? String(localized: "Unpin") : String(localized: "Pin"),
                systemImage: pinned ? "pin.slash" : "pin"
            ) {
                store.updateCard(card) { $0.pinnedAt = pinned ? nil : .now }
            }
            Button(
                card.favorite == true
                    ? String(localized: "Remove from Favorites") : String(localized: "Add to Favorites"),
                systemImage: card.favorite == true ? "star.slash" : "star"
            ) {
                store.updateCard(card) { $0.favorite = $0.favorite != true }
            }
            Divider()
        }
        Button(String(localized: "Chat History"), systemImage: "clock.arrow.circlepath", action: history)
        let links = card.validContextLinks
        if links.count == 1, let link = links.first, let url = link.validURL {
            let label = link.label.trimmingCharacters(in: .whitespacesAndNewlines)
            Button(
                label.isEmpty
                    ? String(localized: "Open Context Link")
                    : String(format: String(localized: "Open %@"), label),
                systemImage: "doc.text"
            ) {
                NSWorkspace.shared.open(url)
                store.closePanel()
            }
        } else if links.count > 1 {
            Menu(String(localized: "Open Context Links"), systemImage: "doc.text") {
                ForEach(links) { link in
                    if let url = link.validURL {
                        let label = link.label.trimmingCharacters(in: .whitespacesAndNewlines)
                        Button(label.isEmpty ? (url.host ?? link.url) : label) {
                            NSWorkspace.shared.open(url)
                            store.closePanel()
                        }
                    }
                }
            }
        }
        if !card.isRemote {
            Button(String(localized: "Show in Finder"), systemImage: "folder") {
                NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: card.path)
                store.closePanel()
            }
        }
        Button(editorTitle, systemImage: "chevron.left.forwardslash.chevron.right") { store.openInEditor(card) }
        Divider()
        Button(String(localized: "Edit Card…"), systemImage: "pencil") { openEditor(card) }
        Button(String(localized: "Duplicate as New Card…"), systemImage: "plus.square.on.square", action: duplicate)
            .disabled(store.editing != nil || store.deletingCard != nil)
        Button(
            card.archived == true ? String(localized: "Restore Card") : String(localized: "Archive Card"),
            systemImage: "archivebox"
        ) {
            store.updateCard(card) { $0.archived = $0.archived != true }
        }
        Divider()
        Button(String(localized: "Delete Card"), systemImage: "trash", role: .destructive) {
            if compact { store.showManager(store.section, nil) }
            store.deletingCard = card
        }.disabled(store.editing != nil || store.deletingCard != nil)
    }

    private var editorTitle: String {
        String(format: String(localized: "Open in %@"), store.editor(for: card)?.name ?? String(localized: "Editor"))
    }

    private var repository: Repository? {
        guard let identifier = store.repositoryID(for: card) else { return nil }
        return store.repositories.first { $0.id == identifier }
            ?? card.repositoryRoot.map { Repository(root: $0, name: URL(filePath: $0).lastPathComponent) }
    }

    private var worktreeTitle: String {
        guard let repository else { return card.directory }
        return card.path == repository.root ? repository.name : "\(repository.name) / \(card.directory)"
    }

    var body: some View {
        let problem = store.unavailable(card)
        Button {
            perform(defaultAction)
        } label: {
            if compact {
                compactCard(problem: problem)
            } else {
                dashboardCard(problem: problem)
            }
        }
        .buttonStyle(PanelRowStyle(compact: compact))
        .disabled(problem != nil || card.archived == true)
        .help(problem ?? actionHelp)
        .overlay(alignment: compact ? .trailing : .bottomTrailing) {
            controls.padding(.trailing, compact ? PanelLayout.cardInset : 17)
                .padding(.bottom, compact ? 0 : 17)
        }
        .contextMenu { actions }
        .overlay {
            if let copyID {
                Label(String(localized: "Prompt Copied"), systemImage: "checkmark.circle.fill")
                    .font(.callout.weight(.medium))
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.regularMaterial, in: Capsule())
                    .allowsHitTesting(false)
                    .task(id: copyID) {
                        try? await Task.sleep(for: .milliseconds(1400))
                        if !Task.isCancelled { self.copyID = nil }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.15), value: copyID)
    }

    private func compactCard(problem: String?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Text(card.name).font(.system(size: 13, weight: .semibold))
                Text(groupName)
                    .font(.caption).foregroundStyle(.secondary)
                    .frame(maxWidth: 66).fixedSize()
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color.primary.opacity(0.09), in: Capsule())
                flags
            }
            HStack(spacing: 4) {
                if let repositoryName = card.isRemote ? repoHostName : repository?.name {
                    Text(repositoryName)
                        .font(.callout).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                        .frame(maxWidth: 84, alignment: .leading).fixedSize()
                        .help(repositoryName)
                    Text("·").foregroundStyle(.tertiary)
                }
                Text(card.branch + (card.links.isEmpty ? "" : "  +\(card.links.count)"))
                    .font(.system(.callout, design: .monospaced)).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.middle)
                if let problem {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        .accessibilityLabel(problem).help(problem)
                }
            }
        }
        .lineLimit(1)
        .padding(.trailing, controlsWidth + 6)
    }

    private func dashboardCard(problem: String?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(card.name).font(.system(size: 16, weight: .semibold)).lineLimit(1)
                branch
                Label(worktreeTitle, systemImage: "folder")
                    .font(.caption).foregroundStyle(.tertiary).lineLimit(1).truncationMode(.middle)
                    .help(card.path)
            }
            HStack(spacing: 6) {
                Text(groupName)
                    .font(.callout.weight(.semibold)).lineLimit(1)
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 9).padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.2), in: Capsule())
                flags
                if let problem { Text(problem).font(.caption).lineLimit(1).foregroundStyle(.orange) }
                Spacer(minLength: 0)
                Color.clear.frame(width: controlsWidth, height: ActionIcon.size)
            }
        }
    }

    private var groupName: String { card.group.isEmpty ? String(localized: "Ungrouped") : card.group }

    private var branch: some View {
        Label(card.isRemote ? "\(repoHostName) · \(card.branch)" : card.branch + (card.links.isEmpty ? "" : "  +\(card.links.count)"), systemImage: card.isRemote ? "network" : "arrow.triangle.branch")
            .help(([card.path] + card.links.map(\.path)).joined(separator: "\n"))
            .font(.system(.callout, design: .monospaced))
            .lineLimit(1).truncationMode(.middle).foregroundStyle(.secondary)
    }

    private var repoHostName: String {
        repository?.host?.name ?? String(localized: "SSH")
    }

    @ViewBuilder private var flags: some View {
        if pinned {
            Image(systemName: "pin.fill").font(.caption).accessibilityLabel(String(localized: "Pinned"))
        }
        if card.favorite == true {
            Image(systemName: "star.fill").font(.caption).foregroundStyle(.yellow).accessibilityLabel(
                String(localized: "Favorite"))
        }
    }

    private var controlsWidth: CGFloat { 2 * ActionIcon.size + PanelLayout.gap }

    private var controls: some View {
        HStack(spacing: PanelLayout.gap) {
            Button { store.openInEditor(card) } label: {
                ActionIcon(symbol: "chevron.left.forwardslash.chevron.right")
            }.buttonStyle(.plain).accessibilityLabel(editorTitle).help(editorTitle)
            Menu {
                actions
            } label: {
                ActionIcon(symbol: "ellipsis.circle")
            }.menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
                .accessibilityLabel(String(localized: "More Actions")).help(String(localized: "More Actions"))
        }
    }
}

struct DeleteCardSheet: View {
    let store: Store
    let card: Card
    var onDelete: () -> Void = {}

    var body: some View {
        RemovalSheet(
            title: String(localized: "Delete card “\(card.name)”?"),
            message: String(
                localized: "Only the shortcut will be deleted. The worktree, branch and chat history will stay intact."),
            actionTitle: String(localized: "Delete Card")
        ) {
            if store.deleteCard(card) { onDelete() }
        }
    }
}
