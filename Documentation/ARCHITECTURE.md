# FocusGuard architecture

## Product principles

- Native macOS application. No browser shell and no cloud account requirement.
- Standard-user installation and operation. No sudo, privileged helper or administrator-only installer.
- Local-first preferences. Secrets belong in Keychain, never UserDefaults or source control.
- Honest enforcement states. A selected app or saved schedule is not proof of a restriction.

## Current implementation

- SwiftUI presentation and navigation.
- Application discovery from /Applications and the current user's ~/Applications.
- Local persistence for app selections, daily budget values and schedules.
- Local focus timer and session counters.
- Explicit unavailable enforcement state.

## Planned layers

1. Presentation: dashboard, app policies, schedules, statistics, security and settings.
2. Domain: app policies, budgets, sessions and schedule evaluation.
3. Observation: supported macOS usage monitoring, only after capability verification.
4. Enforcement: a separately tested macOS adapter using supported APIs.
5. Persistence: local policy store; secrets in Keychain.

## No-admin requirement

The app must not call sudo, install privileged launch daemons, modify protected system locations or require an administrator account for normal use. User-consented macOS capabilities are acceptable when supported by Apple's documented APIs.

## Enforcement investigation

Before implementing a restriction adapter, verify:

- API availability on the minimum macOS version.
- Required entitlements and Apple's approval process.
- Whether APIs support macOS or only iOS and iPadOS.
- Extension and distribution requirements.
- Behaviour for standard accounts and personally owned Macs.
- Behaviour after reboot, logout, app termination and account switching.
- A reproducible test showing a restriction survives UI relaunch.

FamilyControls, ManagedSettings and DeviceActivity must be tested as a Screen Time route. Apple's device-management route is separate and must not be represented as a capability available to an ordinary unenrolled app.

## Release gates

1. Compile and run on the target Mac.
2. Add unit tests for policy and schedule evaluation.
3. Verify the supported macOS usage observation route.
4. Prototype one reversible, user-authorised restriction.
5. Test budgets and schedules against measured usage.
6. Implement Keychain-backed passcode protection and recovery.
7. Verify no-admin installation and operation on a standard account.
8. Sign, notarise and test release packaging.
