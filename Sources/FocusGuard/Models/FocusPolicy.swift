import Foundation

enum RestrictionState: String, Codable {
    case inactive
    case pendingAuthorisation
    case configured
    case enforcing
    case unavailable
    case failed
}

struct AppPolicy: Identifiable, Codable, Hashable {
    var id: String
    var displayName: String
    var bundleIdentifier: String?
    var bundleURL: URL
    var isSelected: Bool
    var dailyLimitMinutes: Int?
    var restrictionState: RestrictionState
}

struct FocusSession: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var durationMinutes: Int
    var selectedBundleIdentifiers: Set<String>
    var requiresPasscodeToEnd: Bool
}
