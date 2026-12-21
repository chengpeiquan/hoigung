import AppKit
import SwiftUI

@MainActor final class MenuPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    private var outsideClick: Any?
    private var localClick: Any?

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        level = .popUpMenu
        collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary, .transient, .ignoresCycle]
        isReleasedWhenClosed = false
        animationBehavior = .none
    }

    func present(below button: NSStatusBarButton, store: Store) {
        guard let window = button.window else { return }
        let anchor = window.convertToScreen(button.convert(button.bounds, to: nil))
        let screen = window.screen ?? NSScreen.main
        guard let screen else { return }
        let bounds = screen.visibleFrame.insetBy(dx: 8, dy: 4)
        let top = min(bounds.maxY, anchor.minY - 2)
        let width = min(PanelLayout.width, bounds.width)
        let desired = PanelLayout.height(cardCount: store.active.count)
        let height = min(desired, max(0, top - bounds.minY))
        let left = min(max(bounds.minX, anchor.midX - width / 2), bounds.maxX - width)
        let frame = NSRect(x: left, y: top - height, width: width, height: height)
        let hosting = NSHostingView(rootView: QuickPanel(store: store).frame(width: width, height: height))
        hosting.sizingOptions = []
        let backdrop = NSGlassEffectView(frame: NSRect(origin: .zero, size: frame.size))
        backdrop.style = .regular
        backdrop.cornerRadius = 16
        hosting.frame = backdrop.bounds
        hosting.autoresizingMask = [.width, .height]
        backdrop.contentView = hosting
        backdrop.wantsLayer = true
        backdrop.layer?.cornerRadius = backdrop.cornerRadius
        backdrop.layer?.cornerCurve = .continuous
        backdrop.layer?.masksToBounds = true
        contentView = backdrop
        setFrame(frame, display: true)
        button.highlight(true)
        anchorButton = button
        makeKeyAndOrderFront(nil)
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        outsideClick = NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak self, weak store] _ in
            guard let self, let store else { return }
            if store.scanning || store.checkingCard { return }
            self.dismiss()
        }
        localClick = NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak self, weak window] event in
            if let self, let target = event.window, target !== self, target !== window, target.level < self.level {
                self.dismiss()
            }
            return event
        }
    }

    override func cancelOperation(_ sender: Any?) { dismiss() }

    private weak var anchorButton: NSStatusBarButton?

    func dismiss() {
        anchorButton?.highlight(false)
        anchorButton = nil
        if let localClick {
            NSEvent.removeMonitor(localClick)
            self.localClick = nil
        }
        if let outsideClick {
            NSEvent.removeMonitor(outsideClick)
            self.outsideClick = nil
        }
        orderOut(nil)
        contentView = nil
    }
}
