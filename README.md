# Finora — Personal Finance iOS App

![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)
![iOS](https://img.shields.io/badge/iOS-16%2B-black?logo=apple)
![Architecture](https://img.shields.io/badge/Architecture-MVVM%20%2B%20Clean-green)
![CoreData](https://img.shields.io/badge/Database-Core%20Data-purple)
![Testing](https://img.shields.io/badge/Testing-XCTest-red)

## Overview

Finora is a native iOS personal finance application designed
to help users manage income, track expenses, create monthly
budgets, and visualize financial activity.

Built with Swift and SwiftUI, the application focuses on
modular architecture, maintainability, privacy, testability,
and a modern native iOS experience.

## Screenshots

<p align="center">
  <img src="screenshots/onboarding.png" width="190" alt="Onboarding"/>
  <img src="screenshots/dashboard.png" width="190" alt="Dashboard"/>
  <img src="screenshots/activity.png" width="190" alt="Activity"/>
</p>

<p align="center">
  <img src="screenshots/budgets.png" width="190" alt="Budgets"/>
  <img src="screenshots/insights.png" width="190" alt="Insights"/>
  <img src="screenshots/settings.png" width="190" alt="Settings"/>
</p>

## Features

- Onboarding and local user profile
- Financial dashboard
- Income and expense management
- Transaction creation, editing and deletion
- Transaction search and filtering
- Monthly budget management
- Category-based spending tracking
- Financial insights and charts
- Currency converter using REST API
- PDF and CSV report export
- Local backup and restore
- Biometric authentication
- Keychain integration
- Local notifications and reminders
- Light and dark mode
- English and Arabic localization with RTL support
- Offline local data persistence
- Demo data for exploring the application

## Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Programming language |
| SwiftUI | Declarative user interface |
| Combine | Reactive state management |
| Swift Concurrency | Async/await operations |
| Core Data | Local data persistence |
| URLSession | REST API integration |
| Codable | JSON serialization |
| Swift Charts | Financial visualization |
| Swift Package Manager | Modularization |
| Keychain | Secure local storage |
| LocalAuthentication | Biometric authentication |
| UserNotifications | Local reminders |
| XCTest | Unit and integration testing |
| XCUITest | UI testing |
| GitHub Actions | Continuous integration |

## Architecture

The application follows MVVM and Clean Architecture principles,
with separation of presentation, domain, data and service
responsibilities.

```text
Presentation Layer
    SwiftUI Views
    ViewModels
         |
         v
Domain Layer
    FinanceCore
    Business Logic
    Domain Models
         |
         v
Data Layer
    Repositories
    Core Data
         |
         v
Services
    Networking
    Authentication
    Notifications
    Reports
```

### Architecture Highlights

- Separation of concerns
- Dependency injection
- Repository pattern
- Protocol-oriented programming
- Reactive state management
- Modular domain layer
- Independent feature screens
- Testable business logic
- SOLID principles

## Project Structure

```text
Finora/
├── Finora/
│   ├── App/
│   ├── Data/
│   ├── Design/
│   ├── Features/
│   └── Services/
├── FinanceCore/
├── FinoraTests/
├── FinoraUITests/
├── Finora.xcodeproj
├── docs/
├── screenshots/
└── .github/workflows/
```

## Testing

The project includes:

- Unit tests
- Business logic tests
- Repository and persistence tests
- UI tests
- GitHub Actions workflow

Run the test suite in Xcode using:

```text
Command + U
```

## Getting Started

### Requirements

- Xcode 15.2 or compatible newer version
- iOS 16.0 or later
- Swift 5.9

### Installation

```bash
git clone https://github.com/EngDevHossam/Finora.git
cd Finora
open Finora.xcodeproj
```

1. Select the Finora scheme.
2. Select an iPhone simulator.
3. Build and run using Command + R.

## Privacy

Financial records are stored locally on the device.
The application does not connect to real bank accounts
or require server-side authentication.

## Project Status

The application has been built and launched successfully
on an iPhone 15 simulator running iOS 17.2.

Automated test results and CI status should be verified
before production deployment.
