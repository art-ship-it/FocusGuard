import AppKit
import Combine
import Foundation
import Observation

/// Records foreground time for applications activated in the current macOS user session.
/// This is measurement only: it does not terminate, hide, or block applications.
@MainActor
@Observable
final class UsageMonitor {
    private(set) var secondsByAppToday: [String: TimeInterval] = [:]
    private(set) var activeBundleIdentifier: String?
    private var activeSince: Date?
    @ObservationIgnored private var activationObserver: AnyCancellable?
    @ObservationIgnored private let defaults = UserDefaults.standard
    @ObservationIgnored private var dayKey = UsageMonitor.key(for: .now)

    init() {
        loadToday()
        activationObserver = NSWorkspace.shared.notificationCenter
            .publisher(for: NSWorkspace.didActivateApplicationNotification)
            .compactMap { notification in
                (notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier
            }
            .receive(on: RunLoop.main)
            .sink { [weak self] bundleIdentifier in
                Task { @MainActor in self?.switchTo(bundleIdentifier) }
            }
        if let frontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier {
            switchTo(frontmost)
        }
    }

    func seconds(for bundleIdentifier: String) -> TimeInterval {
        refreshDayIfNeeded()
        let current = activeBundleIdentifier == bundleIdentifier
            ? max(0, Date.now.timeIntervalSince(activeSince ?? .now)) : 0
        return (secondsByAppToday[bundleIdentifier] ?? 0) + current
    }

    func formattedTime(for bundleIdentifier: String) -> String {
        let seconds = Int(seconds(for: bundleIdentifier))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }

    func flush() {
        accountCurrentApplication()
        defaults.set(secondsByAppToday, forKey: "usage.seconds.\(dayKey)")
    }

    private func switchTo(_ bundleIdentifier: String) {
        refreshDayIfNeeded()
        accountCurrentApplication()
        activeBundleIdentifier = bundleIdentifier
        activeSince = .now
    }

    private func accountCurrentApplication() {
        guard let bundleIdentifier = activeBundleIdentifier, let activeSince else { return }
        let elapsed = max(0, Date.now.timeIntervalSince(activeSince))
        secondsByAppToday[bundleIdentifier, default: 0] += elapsed
        self.activeSince = .now
        defaults.set(secondsByAppToday, forKey: "usage.seconds.\(dayKey)")
    }

    private func refreshDayIfNeeded() {
        let today = Self.key(for: .now)
        guard today != dayKey else { return }
        flush()
        dayKey = today
        secondsByAppToday = [:]
        activeSince = .now
    }

    private func loadToday() {
        if let saved = defaults.dictionary(forKey: "usage.seconds.\(dayKey)") as? [String: TimeInterval] {
            secondsByAppToday = saved
        }
    }

    private static func key(for date: Date) -> String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}
