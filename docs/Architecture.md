# Architecture decisions

- **FinanceCore** is an actual Swift package with no dependency on UIKit, Core Data, SwiftUI or networking. It owns models, validation, price arithmetic, month filtering, budget usage, one repository port and upsert use cases.
- **Data** implements the repository port using a programmatically defined Core Data model. Transactions, category budgets, and ledger settings use separate typed attributes. Each mutation validates the whole snapshot before a single Core Data save; rollback restores the context if persistence fails.
- **Presentation** uses MVVM. Shared ledger and session state are ObservableObjects. Views observe state with EnvironmentObject, and the currency view owns a dedicated injected ConverterViewModel. Form fields and navigation transient state stay local to the views.
- **Concurrency:** the local repository and ViewModels are main-actor isolated. Core Data saves are synchronous on the main context: appropriate for this bounded demonstration, but a large production ledger should use background contexts, incremental updates, paging and profiling.
- **Networking:** URLSession fetches only public reference exchange-rate data. No transaction, name or other ledger data is sent. The ViewModel caches the most recent successful response and uses it on failure.
- **Money:** integers represent minor units, bounded to avoid overflow. Display formatting uses NumberFormatter. The selected ledger currency cannot reinterpret stored amounts.
- **Security:** Keychain stores the lock preference, LocalAuthentication verifies device credentials. Core Data uses iOS file protection, not an application-managed encrypted database. Device-level security and backup policy still matter.
- **Testability:** repository and FX service protocols are injectable; unit tests use in-memory Core Data or a fake FX service. UI tests launch with a fresh in-memory ledger.
- **Offline:** all core ledger features work without network. Conversion requires the first successful rate fetch, and cached rates can become stale. Manual import/export is distinct from server synchronization.

## Future work
Account/bank integration only with an authorized backend, real encrypted cross-device sync, richer localization, incremental persistent updates, pagination of large ledgers, migration tests for future schema versions, accessibility audits, UI snapshot tests, performance profiling, and production release signing.
