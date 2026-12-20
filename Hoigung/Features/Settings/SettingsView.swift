import ServiceManagement
import SwiftUI

private struct SettingsRow: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            configuration.content
        }
    }
}

struct SettingsView: View {
    let store: Store
    @State private var login = SMAppService.mainApp.status == .enabled
    @State private var language = AppLanguage.preference

    var body: some View {
        DetailPage {
            DetailSection(String(localized: "General")) {
                LabeledContent(String(localized: "Language")) {
                    Picker(String(localized: "Language"), selection: $language) {
                        Text(String(localized: "Follow System")).tag(AppLanguage.system)
                        Text(verbatim: "简体中文").tag(AppLanguage.simplifiedChinese)
                        Text(verbatim: "English").tag(AppLanguage.english)
                    }.labelsHidden().fixedSize()
                        .onChange(of: language) { _, value in value.save() }
                }
                if language != AppLanguage.atLaunch {
                    Text(String(localized: "Quit and reopen Hoigung to apply the language change."))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Divider()
                LabeledContent(String(localized: "Keyboard Shortcut")) {
                    Picker(
                        String(localized: "Keyboard Shortcut"),
                        selection: Binding(
                            get: { store.data.shortcut },
                            set: { value in
                                guard value != store.data.shortcut else { return }
                                guard store.registerShortcut(value) else {
                                    store.issue = String(localized: "This shortcut is in use. Choose another one.")
                                    return
                                }
                                store.modify { $0.shortcut = value }
                            })
                    ) {
                        ForEach(["H", "D", "W", "G", "J", "K"], id: \.self) { key in Text("⌃ ⌥ \(key)").tag(key) }
                        Divider()
                        Text(String(localized: "Off")).tag("")
                    }.labelsHidden().fixedSize()
                }
                Divider()
                LabeledContent(String(localized: "Open at Login")) {
                    Toggle(
                        String(localized: "Open at Login"),
                        isOn: Binding(
                            get: { login },
                            set: { enabled in
                                do {
                                    if enabled {
                                        try SMAppService.mainApp.register()
                                    } else {
                                        try SMAppService.mainApp.unregister()
                                    }
                                    login = SMAppService.mainApp.status == .enabled
                                    if SMAppService.mainApp.status == .requiresApproval {
                                        SMAppService.openSystemSettingsLoginItems()
                                    }
                                } catch { store.issue = error.localizedDescription }
                            })
                    ).labelsHidden()
                }
            }
            DetailSection(String(localized: "Cards & Chats")) {
                LabeledContent(String(localized: "Default Card Action")) {
                    Picker(
                        String(localized: "Default Card Action"),
                        selection: Binding(
                            get: { store.data.defaultCardAction },
                            set: { value in store.modify { $0.defaultCardAction = value } })
                    ) {
                        Text(String(localized: "New Draft in Codex")).tag(CardAction.codex)
                        Text(String(localized: "Copy Prompt to Clipboard")).tag(CardAction.copyPrompt)
                    }.labelsHidden().fixedSize()
                }
                Divider()
                LabeledContent(String(localized: "Open directly in the worktree")) {
                    Toggle(
                        String(localized: "Open directly in the worktree"),
                        isOn: Binding(
                            get: { store.data.openWorktreeDirectly == true },
                            set: { enabled in
                                store.modify { $0.openWorktreeDirectly = enabled }
                            })
                    ).labelsHidden()
                }
                Text(
                    String(
                        localized:
                            "By default, Codex opens the main repository and the draft identifies the worktree. Enable this to open the worktree and its diff directly. Codex may list each folder as a separate workspace."
                    )
                )
                .font(.caption).foregroundStyle(.secondary)
            }
            editor
            localData
            updateSettings
            DetailSection(String(localized: "About")) {
                LabeledContent(String(localized: "GitHub Repository")) {
                    let repository = "chengpeiquan/hoigung"
                    Link(destination: URL(string: "https://github.com/\(repository)")!) {
                        HStack(spacing: 4) {
                            Text(repository)
                            Image(systemName: "arrow.up.right").imageScale(.small).accessibilityHidden(true)
                        }
                    }
                }
                Divider()
                Button(String(localized: "Quit Hoigung")) { NSApp.terminate(nil) }
            }
        }
        .toggleStyle(.switch)
        .labeledContentStyle(SettingsRow())
    }

    private var updateSettings: some View {
        @Bindable var updates = store.updates
        return DetailSection(String(localized: "Software Update")) {
            HStack {
                Text(String(localized: "Version"))
                Text(updates.currentVersion).foregroundStyle(.secondary)
                Spacer()
                Button(String(localized: "Check for Updates")) {
                    Task { await updates.check() }
                }.disabled(updates.state == .checking)
            }
            switch updates.state {
            case .idle: EmptyView()
            case .checking: ProgressView().controlSize(.small)
            case .current: Text(String(localized: "Hoigung is up to date."))
            case .unavailable: Text(String(localized: "No public release is available on GitHub."))
            case .failed: Text(String(localized: "Could not check for updates. Try again later.")).foregroundStyle(.red)
            case .available(let version):
                Link(String(localized: "Download Hoigung \(version) on GitHub"), destination: UpdateChecker.releases)
            }
            Divider()
            LabeledContent(String(localized: "Check GitHub daily")) {
                Toggle(String(localized: "Check GitHub daily"), isOn: $updates.enabled).labelsHidden()
            }
        }
    }

    private var localData: some View {
        DetailSection(String(localized: "Local Data")) {
            LabeledContent(
                String(localized: "Loaded"),
                value: String(
                    localized: "Repositories: \(store.data.repositories.count) · Worktrees: \(store.trees.count)"))
            Divider()
            Button(String(localized: "Show Configuration in Finder")) {
                NSWorkspace.shared.open(Storage.directory)
            }
        }
    }

    private var editor: some View {
        let installed = store.editors
        let selected = store.data.editorBundleIdentifier ?? installed.first?.id ?? ""
        let custom = store.data.additionalEditors?.contains { $0.bundleIdentifier == selected } == true
        return DetailSection(
            String(localized: "Code Editor"),
            footer: String(localized: "Opens the worktree folder so you can review its changes and edit files.")
        ) {
            LabeledContent(String(localized: "Default Editor")) {
                Picker(String(localized: "Default Editor"), selection: Binding(
                    get: { selected },
                    set: { value in
                        store.modify { $0.editorBundleIdentifier = value }
                    })
                ) {
                    if selected.isEmpty { Text(String(localized: "No editors found")).tag("") }
                    ForEach(installed) { editor in Text(editor.name).tag(editor.bundleIdentifier) }
                    if !selected.isEmpty && !installed.contains(where: { $0.bundleIdentifier == selected }) {
                        Text(String(localized: "The selected editor is not installed.")).tag(selected)
                    }
                }.labelsHidden().fixedSize().disabled(installed.isEmpty)
            }
            HStack {
                Button(String(localized: "Choose Another App…")) { store.chooseEditor() }
                if custom {
                    Button(String(localized: "Remove Selected App"), role: .destructive) {
                        store.removeEditor(selected)
                    }
                }
            }
        }
        .onAppear { store.refreshEditors() }
    }
}
