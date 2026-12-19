import Foundation
import Combine

struct RateTable: Codable, Equatable {
    let base: String
    let date: String
    let rates: [String: Decimal]
}
protocol ExchangeRateService { func latest() async throws -> RateTable }
struct FrankfurterService: ExchangeRateService {
    var session: URLSession = .shared
    func latest() async throws -> RateTable {
        let url = URL(string: "https://api.frankfurter.dev/v1/latest?base=USD")!
        let (data, response) = try await session.data(from: url)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else { throw URLError(.badServerResponse) }
        let table = try JSONDecoder().decode(RateTable.self, from: data)
        guard table.base == "USD", !table.rates.isEmpty, table.rates.values.allSatisfy({ $0 > 0 }) else { throw URLError(.cannotDecodeContentData) }
        return table
    }
}
@MainActor final class ConverterViewModel: ObservableObject {
    @Published private(set) var table: RateTable?
    @Published private(set) var loading = false
    @Published private(set) var cached = false
    @Published var error: String?
    private let service: ExchangeRateService
    private let defaults: UserDefaults
    init(service: ExchangeRateService = FrankfurterService(), defaults: UserDefaults = .standard) {
        self.service = service; self.defaults = defaults
        if let data = defaults.data(forKey: "rateCache"), let saved = try? JSONDecoder().decode(RateTable.self, from: data) {
            table = saved; cached = true
        }
    }
    var codes: [String] { ["USD"] + (table?.rates.keys.sorted().filter { $0 != "USD" } ?? []) }
    func refresh() async {
        guard !loading else { return }
        loading = true; error = nil; defer { loading = false }
        do {
            let value = try await service.latest()
            table = value; cached = false
            if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: "rateCache") }
        } catch is CancellationError { return }
          catch { self.error = "Rates unavailable. Check your connection and try again."; cached = table != nil }
    }
    func convert(_ amount: Decimal, from: String, to: String) -> Decimal? {
        guard amount >= 0, let table else { return nil }
        let a: Decimal? = from == "USD" ? 1 : table.rates[from]
        let b: Decimal? = to == "USD" ? 1 : table.rates[to]
        guard let a, let b, a > 0 else { return nil }
        return amount / a * b
    }
}
