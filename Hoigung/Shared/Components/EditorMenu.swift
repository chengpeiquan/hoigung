import SwiftUI

struct EditorMenu: View {
    let store: Store
    let scope: EditorScope
    var parentGroup: String? = nil

    private var inheritedTitle: String {
        let identifier = store.data.editorIdentifier(group: parentGroup)
        let editor = EditorService.resolve(preferred: identifier, installed: store.editors)
        let name = editor?.name ?? String(localized: "Unavailable")
        if parentGroup != nil { return String(localized: "Use Group Editor (\(name))") }
        return String(localized: "Use Global Default (\(name))")
    }

    var body: some View {
        let selected = store.data[editor: scope] ?? ""
        Menu(String(localized: "Code Editor"), systemImage: "chevron.left.forwardslash.chevron.right") {
            Picker(String(localized: "Code Editor"), selection: Binding(
                get: { selected },
                set: { identifier in
                    store.modify { $0[editor: scope] = identifier.isEmpty ? nil : identifier }
                })
            ) {
                Text(inheritedTitle).tag("")
                ForEach(store.editors) { editor in Text(editor.name).tag(editor.bundleIdentifier) }
                if !selected.isEmpty && !store.editors.contains(where: { $0.bundleIdentifier == selected }) {
                    Text(String(localized: "The selected editor is not installed.")).tag(selected).disabled(true)
                }
            }.pickerStyle(.inline).labelsHidden()
            Divider()
            Button(String(localized: "Choose Another App…")) { store.chooseEditor(for: scope) }
        }
    }
}
