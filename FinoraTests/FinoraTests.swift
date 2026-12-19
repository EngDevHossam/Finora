import XCTest
import FinanceCore
@testable import Finora

@MainActor final class FinoraTests: XCTestCase {
    func testCoreDataRoundTripAndAtomicValidation() throws {
        let store = try CoreDataLedger(inMemory: true)
        let entry = Entry(title: "Coffee", cents: 425, category: .dining)
        let budget = Budget(category: .dining, limitCents: 2000, month: .now)
        let sample = LedgerSnapshot(entries: [entry], budgets: [budget], currency: .EGP)
        try store.save(sample)
        XCTAssertEqual(try store.load(), sample)
        var invalid = sample
        invalid.entries.append(entry)
        XCTAssertThrowsError(try store.save(invalid))
        XCTAssertEqual(try store.load(), sample)
    }
    func testViewModelCRUDAndCurrencyGuard() throws {
        let repo = try CoreDataLedger(inMemory: true)
        let model = FinanceViewModel(repository: repo)
        XCTAssertTrue(model.isReady)
        model.chooseCurrency(.EUR)
        let entry = Entry(title: "Design", cents: 15000, category: .freelance)
        XCTAssertTrue(model.save(entry))
        model.chooseCurrency(.USD)
        XCTAssertEqual(model.snapshot.currency, .EUR)
        var edited = entry; edited.cents = 17500
        XCTAssertTrue(model.save(edited))
        XCTAssertEqual(model.snapshot.entries, [edited])
        model.remove(edited)
        XCTAssertTrue(model.snapshot.entries.isEmpty)
    }
    func testReportsAndBackup() throws {
        let snapshot = SampleData.make()
        let url = try ReportService.backup(snapshot)
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertEqual(try ReportService.restore(url), snapshot)
        let csv = try ReportService.csv(snapshot, month: .now)
        let pdf = try ReportService.pdf(snapshot, month: .now)
        defer { try? FileManager.default.removeItem(at: csv); try? FileManager.default.removeItem(at: pdf) }
        XCTAssertTrue(try String(contentsOf: csv).hasPrefix("Date,Title,Direction"))
        XCTAssertEqual(String(data: try Data(contentsOf: pdf).prefix(4), encoding: .ascii), "%PDF")
    }
    func testConverterWithMockServiceAndOfflineCache() async throws {
        struct Mock: ExchangeRateService {
            var fails = false
            func latest() async throws -> RateTable {
                if fails { throw URLError(.notConnectedToInternet) }
                return RateTable(base: "USD", date: "2025-01-02", rates: ["EUR": Decimal(string: "0.80")!, "GBP": Decimal(string: "0.70")!])
            }
        }
        let suite = "FinoraTests.\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = ConverterViewModel(service: Mock(), defaults: defaults)
        await model.refresh()
        XCTAssertEqual(model.convert(100, from: "USD", to: "EUR"), 80)
        let offline = ConverterViewModel(service: Mock(fails: true), defaults: defaults)
        await offline.refresh()
        XCTAssertTrue(offline.cached)
        XCTAssertNotNil(offline.error)
        XCTAssertEqual(offline.convert(100, from: "USD", to: "GBP"), 70)
    }
}
