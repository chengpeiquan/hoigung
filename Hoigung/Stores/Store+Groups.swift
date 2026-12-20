import SwiftUI

extension Store {
    var activeGroups: [String] {
        orderedGroups(Set(active.map(\.group)).subtracting([""]))
    }

    var sidebarGroups: [String] {
        groupNames(in: active)
    }

    var newCardRepositories: [Repository] {
        let available = repositories.filter { failed[$0.root] == nil }
        guard case .group(let name) = section else { return available }
        return available.filter { group(for: $0) == name }
    }

    func orderedGroups(_ names: Set<String>) -> [String] {
        var remaining = names
        let ungrouped = remaining.remove("") != nil
        let order = data.groupOrder ?? []
        let known = order.filter { remaining.remove($0) != nil }
        return known + remaining.sorted() + (ungrouped ? [""] : [])
    }

    func moveGroups(from offsets: IndexSet, to destination: Int) {
        let visible = sidebarGroups
        guard !offsets.isEmpty, offsets.allSatisfy(visible.indices.contains),
            (0...visible.count).contains(destination)
        else { return }
        var reordered = visible
        reordered.move(fromOffsets: offsets, toOffset: destination)
        guard reordered != visible else { return }
        let visibleNames = Set(visible)
        var replacements = reordered.makeIterator()
        let order = orderedGroups(visibleNames.union(groupNames)).map { name in
            visibleNames.contains(name) ? (replacements.next() ?? name) : name
        }
        modify { $0.groupOrder = order }
    }

    func group(for repository: Repository) -> String? {
        if let saved = data.repositoryGroups?[repository.root] { return saved.isEmpty ? nil : saved }
        let labels = Set(data.cards.filter { repositoryRoot(for: $0) == repository.root }.map(\.group))
        guard labels.count == 1, let name = labels.first, !name.isEmpty else { return nil }
        return name
    }

    func deleteGroup(_ name: String) -> Bool {
        guard groupNames.contains(name) else {
            issue = String(localized: "The original group no longer exists.")
            return false
        }
        let saved = modify { next in
            var assignments = (next.repositoryGroups ?? [:]).mapValues { $0 == name ? "" : $0 }
            next.groupOrder?.removeAll { $0 == name }
            next.groupEditors?.removeValue(forKey: name)
            for index in next.cards.indices where next.cards[index].group == name {
                if let root = repositoryRoot(for: next.cards[index]), assignments[root] == nil {
                    assignments[root] = ""
                }
                next.cards[index].group = ""
            }
            next.repositoryGroups = assignments
        }
        if saved && section == .group(name) { section = .all }
        return saved
    }

    var groupNames: [String] {
        groupNames(in: data.cards)
    }

    private func groupNames(in cards: [Card]) -> [String] {
        let saved = data.repositoryGroups?.values.map { $0 } ?? []
        let names = (saved + cards.map(\.group)).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return orderedGroups(Set(names).subtracting(["", String(localized: "Ungrouped")]))
    }

    func renameConflict(_ original: String, to name: String) -> String? {
        if name.isEmpty || name == String(localized: "Ungrouped") {
            return String(localized: "Enter a valid group name.")
        }
        let names = groupNames
        guard names.contains(original) else { return String(localized: "The original group no longer exists.") }
        if names.contains(where: { $0 != original && $0.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
            return String(localized: "A group with this name already exists.")
        }
        return nil
    }

    func renameGroup(_ original: String, to draft: String) throws {
        let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if let conflict = renameConflict(original, to: name) { throw AppError(conflict) }
        guard name != original else { return }
        let saved = modify { next in
            next.repositoryGroups = next.repositoryGroups?.mapValues { $0 == original ? name : $0 }
            next.groupOrder = next.groupOrder?.filter { $0 != name }.map { $0 == original ? name : $0 }
            let editor = next.groupEditors?.removeValue(forKey: original)
            next.groupEditors?[name] = editor
            for index in next.cards.indices where next.cards[index].group == original {
                next.cards[index].group = name
            }
        }
        guard saved else {
            let message = issue ?? String(localized: "Could not save the group.")
            issue = nil
            throw AppError(message)
        }
        if section == .group(original) { section = .group(name) }
    }

    func setGroup(_ group: String, for repository: Repository) -> Bool {
        let ids = Set(data.cards.filter { repositoryRoot(for: $0) == repository.root }.map(\.id))
        let name = group.trimmingCharacters(in: .whitespacesAndNewlines)
        return modify { next in
            next.repositoryGroups = (next.repositoryGroups ?? [:]).merging([repository.root: name]) { _, new in new }
            for index in next.cards.indices where ids.contains(next.cards[index].id) {
                next.cards[index].repositoryRoot = repository.root
                next.cards[index].group = name
            }
        }
    }
}
