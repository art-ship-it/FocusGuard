import Foundation
import Combine

@MainActor
final class EnforcementCoordinator: ObservableObject {
    @Published private(set) var state: RestrictionState = .unavailable
    @Published private(set) var explanation = "No supported enforcement provider has been verified. Preferences do not block applications."

    func refreshCapabilityStatus() {
        state = .unavailable
        explanation = "macOS enforcement is not configured. FocusGuard currently saves app selections and schedules only. Screen Time API availability, entitlements, user authorisation and real blocking behaviour must be verified before restrictions can be enabled."
    }
}
