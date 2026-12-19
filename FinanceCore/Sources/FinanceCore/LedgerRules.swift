import Foundation

public enum LedgerRules {
    public static let maxCents: Int64 = 100_000_000_000
    public static func parseCents(_ input: String, locale: Locale = .current) throws -> Int64 {
        let normalized = input.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "٫", with: ".")
        let separator = locale.decimalSeparator ?? "."
        let ascii = normalized.map { c in c.wholeNumberValue.map { String($0) } ?? String(c) }.joined()
        let number = ascii.replacingOccurrences(of: separator, with: ".")
        let pieces = number.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...2).contains(pieces.count), !pieces[0].isEmpty,
              pieces.allSatisfy({ $0.allSatisfy { $0.isASCII && $0.isNumber } }),
              pieces.count == 1 || (1...2).contains(pieces[1].count),
              let decimal = Decimal(string: number, locale: Locale(identifier: "en_US_POSIX")),
              decimal > 0, decimal <= Decimal(maxCents) / 100 else { throw LedgerError.invalidAmount }
        return NSDecimalNumber(decimal: decimal * 100).int64Value
    }
    public static func validate(_ entry: Entry) throws {
        guard (1...80).contains(entry.title.trimmingCharacters(in: .whitespacesAndNewlines).count),
              entry.note.count <= 500 else { throw LedgerError.invalidTitle }
        guard (1...maxCents).contains(entry.cents) else { throw LedgerError.invalidAmount }
        guard (-2_208_988_800.0...4_134_000_000.0).contains(entry.date.timeIntervalSince1970) else { throw LedgerError.invalidDate }
    }
    public static func validate(_ snapshot: LedgerSnapshot, calendar: Calendar = .current) throws {
        guard snapshot.entries.count <= 10_000, snapshot.budgets.count <= 1_000 else { throw LedgerError.tooManyRecords }
        guard Set(snapshot.entries.map(\.id)).count == snapshot.entries.count,
              Set(snapshot.budgets.map(\.id)).count == snapshot.budgets.count else { throw LedgerError.duplicateID }
        for item in snapshot.entries { try validate(item) }
        var seen = Set<String>()
        for budget in snapshot.budgets {
            guard budget.category.direction == .expense, (1...maxCents).contains(budget.limitCents),
                  (-2_208_988_800.0...4_134_000_000.0).contains(budget.month.timeIntervalSince1970),
                  let month = calendar.dateInterval(of: .month, for: budget.month)?.start else { throw LedgerError.invalidBudget }
            guard seen.insert("\(budget.category.rawValue):\(month.timeIntervalSince1970)").inserted else { throw LedgerError.duplicateBudget }
        }
    }
    public static func entries(_ entries: [Entry], in month: Date, calendar: Calendar = .current) -> [Entry] {
        entries.filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
    }
    public static func summary(_ entries: [Entry]) -> Summary {
        Summary(income: entries.filter { $0.direction == .income }.reduce(0) { $0 + $1.cents },
                expense: entries.filter { $0.direction == .expense }.reduce(0) { $0 + $1.cents })
    }
    public static func used(_ budget: Budget, entries: [Entry], calendar: Calendar = .current) -> Int64 {
        self.entries(entries, in: budget.month, calendar: calendar).filter { $0.category == budget.category }.reduce(0) { $0 + $1.cents }
    }
    public static func filtered(_ entries: [Entry], query: String, direction: Direction? = nil, category: LedgerCategory? = nil) -> [Entry] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return entries.filter { item in
            (direction == nil || item.direction == direction) && (category == nil || item.category == category) &&
            (q.isEmpty || item.title.localizedCaseInsensitiveContains(q) || item.note.localizedCaseInsensitiveContains(q) || item.category.rawValue.localizedCaseInsensitiveContains(q))
        }.sorted { $0.date > $1.date }
    }
}
