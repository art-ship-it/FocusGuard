# FocusGuard

**A calmer way to take control of your attention.**

FocusGuard is a native macOS SwiftUI application designed around local-first focus planning, app selection, daily time budgets and scheduled focus routines.

> **Development status:** The app is an early working foundation, not a finished blocker. App selection, local preferences, schedule configuration and a focus timer are implemented. Foreground usage measurement while FocusGuard is running, optional daily limit notifications and an embedded user-approved background monitor are implemented in the current build. The background agent is still awaiting real-Mac validation. Application blocking, passcode protection and verified macOS enforcement are not yet implemented.

## Current functionality

- Native SwiftUI macOS interface with a dark forest visual system.
- Installed application discovery from the standard Applications folders.
- Search and selection of applications for a personal focus list.
- Local persistence of selected applications, daily budget preferences and schedules.
- Configurable per-app daily budget values.
- Local foreground usage measurement while FocusGuard is running.
- Optional macOS notifications when a measured daily budget is reached.
- User-approved background monitoring using an embedded macOS LaunchAgent and Apple's Service Management framework.
- Add, enable, disable and remove saved schedule entries.
- A local focus timer with start, pause and reset controls.
- Basic progress counters for completed focus timer sessions.
- Clear status messaging that distinguishes saved preferences from actual OS enforcement.

## Administrator password requirement

FocusGuard is designed to run as a standard macOS user. It does not use sudo, privileged launch daemons or an administrator-only installer. Supported macOS capabilities may still require explicit user consent. FocusGuard will not promise restrictions that macOS does not permit.

## Not implemented yet

- Real application blocking.
- Complete system-wide Screen Time measurement, including time while FocusGuard is not running.
- Automatic enforcement of daily app budgets and schedules.
- Secure passcode setup and recovery.
- Verified persistence of restrictions across app restart, logout and reboot.
- Signing, notarisation and a tested installer.

## Build

Requires macOS 14 or later and Swift 6.

```sh
swift build
swift run

# Build a packaged macOS app with its own icon
bash Scripts/package-app.sh
```

The GitHub Actions build packages `build/FocusGuard.app`, embeds its LaunchAgent and custom icon, ad-hoc signs the bundle, and publishes it as a workflow artifact. It is not Developer ID signed or notarised, so macOS may require the user to approve opening it.

## Engineering principle

A configured policy is not an enforced policy. The interface must never claim an app is blocked unless a supported macOS enforcement provider confirms it and the behaviour has passed reproducible tests.

See [Documentation/ARCHITECTURE.md](Documentation/ARCHITECTURE.md) and [Documentation/ENFORCEMENT_SPIKE.md](Documentation/ENFORCEMENT_SPIKE.md).
