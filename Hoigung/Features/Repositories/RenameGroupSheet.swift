import SwiftUI

struct RenameGroupSheet: View {
    let store: Store
    let original: String
    @State private var draft: String
    @State private var error: String?
    @State private var didSave = false
    @Environment(\.dismiss) private var dismiss

    init(store: Store, original: String) {
        self.store = store
        self.original = original
        _draft = State(initialValue: original)
    }

    var body: some View {
        let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let conflict = didSave ? nil : store.renameConflict(original, to: name)
        FormSheet(title: String(localized: "Rename Group")) {
            TextField(String(localized: "Group Name"), text: $draft).textFieldStyle(.roundedBorder)
            if let message = conflict ?? error {
                Text(message).foregroundStyle(.red).font(.callout)
            } else {
                Text(
                    String(
                        localized: "All repositories and cards in “\(original)” will be updated, including archived cards.")
                )
                .font(.callout).foregroundStyle(.secondary)
            }
        } actions: {
            Button(String(localized: "Cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
            Button(String(localized: "Save")) {
                do {
                    try store.renameGroup(original, to: name)
                    didSave = true
                    error = nil
                    dismiss()
                } catch { self.error = error.localizedDescription }
            }.keyboardShortcut(.defaultAction).disabled(didSave || conflict != nil || name == original)
        }
    }
}
