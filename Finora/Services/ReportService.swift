import Foundation
import UIKit
import FinanceCore

enum ReportService {
    static func money(_ cents: Int64, currency: LedgerCurrency) -> String {
        let formatter = NumberFormatter(); formatter.numberStyle = .currency; formatter.currencyCode = currency.rawValue
        return formatter.string(from: NSDecimalNumber(decimal: Decimal(cents) / 100)) ?? "\(currency.rawValue) \(Decimal(cents) / 100)"
    }
    private static func file(_ extensionName: String) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("Finora-\(UUID().uuidString).\(extensionName)")
    }
    static func backup(_ snapshot: LedgerSnapshot) throws -> URL {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let url = file("json"); try encoder.encode(snapshot).write(to: url, options: [.atomic, .completeFileProtection]); return url
    }
    static func restore(_ url: URL) throws -> LedgerSnapshot {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard size <= 10_000_000 else { throw LedgerError.tooManyRecords }
        let result = try JSONDecoder().decode(LedgerSnapshot.self, from: Data(contentsOf: url))
        try LedgerRules.validate(result); return result
    }
    static func csv(_ snapshot: LedgerSnapshot, month: Date) throws -> URL {
        func field(_ string: String) -> String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            let value = ["=", "+", "-", "@"].contains(String(trimmed.prefix(1))) ? "'" + string : string
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        let df = ISO8601DateFormatter()
        let lines = LedgerRules.entries(snapshot.entries, in: month).sorted { $0.date > $1.date }.map { e in
            [df.string(from: e.date), field(e.title), e.direction.rawValue, e.category.rawValue, NSDecimalNumber(decimal: Decimal(e.cents) / 100).stringValue, snapshot.currency.rawValue, field(e.note)].joined(separator: ",")
        }
        let url = file("csv")
        try Data((["Date,Title,Direction,Category,Amount,Currency,Note"] + lines).joined(separator: "\n").utf8).write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }
    @MainActor static func pdf(_ snapshot: LedgerSnapshot, month: Date) throws -> URL {
        let entries = LedgerRules.entries(snapshot.entries, in: month).sorted { $0.date > $1.date }
        let totals = LedgerRules.summary(entries)
        let url = file("pdf")
        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        try renderer.writePDF(to: url) { context in
            func line(_ string: String, at y: CGFloat, size: CGFloat = 12, bold: Bool = false) {
                let style = NSMutableParagraphStyle(); style.lineBreakMode = .byTruncatingTail
                (string as NSString).draw(in: CGRect(x: 40, y: y, width: 515, height: 24), withAttributes: [
                    .font: bold ? UIFont.boldSystemFont(ofSize: size) : UIFont.systemFont(ofSize: size), .foregroundColor: UIColor.black, .paragraphStyle: style])
            }
            func header() {
                context.beginPage()
                line("FINORA  /  Monthly statement", at: 35, size: 20, bold: true)
                line(month.formatted(.dateTime.month(.wide).year()), at: 67)
                line("Income: " + money(totals.income, currency: snapshot.currency), at: 100)
                line("Expenses: " + money(totals.expense, currency: snapshot.currency), at: 124)
                line("Net: " + money(totals.balance, currency: snapshot.currency), at: 148, bold: true)
            }
            header()
            var y: CGFloat = 195
            for entry in entries {
                if y > 780 { header(); y = 195 }
                let sign = entry.direction == .income ? "+" : "-"
                line(entry.date.formatted(date: .abbreviated, time: .omitted) + "  |  " + entry.title + "  |  " + sign + money(entry.cents, currency: snapshot.currency), at: y)
                y += 25
            }
            if entries.isEmpty { line("No transactions this month.", at: y) }
        }
        try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: url.path)
        return url
    }
}
