# Enforcement spike: macOS capability verification

**Status: not yet verified. No app blocking is implemented.**

This spike must be completed before a production restriction toggle is exposed.

## Questions to answer on a real Mac

- Is FamilyControls available to a macOS application for the selected deployment target?
- Are ManagedSettings and DeviceActivity APIs available and supported on macOS, including required extensions?
- Which capabilities and entitlements are required, and which require Apple's approval?
- Can a standard user authorise the intended restrictions on a personally owned Mac?
- What is the exact behaviour after reboot, logout, app termination and user account switching?
- Which distribution routes are supported: Mac App Store, Developer ID notarised distribution, or both?

## Acceptance criteria

1. Build a minimal signed test app with only the required capability.
2. Request authorisation using the documented user consent flow.
3. Apply one reversible restriction to a test app selected by the user.
4. Verify the target app cannot be opened through normal launch paths while the restriction is active.
5. Verify the restriction survives closing and relaunching the FocusGuard UI.
6. Verify the user can recover by the documented, intentional route.
7. Record OS version, hardware, entitlement status and test results.

## Separate MDM path

Investigate Apple's managed-device configuration route separately. Record enrolment prerequisites, supervision or management requirements, supported macOS versions, payload schema and removal/recovery behaviour. Do not represent MDM configuration as a capability available to an ordinary, unenrolled app.

## Release gate

Do not ship a control labelled **Block** until the acceptance criteria pass. Until then, use **Planned restriction** or **Not available on this Mac**.
