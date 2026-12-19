import Foundation

public enum Direction: String, Codable, CaseIterable, Sendable { case income, expense }
public enum LedgerCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case salary, freelance, otherIncome, groceries, dining, transport, housing, shopping, health, utilities, entertainment, other
    public var id: String { rawValue }
    public var direction: Direction { [.salary, .freelance, .otherIncome].contains(self) ? .income : .expense }
    public static func options(_ direction: Direction) -> [LedgerCategory] { allCases.filter { $0.direction == direction } }
}
public enum LedgerCurrency: String, Codable, CaseIterable, Identifiable, Sendable {
    case USD, EUR, GBP, EGP, SAR, AED, CAD, AUD, INR
    public var id: String { rawValue }
}
public struct Entry: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var cents: Int64
    public var category: LedgerCategory
    public var date: Date
    public var note: String
    public var direction: Direction { category.direction }
    public init(id: UUID = UUID(), title: String, cents: Int64, category: LedgerCategory, date: Date = .now, note: String = "") {
        self.id = id; self.title = title; self.cents = cents; self.category = category; self.date = date; self.note = note
    }
}
public struct Budget: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var category: LedgerCategory
    public var limitCents: Int64
    public var month: Date
    public init(id: UUID = UUID(), category: LedgerCategory, limitCents: Int64, month: Date) {
        self.id = id; self.category = category; self.limitCents = limitCents; self.month = month
    }
}
public struct LedgerSnapshot: Codable, Equatable, Sendable {
    public var entries: [Entry]
    public var budgets: [Budget]
    public var currency: LedgerCurrency
    public init(entries: [Entry] = [], budgets: [Budget] = [], currency: LedgerCurrency = .USD) {
        self.entries = entries; self.budgets = budgets; self.currency = currency
    }
}
public struct Summary: Equatable, Sendable {
    public let income: Int64
    public let expense: Int64
    public var balance: Int64 { income - expense }
}
public enum LedgerError: Error, LocalizedError, Equatable {
    case invalidAmount, invalidTitle, invalidBudget, duplicateBudget, duplicateID, tooManyRecords, invalidDate
    public var errorDescription: String? {
        switch self {
        case .invalidAmount: return "Enter a positive amount with at most two decimal places."
        case .invalidTitle: return "Enter a title between 1 and 80 characters."
        case .invalidBudget: return "Choose an expense category and a positive budget."
        case .duplicateBudget: return "A budget already exists for this category and month."
        case .duplicateID: return "The backup contains duplicate records."
        case .tooManyRecords: return "The ledger exceeds the supported record limit."
        case .invalidDate: return "The record has an invalid date."
        }
    }
}
