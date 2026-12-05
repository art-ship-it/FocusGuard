import AppKit
import Foundation
import UserNotifications

@MainActor
final class BackgroundUsageMonitor {
    private let defaults = UserDefaults(suiteName: "com.arthurandco.focusguard") ?? .standard
    private var activeBundleIdentifier: String?
    private var activeSince = Date.now
    private var dayKey = Self.key(for: .now)
    private var observer: NSObjectProtocol?
    private var ticker: Task<Void, Never>?

    func start() {
        loadToday()
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let bundleID = (notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier else { return }
            Task { @MainActor in self?.switchTo(bundleID) }
        }
        if let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier {
            activeBundleIdentifier = bundleID
            activeSince = .now
        }
        ticker = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }
                self.recordElapsed()
            }
        }
        RunLoop.main.run()
    }

    private func switchTo(_ bundleID: String) {
        recordElapsed()
        activeBundleIdentifier = bundleID
        activeSince = .now
    }

    private func recordElapsed() {
        let today = Self.key(for: .now)
        if today != dayKey {
            dayKey = today
            defaults.set([String: TimeInterval](), forKey: "usage.seconds.\(dayKey)")
        }
        guard let bundleID = activeBundleIdentifier else { return }
        let elapsed = max(0, Date.now.timeIntervalSince(activeSince))
        guard elapsed >= 0.8 else { return }
        var values = defaults.dictionary(forKey: "usage.seconds.\(dayKey)") as? [String: TimeInterval] ?? [:]
        values[bundleID, default: 0] += elapsed
        defaults.set(values, forKey: "usage.seconds.\(dayKey)")
        defaults.set(Date.now.timeIntervalSince1970, forKey: "usage.lastUpdated")
        activeSince = .now
    }

    private func loadToday() {
        let today = Self.key(for: .now)
        if today != dayKey { dayKey = today }
        if defaults.dictionary(forKey: "usage.seconds.\(dayKey)") == nil {
            defaults.set([String: TimeInterval](), forKey: "usage.seconds.\(dayKey)")
        }
    }

    private static func key(for date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

@main
struct FocusGuardMonitorAgent {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        Task { @MainActor in
            BackgroundUsageMonitor().start()
        }
        app.run()
    }
}
