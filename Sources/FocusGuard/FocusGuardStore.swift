import AppKit
import SwiftUI

@MainActor
@Observable
final class FocusGuardStore {
    var applications: [DiscoveredApplication] = []
    var selectedSection: NavigationSection = .dashboard
    var searchText = ""
    var selectedAppIDs: Set<String> = []
    var dailyLimits: [String: Int] = [:]
    var schedules: [FocusSchedule] = []
    var sessionName = "Deep work"
    var sessionDuration = 25
    var sessionRemainingSeconds = 0
    var isSessionRunning = false
    var completedSessions = 0
    var focusMinutesToday = 0
    var enforcement = EnforcementCoordinator()
    var usageMonitor = UsageMonitor()

    @ObservationIgnored private let discovery = ApplicationDiscovery()
    @ObservationIgnored private let defaults = UserDefaults.standard
    @ObservationIgnored private var sessionTask: Task<Void, Never>?

    init() {
        load()
        refreshApplications()
        enforcement.refreshCapabilityStatus()
    }

    var filteredApplications: [DiscoveredApplication] {
        let source = applications
        guard !searchText.isEmpty else { return source }
        return source.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || ($0.bundleIdentifier?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    func usageText(for app: DiscoveredApplication) -> String {
        usageMonitor.formattedTime(for: app.id)
    }

    func usageSeconds(for app: DiscoveredApplication) -> TimeInterval {
        usageMonitor.seconds(for: app.id)
    }

    var selectedApplications: [DiscoveredApplication] {
        applications.filter { selectedAppIDs.contains($0.id) }
    }

    var formattedRemaining: String {
        let minutes = max(0, sessionRemainingSeconds) / 60
        let seconds = max(0, sessionRemainingSeconds) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func refreshApplications() {
        applications = discovery.discoverApplications()
    }

    func toggleApp(_ app: DiscoveredApplication) {
        if selectedAppIDs.contains(app.id) {
            selectedAppIDs.remove(app.id)
        } else {
            selectedAppIDs.insert(app.id)
        }
        save()
    }

    func setLimit(_ minutes: Int, for app: DiscoveredApplication) {
        dailyLimits[app.id] = max(5, minutes)
        save()
    }

    func removeLimit(for app: DiscoveredApplication) {
        dailyLimits.removeValue(forKey: app.id)
        save()
    }

    func addSchedule(name: String, start: Date, end: Date, weekdays: Set<Int>) {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        schedules.append(FocusSchedule(name: name, startTime: start, endTime: end, weekdays: weekdays, isEnabled: true))
        save()
    }

    func toggleSchedule(_ schedule: FocusSchedule) {
        guard let index = schedules.firstIndex(where: { $0.id == schedule.id }) else { return }
        schedules[index].isEnabled.toggle()
        save()
    }

    func deleteSchedule(_ schedule: FocusSchedule) {
        schedules.removeAll { $0.id == schedule.id }
        save()
    }

    func startSession() {
        guard !isSessionRunning else { return }
        if sessionRemainingSeconds <= 0 {
            sessionRemainingSeconds = max(1, sessionDuration) * 60
        }
        isSessionRunning = true
        sessionTask?.cancel()
        sessionTask = Task { @MainActor [weak self] in
            while let self, self.isSessionRunning, self.sessionRemainingSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                self.sessionRemainingSeconds -= 1
            }
            guard let self, self.isSessionRunning else { return }
            self.isSessionRunning = false
            self.completedSessions += 1
            self.focusMinutesToday += max(1, self.sessionDuration)
            self.sessionRemainingSeconds = 0
            self.save()
        }
    }

    func pauseSession() {
        isSessionRunning = false
        sessionTask?.cancel()
        sessionTask = nil
    }

    func resetSession() {
        pauseSession()
        sessionRemainingSeconds = max(1, sessionDuration) * 60
    }

    private func load() {
        selectedAppIDs = Set(defaults.stringArray(forKey: "selectedAppIDs") ?? [])
        dailyLimits = defaults.dictionary(forKey: "dailyLimits") as? [String: Int] ?? [:]
        completedSessions = defaults.integer(forKey: "completedSessions")
        focusMinutesToday = defaults.integer(forKey: "focusMinutesToday")
        if let data = defaults.data(forKey: "focusSchedules"),
           let decoded = try? JSONDecoder().decode([FocusSchedule].self, from: data) {
            schedules = decoded
        }
    }

    private func save() {
        usageMonitor.flush()
        defaults.set(Array(selectedAppIDs), forKey: "selectedAppIDs")
        defaults.set(dailyLimits, forKey: "dailyLimits")
        defaults.set(completedSessions, forKey: "completedSessions")
        defaults.set(focusMinutesToday, forKey: "focusMinutesToday")
        if let data = try? JSONEncoder().encode(schedules) {
            defaults.set(data, forKey: "focusSchedules")
        }
    }
}

struct FocusSchedule: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var startTime: Date
    var endTime: Date
    var weekdays: Set<Int>
    var isEnabled: Bool
}

enum NavigationSection: String, CaseIterable, Identifiable {
    case dashboard = "Overview"
    case applications = "App blocking"
    case limits = "Time limits"
    case schedules = "Schedules"
    case statistics = "Statistics"
    case security = "Security"
    case settings = "Settings"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .dashboard: "square.grid.2x2"
        case .applications: "app.badge"
        case .limits: "timer"
        case .schedules: "calendar"
        case .statistics: "chart.bar.xaxis"
        case .security: "lock.shield"
        case .settings: "slider.horizontal.3"
        }
    }

    var subtitle: String {
        switch self {
        case .dashboard: "A calmer way to spend your time."
        case .applications: "Choose the apps you want FocusGuard to protect you from."
        case .limits: "Set personal daily budgets for distracting apps."
        case .schedules: "Build a routine that protects your attention."
        case .statistics: "Understand your focus habits over time."
        case .security: "Keep your focus settings protected."
        case .settings: "Make FocusGuard work the way you do."
        }
    }
}
