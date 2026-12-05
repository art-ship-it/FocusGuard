# FocusGuard

**Take control of your attention.**

FocusGuard is a native macOS application for managing app restrictions, screen-time budgets and scheduled focus sessions.

> Early development: this repository contains the application foundation. It does not yet block applications or provide tamper-proof restrictions.

## Goals
- Discover installed Mac applications.
- Configure app restrictions, daily budgets and scheduled focus sessions.
- Protect sensitive changes with Keychain-backed authentication.
- Keep policy evaluation separate from the interface.
- Show the difference between configured and actually enforced restrictions.

## Security and enforcement
A UI toggle is not proof of enforcement. Process monitoring or repeatedly terminating an app is not equivalent to a system restriction. FocusGuard will only label a restriction as enforced when a supported macOS API confirms that state.

The first enforcement investigation will verify Apple's FamilyControls, ManagedSettings and DeviceActivity frameworks for the exact macOS target, including API availability, entitlements, authorisation, extension support and distribution requirements. Apple's managed-device configuration mechanisms are a separate MDM deployment path and require appropriate enrolment.

FocusGuard will not silently install privileged components, bypass macOS security, store passcodes in plaintext or claim that a normal app can prevent every possible launch path.

## Technology
- Swift 6 and SwiftUI
- AppKit / NSWorkspace for application discovery
- Security framework / Keychain for secrets
- SwiftData planned for local policy and usage history
- Screen Time frameworks subject to macOS availability and entitlements

## Build
Open Package.swift in Xcode on macOS, or run swift build.

## Status
The current app is a visual and application-discovery foundation. Enforcement, usage measurement, passcode hardening and signed distribution are not implemented yet.

No licence has been selected. All rights are reserved by default until a licence is added.
