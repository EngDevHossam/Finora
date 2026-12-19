import XCTest
@testable import FinanceCore

final class LedgerTests: XCTestCase {
    let us = Locale(identifier: "en_US")
    func testExactMinorUnits() throws {
        XCTAssertEqual(try LedgerRules.parseCents("12.34", locale: us), 1234)
        XCTAssertEqual(try LedgerRules.parseCents("١٢٫٣٤", locale: us), 1234)
        XCTAssertThrowsError(try LedgerRules.parseCents("0", locale: us))
        XCTAssertThrowsError(try LedgerRules.parseCents("1.234", locale: us))
        XCTAssertThrowsError(try LedgerRules.parseCents("-2", locale: us))
    }
    func testBalanceAndCategory() {
        let entries = [Entry(title: "Pay", cents: 10000, category: .salary), Entry(title: "Lunch", cents: 1250, category: .dining)]
        XCTAssertEqual(LedgerRules.summary(entries).balance, 8750)
        XCTAssertEqual(LedgerRules.filtered(entries, query: "lunch", direction: .expense).count, 1)
        XCTAssertEqual(LedgerRules.filtered(entries, query: "lunch", direction: .income).count, 0)
    }
    func testDuplicateBudgetRejected() throws {
        let a = Budget(category: .dining, limitCents: 1000, month: .now)
        let b = Budget(category: .dining, limitCents: 2000, month: .now)
        XCTAssertThrowsError(try LedgerRules.validate(LedgerSnapshot(budgets: [a,b])))
    }
    func testBudgetMonthIsolation() {
        let now = Date()
        let last = Calendar.current.date(byAdding: .month, value: -1, to: now)!
        let budget = Budget(category: .groceries, limitCents: 10000, month: now)
        let items = [Entry(title: "Food", cents: 3400, category: .groceries, date: now), Entry(title: "Food", cents: 5000, category: .groceries, date: last)]
        XCTAssertEqual(LedgerRules.used(budget, entries: items), 3400)
    }
    func testUpsertEditsRatherThanDuplicates() throws {
        let original = Entry(title: "Lunch", cents: 500, category: .dining)
        let before = LedgerSnapshot(entries: [original])
        var edited = original; edited.cents = 725
        let after = try LedgerUseCases.upsert(edited, in: before)
        XCTAssertEqual(after.entries, [edited])
        XCTAssertEqual(before.entries, [original])
    }
    func testBackupRoundTrip() throws {
        let snapshot = SampleData.make()
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(LedgerSnapshot.self, from: data)
        try LedgerRules.validate(decoded)
        XCTAssertEqual(snapshot, decoded)
    }
}
