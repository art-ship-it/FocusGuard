# FocusGuard architecture

## Core rule

FocusGuard distinguishes policy, observation and enforcement. A configured policy is not necessarily enforced. The UI must not claim an app is blocked unless an operating-system enforcement provider confirms it.

## Layers

- Presentation: SwiftUI views and navigation.
- Domain: app policies, budgets, sessions and state transitions.
- Services: discovery, authentication and usage aggregation.
- Enforcement adapters: supported macOS restriction APIs.
- Persistence: local policy and usage store. Secrets stay in Keychain.

## Restriction lifecycle

inactive -> pendingAuthorisation -> configured -> enforcing

Unavailable and failed are first-class states.

## Security requirements

- Never store secrets in source control, logs or UserDefaults.
- Harden passcode verification with a salted, deliberately expensive password derivation function before production.
- Add retry throttling and a recovery design.
- Audit security-relevant state changes without logging secrets.
- Define behaviour for sleep, reboot, logout, safe mode, app removal and policy expiry.
- Do not introduce hidden bypasses or undocumented system modifications.

## Enforcement investigation

Before implementing an adapter, verify:
1. API availability on the minimum macOS version.
2. Required entitlements and Apple's approval process.
3. Whether the API supports macOS or only iOS and iPadOS.
4. Extension requirements and deployment constraints.
5. Behaviour for standard accounts and personally owned Macs.
6. App Store and direct distribution implications.
7. A reproducible test showing a restriction survives app relaunch.

FamilyControls, ManagedSettings and DeviceActivity must be tested as a Screen Time route. Apple's device-management configuration path is a separate managed-device route. They must not be conflated.

## Milestones

1. Compile and run the SwiftUI shell.
2. Add tests for policy evaluation and state transitions.
3. Verify Screen Time API availability on the target Mac.
4. Prototype authorisation and one reversible restriction.
5. Add usage thresholds and scheduled policies.
6. Complete passcode hardening and recovery.
7. Add signing, notarisation and release automation.
