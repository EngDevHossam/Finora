# Finora — Personal Finance for iOS

Finora brings income, expenses, budgets, category breakdowns and monthly reports together in a native SwiftUI application. It uses a local-first ledger, a separate Foundation-only Swift package for domain rules, dependency-injected repositories, and a reusable visual design system.

## Run in Xcode

- Xcode **15.2** / Swift **5.9** or a newer compatible version.
- Minimum deployment target: **iOS 16.0**. Use an iOS 16 or iOS 17 simulator installed in Xcode.
- Unzip the archive, open **Finora.xcodeproj** directly and choose the **Finora** shared scheme.
- Select an iPhone simulator and press **⌘R**. No CocoaPods, external package download, API secret or backend setup is needed.
- For a physical device, select your development team in Signing & Capabilities; change the bundle ID only if necessary.
- Choose **Start with demo data** on the first launch to explore the full dashboard, or start with an empty ledger.

The local Swift package is already referenced by the project. Do not create a new Xcode project or drag source files manually.

## Features

| Area | Implementation |
|---|---|
| Onboarding | Local profile, ledger currency, demo or empty ledger |
| Dashboard | All-time net balance, monthly income/expense totals, weekly cash flow, recent transactions |
| Activity | Add, edit, delete, search, type/category filters, month/all-time filter and amount sorting |
| Budgets | Monthly expense-category limits, spent/remaining/overage, duplicate prevention |
| Insights | Category donut, six-month income/expense charts, monthly selection |
| Currency conversion | Frankfurter reference rates, async URLSession and cached last successful response |
| Reports | Monthly PDF and CSV export, native ShareLink |
| Backup | JSON export and validated import with explicit replacement confirmation |
| Local security | Face ID / Touch ID / device passcode via LocalAuthentication, Keychain lock preference, background privacy cover |
| Settings | English and Arabic UI, RTL, light/dark/system, ledger currency when empty, local notification reminder |
| Storage | Offline Core Data, validated atomic ledger changes; no account backend |

All entries and budgets use integer minor units (two decimals) for exact totals. The main ledger has a single currency and cannot be changed while entries or budgets exist. The separate converter never modifies the ledger.

## Architecture

```mermaid
flowchart TD
    UI[SwiftUI Views] --> VM[ObservableObject ViewModels]
    VM --> UC[FinanceCore Use Cases]
    VM --> PORT[FinanceCore LedgerRepository]
    DATA[CoreDataLedger] -. implements .-> PORT
    DATA --> CD[(Core Data SQLite)]
    CONV[ConverterViewModel] --> NET[ExchangeRateService]
    NET --> API[Frankfurter API]
    SESSION[SessionViewModel] --> LA[LocalAuthentication and Keychain]
```

```text
Finora/
├── Finora.xcodeproj/        # App + shared test scheme
├── FinanceCore/            # Local Swift package
│   ├── Sources/
│   └── Tests/
├── Finora/
│   ├── App/                # Composition root, session, ledger ViewModels
│   ├── Data/               # Core Data repository implementation
│   ├── Design/             # Shared components, icons, colors, localization
│   ├── Features/           # Separate SwiftUI screen files
│   ├── Services/           # API, Keychain, notifications, reports
│   └── Resources/          # App icon
├── FinoraTests/            # XCTest integration and ViewModel tests
├── FinoraUITests/          # XCUITest flows
├── .github/workflows/
└── docs/
```

### Technical highlights

SwiftUI, MVVM, Clean Architecture, protocol-oriented design, Swift Package Manager, Core Data, Combine (ObservableObject / Published), async/await, URLSession, Swift Charts, LocalAuthentication, Keychain Services, UserNotifications, UIKit PDF renderer, XCTest and XCUITest.

## Testing

In Xcode, choose a simulator and press **⌘U** to execute the shared scheme (app integration and UI suites).

To test the independently runnable domain package:

```bash
swift test --package-path FinanceCore
```

Command-line iOS tests (replace device name with an available simulator):

```bash
xcodebuild -project Finora.xcodeproj -scheme Finora \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test
```

A GitHub Actions workflow defines domain and simulator test jobs. The supplied tests have not been executed in the authoring environment; see [Verification](docs/Verification.md).

## Privacy and scope

Finora is a personal ledger, not a banking application: it does not access bank accounts, process payments, offer investment advice, or create remote user accounts. Ledger and settings are stored on the device. Device authentication protects the UI, but is not separate database encryption. User-exported files may contain private data; share only with trusted recipients. Backup and restore is manual, not automatic cloud synchronization. Live rates require internet and can fail; a previously cached table clearly retains its observation date. Demo amounts are fictional.

Built-in Arabic translations cover the main interface; sample transaction titles, validation messages, system dialogs and generated reports may remain in English.

The project is intended for development and portfolio demonstration. App Store submission requires a currently accepted Xcode SDK, signing, privacy review, and additional end-to-end validation.
