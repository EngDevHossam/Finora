import SwiftUI
import FinanceCore
@MainActor struct BudgetEditorScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @Environment(\.dismiss) var dismiss
    let month: Date
    let budget: Budget?
    @State private var category: LedgerCategory
    @State private var amount: String
    @State private var issue: String?
    init(month: Date, budget: Budget?) {
        self.month = month; self.budget = budget
        _category = State(initialValue: budget?.category ?? .groceries)
        _amount = State(initialValue: budget.map { NSDecimalNumber(decimal: Decimal($0.limitCents) / 100).stringValue } ?? "")
    }
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent(L("Month", "الشهر"), value: month.formatted(.dateTime.month(.wide).year()))
                    Picker(L("Category", "الفئة"), selection: $category) { ForEach(LedgerCategory.options(.expense)) { Text($0.title).tag($0) } }
                    HStack { Text(finance.snapshot.currency.rawValue); TextField("0.00", text: $amount).keyboardType(.decimalPad).accessibilityIdentifier("budgetAmount") }
                }
                if let issue { Text(issue).font(.caption).foregroundColor(.red) }
                Section { PrimaryButton(title: L("Save budget", "حفظ الميزانية"), action: save).accessibilityIdentifier("saveBudget") }
            }.navigationTitle(budget == nil ? L("New budget", "ميزانية جديدة") : L("Edit budget", "تعديل الميزانية"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button(L("Cancel", "إلغاء")) { dismiss() } } }
        }
    }
    private func save() {
        do {
            let value = try LedgerRules.parseCents(amount)
            let start = Calendar.current.dateInterval(of: .month, for: month)?.start ?? month
            if finance.save(Budget(id: budget?.id ?? UUID(), category: category, limitCents: value, month: start)) { dismiss() }
            else { issue = finance.error }
        } catch { issue = error.localizedDescription }
    }
}
