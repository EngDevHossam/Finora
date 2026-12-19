import Foundation
public enum SampleData {
    public static func make(now: Date = .now, currency: LedgerCurrency = .USD, calendar: Calendar = .current) -> LedgerSnapshot {
        let start = calendar.dateInterval(of: .month, for: now)?.start ?? now
        func day(_ n: Int) -> Date { min(now, calendar.date(byAdding: .day, value: n, to: start) ?? now) }
        let entries: [Entry] = [
            Entry(title: "Monthly salary", cents: 480_000, category: .salary, date: day(0)),
            Entry(title: "Design project", cents: 68_000, category: .freelance, date: day(4)),
            Entry(title: "Apartment rent", cents: 115_000, category: .housing, date: day(1)),
            Entry(title: "Weekly groceries", cents: 8_650, category: .groceries, date: day(2)),
            Entry(title: "Coffee & lunch", cents: 2_850, category: .dining, date: day(3)),
            Entry(title: "Metro pass", cents: 6_000, category: .transport, date: day(5)),
            Entry(title: "Internet", cents: 4_500, category: .utilities, date: day(6)),
            Entry(title: "New sneakers", cents: 12_900, category: .shopping, date: day(8)),
            Entry(title: "Grocery market", cents: 11_200, category: .groceries, date: day(10)),
            Entry(title: "Dinner", cents: 5_400, category: .dining, date: day(11))
        ]
        let previous = calendar.date(byAdding: .month, value: -1, to: start) ?? start
        let historical = [
            Entry(title: "Monthly salary", cents: 480_000, category: .salary, date: previous),
            Entry(title: "Rent", cents: 115_000, category: .housing, date: previous),
            Entry(title: "Groceries", cents: 32_400, category: .groceries, date: previous)
        ]
        return LedgerSnapshot(entries: entries + historical, budgets: [
            Budget(category: .groceries, limitCents: 40_000, month: start),
            Budget(category: .dining, limitCents: 20_000, month: start),
            Budget(category: .shopping, limitCents: 25_000, month: start),
            Budget(category: .transport, limitCents: 15_000, month: start)
        ], currency: currency)
    }
}
