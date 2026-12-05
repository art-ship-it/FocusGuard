import Foundation
import Combine

@MainActor
final class EnforcementCoordinator: ObservableObject {
    @Published private(set) var state: RestrictionState = .unavailable
    @Published private(set) var explanation = "No enforcement provider is configured. Restrictions are not active."

    func refreshCapabilityStatus() {
        state = .unavailable
        explanation = "Enforcement is not configured. Verify macOS API availability, entitlements and authorisation before claiming that applications are blocked."
    }
}
