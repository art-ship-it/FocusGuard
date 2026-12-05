import AppKit
import SwiftUI

@MainActor
@Observable
final class FocusGuardStore {
    var applications: [DiscoveredApplication] = []
    var selectedSection: NavigationSection = .dashboard
    var searchText = ""
    let enforcement = EnforcementCoordinator()
    private let discovery = ApplicationDiscovery()

    init() {
        refreshApplications()
        enforcement.refreshCapabilityStatus()
    }

    var filteredApplications: [DiscoveredApplication] {
        guard !searchText.isEmpty else { return applications }
        return applications.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || ($0.bundleIdentifier?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    func refreshApplications() {
        applications = discovery.discoverApplications()
    }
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
        case .statistics: "chart.bar"
        case .security: "lock.shield"
        case .settings: "gearshape"
        }
    }
}
