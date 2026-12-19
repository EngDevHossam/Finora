import Foundation
import Combine
import FinanceCore

@MainActor final class FinanceViewModel: ObservableObject {
    @Published private(set) var snapshot = LedgerSnapshot()
    @Published private(set) var isReady = false
    @Published var error: String?
    private let repository: LedgerRepository
    init(repository: LedgerRepository) { self.repository = repository; reload() }
    func reload() {
        do { snapshot = try repository.load(); isReady = true; error = nil }
        catch { isReady = false; self.error = error.localizedDescription }
    }
    @discardableResult func replace(_ next: LedgerSnapshot) -> Bool {
        guard isReady else { return false }
        do {
            try repository.save(next)
            snapshot = next; error = nil
            return true
        } catch { self.error = error.localizedDescription; return false }
    }
    @discardableResult func save(_ entry: Entry) -> Bool {
        do { return replace(try LedgerUseCases.upsert(entry, in: snapshot)) }
        catch { self.error = error.localizedDescription; return false }
    }
    func remove(_ entry: Entry) { var next = snapshot; next.entries.removeAll { $0.id == entry.id }; replace(next) }
    @discardableResult func save(_ budget: Budget) -> Bool {
        do { return replace(try LedgerUseCases.upsert(budget, in: snapshot)) }
        catch { self.error = error.localizedDescription; return false }
    }
    func remove(_ budget: Budget) { var next = snapshot; next.budgets.removeAll { $0.id == budget.id }; replace(next) }
    func chooseCurrency(_ currency: LedgerCurrency) {
        guard snapshot.entries.isEmpty, snapshot.budgets.isEmpty else { return }
        var next = snapshot; next.currency = currency; replace(next)
    }
    func loadSample() { guard snapshot.entries.isEmpty, snapshot.budgets.isEmpty else { return }; replace(SampleData.make(currency: snapshot.currency)) }
    func clear() { replace(LedgerSnapshot(currency: snapshot.currency)) }
}
