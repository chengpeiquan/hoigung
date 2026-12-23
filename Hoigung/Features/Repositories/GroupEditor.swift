import SwiftUI

struct GroupEditor: View {
    private enum Choice: Hashable {
        case ungrouped
        case existing(String)
        case create
    }

    let store: Store
    let repository: Repository
    private let names: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var choice: Choice
    @State private var draft = ""
    @State private var error: String?
    @State private var deleting = false
    @FocusState private var typing: Bool

    init(store: Store, repository: Repository) {
        self.store = store
        self.repository = repository
        names = store.groupNames
        let current = store.group(for: repository)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        _choice = State(initialValue: names.contains(current) ? .existing(current) : .ungrouped)
    }

    private var name: String {
        switch choice {
        case .ungrouped: ""
        case .existing(let value): value
        case .create: draft.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }

    private var conflict: String? {
        guard choice == .create else { return nil }
        if name == String(localized: "Ungrouped") { return String(localized: "Select “Ungrouped” instead.") }
        if let match = names.first(where: { $0.localizedCaseInsensitiveCompare(name) == .orderedSame }) {
            return String(localized: "Select the existing group “\(match)” instead.")
        }
        return nil
    }

    var body: some View {
        FormSheet(title: String(localized: "Set Group")) {
            Text(repository.displayName).fontWeight(.medium).lineLimit(2).help(repository.root)
            Picker(String(localized: "Group"), selection: $choice) {
                Text(String(localized: "Ungrouped")).tag(Choice.ungrouped)
                ForEach(names, id: \.self) { name in Text(name).tag(Choice.existing(name)) }
                Divider()
                Text(String(localized: "New Group…")).tag(Choice.create)
            }.labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
            if choice == .create {
                TextField(String(localized: "New Group Name"), text: $draft).textFieldStyle(.roundedBorder)
                    .focused($typing).onAppear { typing = true }
            }
            if let message = conflict ?? error {
                Text(message).foregroundStyle(.red).font(.callout)
            } else {
                Text(
                    choice == .ungrouped
                        ? String(localized: "Cards in this repository will appear in All Worktrees without a group.")
                        : String(localized: "All cards in this repository will move to the selected group.")
                )
                .font(.callout).foregroundStyle(.secondary)
            }
        } actions: {
            if case .existing = choice {
                Button(role: .destructive) { deleting = true } label: {
                    Text(String(localized: "Delete Group")).foregroundStyle(.red)
                }
                Spacer()
            }
            Button(String(localized: "Cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
            Button(String(localized: "Save")) {
                if store.setGroup(name, for: repository) {
                    dismiss()
                } else {
                    error = store.issue
                    store.issue = nil
                }
            }.keyboardShortcut(.defaultAction)
                .disabled(choice == .create && (name.isEmpty || conflict != nil))
        }
        .sheet(isPresented: $deleting) {
            DeleteGroupSheet(store: store, name: name) { dismiss() }
        }
    }
}

struct DeleteGroupSheet: View {
    let store: Store
    let name: String
    var onDelete: () -> Void = {}

    var body: some View {
        RemovalSheet(
            title: String(localized: "Delete group “\(name)”?"),
            message: String(localized: "All repositories and cards in this group will become ungrouped. Archived cards will stay archived. Nothing else will be deleted."),
            actionTitle: String(localized: "Delete Group")
        ) {
            if store.deleteGroup(name) { onDelete() }
        }
    }
}
