import Foundation
import Observation

@MainActor @Observable final class UpdateChecker {
    enum State: Equatable {
        case idle, checking, current, unavailable, failed
        case available(String)
    }

    static let releases = URL(string: "https://github.com/chengpeiquan/hoigung/releases/latest")!
    private static let interval: TimeInterval = 24 * 60 * 60
    private let defaults: UserDefaults
    private var schedule: Task<Void, Never>?
    private(set) var state = State.idle
    var hasUpdate: Bool {
        if case .available = state { return true }
        return false
    }
    let currentVersion: String
    var enabled: Bool {
        didSet {
            defaults.set(enabled, forKey: "checkForUpdatesDaily")
            startAutomaticChecks()
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        enabled = defaults.bool(forKey: "checkForUpdatesDaily")
        if enabled, let latest = defaults.string(forKey: "latestRelease"),
            Self.isNewer(latest, than: currentVersion) == true {
            state = .available(latest)
        }
    }

    func startAutomaticChecks() {
        schedule?.cancel()
        guard enabled else { return }
        schedule = Task { [weak self] in
            while !Task.isCancelled {
                guard let delay = self?.delayUntilCheck else { return }
                if delay > 0 {
                    do { try await Task.sleep(for: .seconds(delay)) } catch { return }
                } else {
                    await self?.check()
                }
            }
        }
    }

    private var delayUntilCheck: TimeInterval {
        let last = defaults.object(forKey: "lastUpdateCheck") as? Date ?? .distantPast
        return min(Self.interval, last.timeIntervalSinceNow + Self.interval)
    }

    func check() async {
        guard state != .checking else { return }
        let previous = state
        state = .checking
        defaults.set(Date(), forKey: "lastUpdateCheck")
        var request = URLRequest(url: Self.releases, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "HEAD"
        request.setValue("Hoigung/\(currentVersion)", forHTTPHeaderField: "User-Agent")
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            try Task.checkCancellation()
            state = Self.result(response: response as? HTTPURLResponse, current: currentVersion)
            switch state {
            case .available(let version): defaults.set(version, forKey: "latestRelease")
            case .current, .unavailable: defaults.removeObject(forKey: "latestRelease")
            default: break
            }
        } catch {
            state = Task.isCancelled ? previous : .failed
        }
    }

    static func result(response: HTTPURLResponse?, current: String) -> State {
        guard let response, let url = response.url, url.scheme == "https", url.host == releases.host,
            url.port == nil || url.port == 443, url.user == nil, url.password == nil
        else { return .failed }
        let root = releases.deletingLastPathComponent().pathComponents
        guard url.pathComponents.starts(with: root) else { return .failed }
        if response.statusCode == 404 { return .unavailable }
        guard response.statusCode == 200 else { return .failed }
        let destination = url.pathComponents.dropFirst(root.count)
        if destination.isEmpty { return .unavailable }
        guard destination.count == 2, destination.first == "tag", let tag = destination.last else { return .failed }
        let version = tag.hasPrefix("v") || tag.hasPrefix("V") ? String(tag.dropFirst()) : tag
        guard let newer = isNewer(version, than: current) else { return .failed }
        return newer ? .available(version) : .current
    }

    private static func isNewer(_ version: String, than current: String) -> Bool? {
        func components(_ value: String) -> [Int]? {
            let parts = value.split(separator: ".", omittingEmptySubsequences: false)
            let numbers = parts.compactMap { Int($0) }
            guard (1...3).contains(parts.count), numbers.count == parts.count,
                parts.allSatisfy({ $0.allSatisfy(\.isNumber) }) else { return nil }
            return numbers + Array(repeating: 0, count: 3 - numbers.count)
        }
        guard let remote = components(version), let local = components(current) else { return nil }
        return local.lexicographicallyPrecedes(remote)
    }
}
