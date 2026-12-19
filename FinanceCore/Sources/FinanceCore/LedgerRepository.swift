import Foundation

/// Persistence port; the domain package depends on Foundation only.
@MainActor public protocol LedgerRepository {
    func load() throws -> LedgerSnapshot
    func save(_ snapshot: LedgerSnapshot) throws
}

public enum LedgerUseCases {
    public static func upsert(_ entry: Entry, in snapshot: LedgerSnapshot) throws -> LedgerSnapshot {
        var next = snapshot
        next.entries.removeAll { $0.id == entry.id }
        next.entries.append(entry)
        next.entries.sort { $0.date > $1.date }
        try LedgerRules.validate(next)
        return next
    }
    public static func upsert(_ budget: Budget, in snapshot: LedgerSnapshot) throws -> LedgerSnapshot {
        var next = snapshot
        next.budgets.removeAll { $0.id == budget.id }
        next.budgets.append(budget)
        try LedgerRules.validate(next)
        return next
    }
}
