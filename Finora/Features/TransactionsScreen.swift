import SwiftUI
import FinanceCore

@MainActor struct TransactionsScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @State private var query = ""
    @State private var filter: Direction?
    @State private var category: LedgerCategory?
    @State private var month = Date()
    @State private var editor = false
    @State private var allMonths = false
    @State private var sortLargest = false
    private var entries: [Entry] {
        let source = allMonths ? finance.snapshot.entries : LedgerRules.entries(finance.snapshot.entries, in: month)
        let result = LedgerRules.filtered(source, query: query, direction: filter, category: category)
        return sortLargest ? result.sorted { $0.cents > $1.cents } : result
    }
    var body: some View {
        VStack(spacing: 10) {
            VStack(spacing: 8) {
                HStack {
                    Picker(L("Type", "النوع"), selection: $filter) {
                        Text(L("All", "الكل")).tag(Direction?.none)
                        Text(L("Income", "الدخل")).tag(Optional(Direction.income))
                        Text(L("Expenses", "المصروفات")).tag(Optional(Direction.expense))
                    }.pickerStyle(.segmented)
                    Menu {
                        Button(L("All categories", "كل الفئات")) { category = nil }
                        ForEach(LedgerCategory.allCases) { item in Button(item.title) { category = item } }
                        Toggle(L("Largest first", "الأكبر أولاً"), isOn: $sortLargest)
                    } label: { Image(systemName: category == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill").font(.title2) }.accessibilityLabel(L("Filter and sort", "تصفية وترتيب"))
                }
                Toggle(L("All months", "كل الشهور"), isOn: $allMonths).font(.subheadline)
                if !allMonths { MonthPicker(month: $month) }
                if let category { Button { self.category = nil } label: { Label(category.title, systemImage: "xmark.circle.fill").font(.caption) } }
            }.padding(.horizontal, 18).padding(.top, 8)
            if entries.isEmpty {
                Spacer(); EmptyPanel(title: L("No transactions found", "لا توجد معاملات"), subtitle: L("Try a different filter or add a transaction.", "غيّر عوامل التصفية أو أضف معاملة."), icon: "tray"); Spacer()
            } else {
                List {
                    ForEach(entries) { entry in
                        NavigationLink { TransactionDetailScreen(entryID: entry.id) } label: { EntryRow(entry: entry, currency: finance.snapshot.currency) }
                            .swipeActions { Button(role: .destructive) { finance.remove(entry) } label: { Label(L("Delete", "حذف"), systemImage: "trash") } }
                    }
                }.listStyle(.insetGrouped)
            }
        }.background(Palette.page).navigationTitle(L("Activity", "المعاملات"))
            .searchable(text: $query, prompt: L("Search transactions", "ابحث عن معاملة"))
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button { editor = true } label: { Image(systemName: "plus.circle.fill").font(.title2) }.accessibilityLabel(L("Add transaction", "إضافة معاملة")).accessibilityIdentifier("activityAdd") } }
            .sheet(isPresented: $editor) { TransactionEditorScreen() }
    }
}
