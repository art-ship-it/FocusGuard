import AppKit
import Combine
import Foundation
import Observation
import ServiceManagement

/// Measures foreground application time while FocusGuard is running.
/// This is local measurement only; it does not block or terminate applications.
@MainActor
@Observable
final class UsageMonitor {
    private(set) var secondsByAppToday: [String: TimeInterval] = [:]
    private(set) var activeBundleIdentifier: String?
    private(set) var lastUpdated = Date.now

    @ObservationIgnored private var activeSince: Date?
    @ObservationIgnored private var activationObserver: AnyCancellable?
    @ObservationIgnored private let defaults = UserDefaults(suiteName: "com.arthurandco.focusguard") ?? .standard
    @ObservationIgnored private var dayKey = UsageMonitor.key(for: .now)
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var ticksSinceSave = 0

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
        ticker = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self else { return }
                self.recordOneSecond()
            }
        }
    }

    func seconds(for bundleIdentifier: String) -> TimeInterval {
        refreshDayIfNeeded()
        if SMAppService.agent(plistName: "com.arthurandco.focusguard.monitor.plist").status == .enabled {
            let backgroundValues = defaults.dictionary(forKey: "usage.agent.seconds.\\(dayKey)") as? [String: TimeInterval] ?? [:]
            return backgroundValues[bundleIdentifier] ?? 0
        }
        return secondsByAppToday[bundleIdentifier] ?? 0
    }

    func formattedTime(for bundleIdentifier: String) -> String {
        let totalSeconds = Int(seconds(for: bundleIdentifier))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }

    func flush() {
        accountCurrentApplication()
        persist()
    }

    private func switchTo(_ bundleIdentifier: String) {
        refreshDayIfNeeded()
        accountCurrentApplication()
        activeBundleIdentifier = bundleIdentifier
        activeSince = .now
        lastUpdated = .now
    }

    private func recordOneSecond() {
        refreshDayIfNeeded()
        guard let bundleIdentifier = activeBundleIdentifier, let activeSince else {
            lastUpdated = .now
            return
        }
        let elapsed = max(0, Date.now.timeIntervalSince(activeSince))
        guard elapsed >= 0.8 else { return }
        secondsByAppToday[bundleIdentifier, default: 0] += elapsed
        self.activeSince = .now
        lastUpdated = .now
        ticksSinceSave += 1
        if ticksSinceSave >= 15 {
            persist()
            ticksSinceSave = 0
        }
    }

    private func accountCurrentApplication() {
        guard let bundleIdentifier = activeBundleIdentifier, let activeSince else { return }
        let elapsed = max(0, Date.now.timeIntervalSince(activeSince))
        secondsByAppToday[bundleIdentifier, default: 0] += elapsed
        self.activeSince = .now
        lastUpdated = .now
        persist()
    }

    private func refreshDayIfNeeded() {
        let today = UsageMonitor.key(for: .now)
        guard today != dayKey else { return }
        persist()
        dayKey = today
        secondsByAppToday = [:]
        activeSince = activeBundleIdentifier == nil ? nil : .now
        ticksSinceSave = 0
    }

    private func persist() {
        defaults.set(secondsByAppToday, forKey: "usage.seconds.\(dayKey)")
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
