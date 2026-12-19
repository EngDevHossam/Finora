import SwiftUI
import FinanceCore

@MainActor struct TransactionEditorScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @Environment(\.dismiss) var dismiss
    let existing: Entry?
    @State private var direction: Direction
    @State private var category: LedgerCategory
    @State private var title: String
    @State private var amount: String
    @State private var date: Date
    @State private var note: String
    @State private var issue: String?
    init(entry: Entry? = nil) {
        existing = entry
        _direction = State(initialValue: entry?.direction ?? .expense)
        _category = State(initialValue: entry?.category ?? .groceries)
        _title = State(initialValue: entry?.title ?? "")
        _amount = State(initialValue: entry.map { NSDecimalNumber(decimal: Decimal($0.cents) / 100).stringValue } ?? "")
        _date = State(initialValue: entry?.date ?? .now)
        _note = State(initialValue: entry?.note ?? "")
    }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(L("Type", "النوع"), selection: $direction) {
                        Text(L("Expense", "مصروف")).tag(Direction.expense)
                        Text(L("Income", "دخل")).tag(Direction.income)
                    }.pickerStyle(.segmented)
                    HStack { Text(finance.snapshot.currency.rawValue).font(.headline).foregroundStyle(.secondary); TextField("0.00", text: $amount).keyboardType(.decimalPad).font(.system(size: 30, weight: .bold, design: .rounded)).accessibilityIdentifier("entryAmount") }
                }
                Section(L("Details", "التفاصيل")) {
                    TextField(L("Title", "العنوان"), text: $title).accessibilityIdentifier("entryTitle")
                    Picker(L("Category", "الفئة"), selection: $category) {
                        ForEach(LedgerCategory.options(direction)) { Text($0.title).tag($0) }
                    }
                    DatePicker(L("Date", "التاريخ"), selection: $date, displayedComponents: .date)
                    TextField(L("Note (optional)", "ملاحظة (اختياري)"), text: $note, axis: .vertical).lineLimit(3...5)
                }
                if let issue { Text(issue).foregroundColor(.red).font(.footnote) }
                Section { PrimaryButton(title: L("Save transaction", "حفظ المعاملة"), action: save).accessibilityIdentifier("saveEntry") }
            }.navigationTitle(existing == nil ? L("New transaction", "معاملة جديدة") : L("Edit transaction", "تعديل المعاملة")).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button(L("Cancel", "إلغاء")) { dismiss() } } }
                .onChange(of: direction) { next in if category.direction != next { category = LedgerCategory.options(next)[0] } }
        }
    }
    private func save() {
        do {
            let cents = try LedgerRules.parseCents(amount)
            let entry = Entry(id: existing?.id ?? UUID(), title: title.trimmingCharacters(in: .whitespacesAndNewlines), cents: cents, category: category, date: date, note: note)
            try LedgerRules.validate(entry)
            if finance.save(entry) { dismiss() } else { issue = finance.error }
        } catch { issue = error.localizedDescription }
    }
}
