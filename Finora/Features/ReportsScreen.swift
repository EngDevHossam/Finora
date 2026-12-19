import SwiftUI
import UniformTypeIdentifiers
import FinanceCore
@MainActor struct ReportsScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @State private var month = Date()
    @State private var report: URL?
    @State private var backup: URL?
    @State private var pending: LedgerSnapshot?
    @State private var importing = false
    @State private var error: String?
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                MonthPicker(month: $month)
                Card {
                    SectionTitle(title: L("Monthly statement", "كشف شهري"))
                    let entries = LedgerRules.entries(finance.snapshot.entries, in: month)
                    let totals = LedgerRules.summary(entries)
                    LabeledContent(L("Income", "الدخل"), value: ReportService.money(totals.income, currency: finance.snapshot.currency))
                    LabeledContent(L("Expenses", "المصاريف"), value: ReportService.money(totals.expense, currency: finance.snapshot.currency))
                    LabeledContent(L("Net", "الصافي"), value: ReportService.money(totals.balance, currency: finance.snapshot.currency))
                    PrimaryButton(title: L("Generate PDF", "إنشاء PDF")) { make { try ReportService.pdf(finance.snapshot, month: month) } }
                    Button(L("Generate CSV", "إنشاء CSV")) { make { try ReportService.csv(finance.snapshot, month: month) } }
                    if let report { ShareLink(item: report) { Label(L("Share generated report", "مشاركة التقرير"), systemImage: "square.and.arrow.up") } }
                }
                Card {
                    SectionTitle(title: L("Backup & restore", "النسخ والاستعادة"))
                    Text(L("Export a JSON backup or restore one. Restoring replaces the local ledger. Share files only with trusted recipients.", "صدّر نسخة JSON أو استعد نسخة. الاستعادة تستبدل السجل المحلي. شارك الملفات مع جهات موثوقة فقط.")).font(.subheadline).foregroundStyle(.secondary)
                    Button(L("Create backup", "إنشاء نسخة")) { do { backup = try ReportService.backup(finance.snapshot) } catch { self.error = error.localizedDescription } }
                    if let backup { ShareLink(item: backup) { Label(L("Share backup", "مشاركة النسخة"), systemImage: "square.and.arrow.up") } }
                    Button(L("Import backup", "استيراد نسخة")) { importing = true }
                }
                if let error { Text(error).foregroundColor(.red).font(.footnote) }
            }.padding(18)
        }.background(Palette.page).navigationTitle(L("Reports", "التقارير"))
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                do { pending = try ReportService.restore(result.get()) } catch { self.error = error.localizedDescription }
            }
            .confirmationDialog(L("Replace your local ledger?", "استبدال السجل المحلي؟"), isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }), titleVisibility: .visible) {
                Button(L("Replace ledger", "استبدال السجل"), role: .destructive) {
                    if let pending { if !finance.replace(pending) { error = finance.error }; self.pending = nil }
                    report = nil; backup = nil
                }
            }
            .onChange(of: month) { _ in report = nil }
    }
    private func make(_ work: () throws -> URL) {
        do { report = try work(); error = nil } catch { self.error = error.localizedDescription }
    }
}
