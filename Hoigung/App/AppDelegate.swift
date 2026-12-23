import AppKit
import Carbon.HIToolbox
import SwiftUI

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuItemValidation {
    private let store = Store()
    private let panel = MenuPanel()
    private var status: NSStatusItem!
    private var manager: NSWindow?
    private var waitingForRepositories = false
    private var hotKey: EventHotKeyRef?

    private var backgroundLaunch = false

    func applicationWillFinishLaunching(_ notification: Notification) {
        backgroundLaunch = CommandLine.arguments.contains("--background")
            || NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAELaunchedAsLogInItem) != nil
        if backgroundLaunch { NSApp.setActivationPolicy(.accessory) }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(reopenManager),
            name: .init(Bundle.main.bundleIdentifier! + ".showManager"), object: nil)
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.autosaveName = "Hoigung"
        if let button = status.button {
            button.image =
                NSImage(named: "HoigungStatus")
                ?? NSImage(systemSymbolName: "arrow.triangle.branch", accessibilityDescription: "Hoigung")
            button.image?.size = NSSize(width: 18, height: 18)
            button.image?.accessibilityDescription = "Hoigung"
            button.image?.isTemplate = true
            button.toolTip = "Hoigung"
            button.target = self
            button.action = #selector(togglePanel)
        }
        store.closePanel = { [weak self] in self?.panel.dismiss() }
        store.showManager = { [weak self] section, session in self?.showWindow(section, session: session) }
        store.showNewCardMenu = { [weak self] in self?.showNewCardMenu() }
        store.registerShortcut = { [weak self] value in self?.setShortcut(value) ?? false }
        installMenu()
        store.updates.startAutomaticChecks()
        installHotKeyHandler()
        if !setShortcut(store.data.shortcut) {
            store.issue = String(localized: "This shortcut is in use. Choose another one in Settings.")
        }
        if backgroundLaunch || NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAELaunchedAsLogInItem) != nil {
            NSApp.setActivationPolicy(.accessory)
        } else {
            showWindow(.all)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showWindow()
        return false
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, window === manager else { return }
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        if manager?.isVisible == true && !store.failed.isEmpty { store.refresh() }
    }

    @objc func togglePanel() {
        guard let button = status.button else { return }
        if panel.isVisible {
            panel.dismiss()
            return
        }
        panel.present(below: button, store: store)
        store.refresh()
    }

    func showWindow(_ section: SectionID? = nil, session: CardEditSession? = nil) {
        panel.dismiss()
        let switchingToRegular = NSApp.activationPolicy() != .regular
        if switchingToRegular { NSApp.setActivationPolicy(.regular) }
        if manager == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 980, height: 660),
                styleMask: [.titled, .closable, .resizable, .miniaturizable, .fullSizeContentView], backing: .buffered,
                defer: false)
            window.title = "Hoigung"
            window.titlebarAppearsTransparent = true
            window.titlebarSeparatorStyle = .none
            window.toolbarStyle = .unified
            window.isReleasedWhenClosed = false
            window.delegate = self
            window.contentViewController = NSHostingController(rootView: ManagerView(store: store))
            window.setContentSize(NSSize(width: 980, height: 660))
            window.center()
            window.setFrameAutosaveName("HoigungManager")
            manager = window
        }
        if let section, store.editing == nil {
            store.section = section
            store.query = ""
        }
        guard let window = manager else { return }
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
        if switchingToRegular {
            DispatchQueue.main.async { [weak window] in
                guard let window, window.isVisible, !window.isMiniaturized else { return }
                NSApp.activate()
                window.makeKeyAndOrderFront(nil)
            }
        } else {
            NSApp.activate()
        }
        store.refresh()
        if let session, store.editing == nil { store.editing = session }
    }

    @objc private func preferences() { showWindow(.settings) }

    private var canShowNewCardMenu: Bool {
        store.section.supportsNewCardMenu && !waitingForRepositories && manager != nil
            && manager?.attachedSheet == nil && store.editing == nil && NSApp.modalWindow == nil
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        menuItem.action != #selector(showNewCardMenu) || canShowNewCardMenu
    }

    @objc private func showNewCardMenu() {
        guard canShowNewCardMenu, let manager else { return }
        if !manager.isKeyWindow { showWindow() }
        if !store.hasLoadedRepositories || store.discovering {
            let section = store.section
            let discovery = store.discoverRepositories()
            waitingForRepositories = true
            Task {
                await discovery.value
                waitingForRepositories = false
                guard manager.isKeyWindow, store.section == section else { return }
                showNewCardMenu()
            }
            return
        }
        let choices = store.newCardRepositories
        guard let first = choices.first else {
            addLocalRepository()
            return
        }
        if choices.count == 1 {
            store.newCard(in: first)
            return
        }
        let menu = NSMenu()
        let names = Dictionary(grouping: choices, by: \.displayName)
        for repository in choices {
            let title = names[repository.displayName]?.count == 1 ? repository.displayName : "\(repository.displayName) · \(repository.root)"
            let item = menu.addItem(withTitle: title, action: #selector(selectRepository(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = repository
            item.toolTip = repository.root
        }
        switch store.section {
        case .group: break
        default:
            menu.addItem(.separator())
            menu.addItem(
                withTitle: String(localized: "Add Local Repository…"), action: #selector(addLocalRepository),
                keyEquivalent: ""
            ).target = self
        }
        let layout = manager.contentLayoutRect
        let position: NSPoint
        if let event = NSApp.currentEvent, event.type == .leftMouseUp, event.window === manager,
            layout.contains(event.locationInWindow) {
            position = event.locationInWindow
        } else if let anchor = store.newCardMenuAnchor, anchor.window === manager, !anchor.isHiddenOrHasHiddenAncestor {
            position = NSPoint(x: anchor.convert(anchor.bounds, to: nil).minX, y: layout.maxY)
        } else {
            position = NSPoint(x: layout.maxX - menu.size.width - 12, y: layout.maxY)
        }
        menu.popUp(positioning: nil, at: manager.convertPoint(toScreen: position), in: nil)
    }

    @objc private func selectRepository(_ item: NSMenuItem) {
        if let repository = item.representedObject as? Repository { store.newCard(in: repository) }
    }

    @objc private func addLocalRepository() { store.addRepository(createCard: true) }

    @objc private func checkForUpdates() {
        showWindow(.settings)
        Task { await store.updates.check() }
    }
    @objc private func reopenManager(_ notification: Notification) { showWindow() }

    private func installMenu() {
        let menu = NSMenu()
        func submenu(_ name: String) -> NSMenu {
            let item = menu.addItem(withTitle: name, action: nil, keyEquivalent: "")
            let sub = NSMenu(title: name)
            item.submenu = sub
            return sub
        }
        let appMenu = submenu("Hoigung")
        appMenu.addItem(withTitle: String(localized: "Settings…"), action: #selector(preferences), keyEquivalent: ",")
            .target = self
        appMenu.addItem(withTitle: String(localized: "Check for Updates"), action: #selector(checkForUpdates), keyEquivalent: "")
            .target = self
        appMenu.addItem(.separator())
        appMenu.addItem(
            withTitle: String(localized: "Quit Hoigung"), action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q")
        let file = submenu(String(localized: "File"))
        file.addItem(withTitle: String(localized: "New Card"), action: #selector(showNewCardMenu), keyEquivalent: "n")
            .target = self
        file.addItem(
            withTitle: String(localized: "Show Worktree Panel"), action: #selector(togglePanel), keyEquivalent: "k"
        ).target = self
        file.addItem(
            withTitle: String(localized: "Close Window"), action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w")
        let edit = submenu(String(localized: "Edit"))
        for (name, action, key) in [
            (String(localized: "Undo"), "undo:", "z"), (String(localized: "Cut"), "cut:", "x"),
            (String(localized: "Copy"), "copy:", "c"), (String(localized: "Paste"), "paste:", "v"),
            (String(localized: "Select All"), "selectAll:", "a"),
        ] {
            edit.addItem(withTitle: name, action: Selector(action), keyEquivalent: key)
        }
        NSApp.mainMenu = menu
    }

    private func installHotKeyHandler() {
        var event = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(
            GetApplicationEventTarget(),
            { _, _, _ in
                Task { @MainActor in (NSApp.delegate as? AppDelegate)?.togglePanel() }
                return noErr
            }, 1, &event, nil, nil)
    }

    private func setShortcut(_ key: String) -> Bool {
        let keys = [
            "H": kVK_ANSI_H, "D": kVK_ANSI_D, "W": kVK_ANSI_W,
            "G": kVK_ANSI_G, "J": kVK_ANSI_J, "K": kVK_ANSI_K,
        ]
        var next: EventHotKeyRef?
        if !key.isEmpty {
            guard let code = keys[key],
                RegisterEventHotKey(
                    UInt32(code), UInt32(controlKey | optionKey),
                    EventHotKeyID(signature: 0x484F_4947, id: UInt32(code)), GetApplicationEventTarget(), 0, &next)
                    == noErr
            else { return false }
        }
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = next
        return true
    }
}
