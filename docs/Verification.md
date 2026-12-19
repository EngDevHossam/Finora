# Verification status

This archive contains an Xcode 15-compatible project file, a shared scheme, an iOS app target, XCTest and XCUITest targets, and a local Swift package with its own XCTest suite.

The authoring environment is Linux and has neither Xcode, the iOS SDK, nor the Swift compiler. Therefore the app was not compiled, run in a simulator, code-signed, or tested with XCTest here. GitHub Actions was configured but not run. No real API requests or device authentication were exercised here. Static checks validate project graph references, package directory, source membership, resources, scheme XML, file inventory and ZIP integrity; they do not prove Swift compiler or simulator compatibility.

## Check on Xcode 15.2

1. Open Finora.xcodeproj, choose Finora and an available iPhone simulator.
2. Run the app with demo data; verify Dashboard, Activity, Budgets, Insights and Settings tabs.
3. Create an expense and income, edit the amount, delete an entry; check monthly totals.
4. Add a budget for the same category/month and confirm duplicate validation.
5. Test Arabic/RTL and dark mode. Switch months and filters.
6. Refresh exchange rates while connected; disconnect and retry to see the cache state.
7. Generate PDF/CSV, share, export/import JSON and verify replacement requires confirmation.
8. Test notification permission, app lock and Face ID/Touch ID/device passcode on a supported device or properly configured simulator.
9. Press Cmd+U to run app tests and UI flows. Run the domain suite with swift test --package-path FinanceCore.
10. Verify GitHub Actions once pushed; no green CI badges are claimed.

If the first Build fails, retain the first actual compiler message for troubleshooting rather than changing Xcode settings indiscriminately.
