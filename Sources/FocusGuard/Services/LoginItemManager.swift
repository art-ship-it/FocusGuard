import Foundation
import Observation
import ServiceManagement

/// Controls whether the packaged FocusGuard app launches at user login.
/// This uses the current user's login item and never installs a privileged daemon.
@MainActor
@Observable
final class LoginItemManager {
    private(set) var message = ""
    private(set) var isEnabled = false
    private(set) var requiresApproval = false
    private(set) var statusDescription = "Checking macOS login item status…"

    private var service: SMAppService { .agent(plistName: "com.arthurandco.focusguard.monitor.plist") }

    init() {
        refreshStatus()
    }

    func refreshStatus() {
        switch service.status {
        case .enabled:
            isEnabled = true
            requiresApproval = false
            statusDescription = "Background monitoring is enabled and starts at sign-in."
        case .requiresApproval:
            isEnabled = false
            requiresApproval = true
            statusDescription = "macOS is waiting for your approval in System Settings."
        case .notRegistered:
            isEnabled = false
            requiresApproval = false
            statusDescription = "Background monitoring is disabled."
        case .notFound:
            isEnabled = false
            requiresApproval = false
            statusDescription = "Background monitoring is available after FocusGuard is installed as a Mac app."
        @unknown default:
            isEnabled = false
            requiresApproval = false
            statusDescription = "macOS has not confirmed the login item status."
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
        refreshStatus()
        if requiresApproval {
            message = "Allow FocusGuard Monitor in System Settings → General → Login Items, then refresh the status here."
        }
    }

    func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
