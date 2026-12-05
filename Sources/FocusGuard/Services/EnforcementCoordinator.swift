import Foundation
import Combine

@MainActor
final class EnforcementCoordinator: ObservableObject {
    @Published private(set) var state: RestrictionState = .unavailable
    @Published private(set) var explanation = "Native macOS app blocking is unavailable until a supported provider is verified. Preferences do not block applications."

    func refreshCapabilityStatus() {
        state = .unavailable
        explanation = "FocusGuard does not currently block macOS applications. Apple documents the Family Controls capability for iOS and visionOS rather than native macOS, so the iOS Screen Time APIs cannot be assumed to provide native Mac app blocking. A supported macOS mechanism must be identified and tested before restrictions can be enabled."
    }
}
