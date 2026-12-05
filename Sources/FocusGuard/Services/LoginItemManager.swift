import Foundation
import Observation
import ServiceManagement

/// Controls whether the packaged FocusGuard app launches at user login.
/// This uses the current user's login item and never installs a privileged daemon.
@MainActor
@Observable
final class LoginItemManager {
    private(set) var message = ""

    private var service: SMAppService { .mainApp }

    var isEnabled: Bool {
        service.status == .enabled
    }

    var requiresApproval: Bool {
        service.status == .requiresApproval
    }

    var statusDescription: String {
        switch service.status {
        case .enabled:
            "FocusGuard is set to open when you sign in."
        case .requiresApproval:
            "macOS is waiting for your approval in System Settings."
        case .notRegistered:
            "FocusGuard will not open automatically at sign-in."
        case .notFound:
            "Launch at login is available after FocusGuard is installed as a Mac app."
        @unknown default:
            "macOS has not confirmed the login item status."
        }
    }

    func setEnabled(_ enabled: Bool) {
        message = ""
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            message = error.localizedDescription
        }

        if service.status == .requiresApproval {
            message = "Allow FocusGuard in System Settings → General → Login Items."
        }
    }

    func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
