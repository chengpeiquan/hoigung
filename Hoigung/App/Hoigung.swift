import AppKit

@main @MainActor enum Hoigung {
    static func main() {
        let application = NSApplication.shared
        guard let identifier = Bundle.main.bundleIdentifier else { return }
        let background =
            CommandLine.arguments.contains("--background")
            || NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAELaunchedAsLogInItem)
                != nil
        func existingInstance() -> NSRunningApplication? {
            NSRunningApplication.runningApplications(withBundleIdentifier: identifier).first {
                !$0.isTerminated && $0.processIdentifier != ProcessInfo.processInfo.processIdentifier
                    && $0.isFinishedLaunching
            }
        }
        func focusExisting(_ running: NSRunningApplication) {
            guard !background else { return }
            running.activate(options: [])
            DistributedNotificationCenter.default().postNotificationName(
                .init(identifier + ".showManager"), object: nil, userInfo: nil, deliverImmediately: true)
        }
        if let running = existingInstance() {
            focusExisting(running)
            return
        }
        let lockURL = Storage.directory.appending(path: "instance.lock")
        do {
            try FileManager.default.createDirectory(
                at: lockURL.deletingLastPathComponent(), withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700])
        } catch {
            NSAlert(error: error).runModal()
            return
        }
        let descriptor = Darwin.open(lockURL.path, O_RDWR | O_CREAT | O_CLOEXEC, 0o600)
        guard descriptor >= 0 else {
            NSAlert(error: NSError(domain: NSPOSIXErrorDomain, code: Int(errno))).runModal()
            return
        }
        defer { Darwin.close(descriptor) }
        guard flock(descriptor, LOCK_EX | LOCK_NB) == 0 else {
            if let running = existingInstance() { focusExisting(running) }
            return
        }
        let delegate = AppDelegate()
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }
}
