import Foundation

struct CardEditSession: Identifiable {
    let card: Card
    var afterCardID: String?
    var id: String { card.id }
}

extension Store {
    func deleteCard(_ card: Card) -> Bool {
        modify { $0.cards.removeAll { $0.id == card.id } }
    }

    func newCard(in repository: Repository) {
        guard editing == nil, discovered.contains(repository) else { return }
        let name = group(for: repository) ?? ""
        editing = CardEditSession(card: Card(group: name, repositoryRoot: repository.root, hostId: repository.host?.id))
    }

    func cardRepositories(prioritizing name: String) -> [Repository] {
        var preferred: [Repository] = []
        var others: [Repository] = []
        for repository in repositories where failed[repository.id] == nil {
            if (group(for: repository) ?? "") == name {
                preferred.append(repository)
            } else {
                others.append(repository)
            }
        }
        return preferred + others
    }

    func duplicateDraft(for card: Card) -> Card {
        let root = repositoryID(for: card)
        let all = repositories
        let source = all.first { $0.id == root }
        let peers = all.filter { !card.group.isEmpty && group(for: $0) == card.group }
        let start = peers.firstIndex { $0.id == root }.map { $0 + 1 } ?? 0
        let next = (peers.dropFirst(start) + peers.prefix(start)).first {
            $0.id != root && failed[$0.id] == nil
        }
        let target = next ?? source
        return Card(
            name: card.name, group: target.flatMap { group(for: $0) } ?? "",
            contextLinks: card.contextLinks.map { ContextLink(label: $0.label, url: $0.url) },
            repositoryRoot: target?.root ?? card.repositoryRoot, hostId: target == nil ? card.hostId : target?.host?.id)
    }

    func saveCard(_ card: Card, in repository: Repository, after sourceID: String? = nil) -> Bool {
        guard discovered.contains(repository), card.repositoryRoot == repository.root, card.hostId == repository.host?.id else { return false }
        let saved = modify { next in
            if !next.repositories.contains(where: { $0.id == repository.id }) { next.repositories.append(repository) }
            for link in card.links {
                if let linked = discovered.first(where: { $0.root == link.repository && $0.host == nil }),
                    !next.repositories.contains(where: { $0.id == linked.id }) { next.repositories.append(linked) }
            }
            if let index = next.cards.firstIndex(where: { $0.id == card.id }) {
                next.cards[index] = card
            } else if let sourceID, let sourceIndex = next.cards.firstIndex(where: { $0.id == sourceID }) {
                next.cards.insert(card, at: sourceIndex + 1)
            } else {
                next.cards.append(card)
            }
        }
        if saved { refresh() }
        return saved
    }

    func cards(_ group: SectionID, search: String) -> [Card] {
        let filtered = data.cards.filter { card in
            guard search.isEmpty || card.matches(search, hostName: host(for: card)?.name) else { return false }
            if group == .archived { return card.archived == true }
            guard card.archived != true else { return false }
            switch group {
            case .favorites: return card.favorite == true
            case .recent: return card.lastOpened != nil
            case .group(let name): return card.group == name
            default: return true
            }
        }
        if group == .recent {
            return filtered.sorted { ($0.lastOpened ?? .distantPast) > ($1.lastOpened ?? .distantPast) }
        }
        if group == .archived { return filtered }
        return filtered.sorted { ($0.pinnedAt ?? .distantPast) > ($1.pinnedAt ?? .distantPast) }
    }

    func updateCard(_ card: Card, change: (inout Card) -> Void) {
        if let index = data.cards.firstIndex(where: { $0.id == card.id }) {
            modify { change(&$0.cards[index]) }
        }
    }

    func unavailable(_ card: Card) -> String? {
        guard let tree = tree(for: card) else {
            return scanning ? nil : String(localized: "Worktree unavailable")
        }
        guard tree.branch == card.branch else { return String(localized: "Branch changed") }
        for link in card.links where !trees.contains(where: { $0.hostId == nil && $0.workspace == tree.workspace && LinkedWorktree($0) == link }) {
            return scanning ? nil : String(localized: "Check the linked worktree and its branch.")
        }
        return nil
    }

    @discardableResult func save(_ card: Card) -> Bool {
        return modify { next in
            if let index = next.cards.firstIndex(where: { $0.id == card.id }) {
                next.cards[index] = card
            } else {
                next.cards.append(card)
            }
        }
    }
}
