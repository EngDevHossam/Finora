import SwiftUI
import FinanceCore
@MainActor struct TransactionDetailScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @Environment(\.dismiss) var dismiss
    let entryID: UUID
    @State private var edit = false
    @State private var confirm = false
    var body: some View {
        ScrollView {
            if let entry = finance.snapshot.entries.first(where: { $0.id == entryID }) {
                VStack(spacing: 18) {
                    Card {
                        CategoryIcon(category: entry.category)
                        Text(entry.title).font(.title2.bold())
                        Text((entry.direction == .income ? "+" : "−") + ReportService.money(entry.cents, currency: finance.snapshot.currency)).font(.largeTitle.bold())
                        Divider()
                        LabeledContent(L("Category", "الفئة"), value: entry.category.title)
                        LabeledContent(L("Date", "التاريخ"), value: entry.date.formatted(date: .long, time: .omitted))
                        if !entry.note.isEmpty { Text(entry.note).foregroundStyle(.secondary) }
                    }
                    PrimaryButton(title: L("Edit transaction", "تعديل المعاملة")) { edit = true }
                    Button(L("Delete transaction", "حذف المعاملة"), role: .destructive) { confirm = true }
                }.padding(18).sheet(isPresented: $edit) { TransactionEditorScreen(entry: entry) }
                    .confirmationDialog(L("Delete this transaction?", "حذف هذه المعاملة؟"), isPresented: $confirm, titleVisibility: .visible) {
                        Button(L("Delete", "حذف"), role: .destructive) { finance.remove(entry); if finance.error == nil { dismiss() } }
                    }
            } else { EmptyPanel(title: L("Transaction unavailable", "المعاملة غير متاحة"), subtitle: "", icon: "questionmark.circle") }
        }.background(Palette.page).navigationTitle(L("Transaction", "المعاملة")).navigationBarTitleDisplayMode(.inline)
    }
}
