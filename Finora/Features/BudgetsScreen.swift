import SwiftUI
import FinanceCore
@MainActor struct BudgetsScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @State private var month = Date()
    @State private var editor = false
    @State private var selected: Budget?
    @State private var deleting: Budget?
    private var budgets: [Budget] { finance.snapshot.budgets.filter { Calendar.current.isDate($0.month, equalTo: month, toGranularity: .month) }.sorted { $0.category.rawValue < $1.category.rawValue } }
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                MonthPicker(month: $month)
                let total = budgets.reduce(Int64(0)) { $0 + $1.limitCents }
                let used = budgets.reduce(Int64(0)) { $0 + LedgerRules.used($1, entries: finance.snapshot.entries) }
                VStack(alignment: .leading, spacing: 12) {
                    Text(L("Monthly budget", "الميزانية الشهرية")).foregroundColor(.white.opacity(0.75)).font(.subheadline)
                    Text(ReportService.money(total - used, currency: finance.snapshot.currency)).font(.system(size: 34, weight: .bold, design: .rounded)).foregroundColor(.white).minimumScaleFactor(0.6)
                    Text(L("Remaining across budgeted categories", "المتبقي في الفئات المحددة")).font(.caption).foregroundColor(.white.opacity(0.75))
                    ProgressView(value: total > 0 ? min(1, Double(used) / Double(total)) : 0).tint(Palette.mint)
                    HStack { Text(ReportService.money(used, currency: finance.snapshot.currency) + " " + L("used", "مستخدم")); Spacer(); Text(ReportService.money(total, currency: finance.snapshot.currency)) }.font(.caption).foregroundColor(.white)
                }.padding(22).frame(maxWidth: .infinity, alignment: .leading).background(Palette.navy, in: RoundedRectangle(cornerRadius: 24))
                HStack { SectionTitle(title: L("By category", "حسب الفئة")); Spacer(); Button { selected = nil; editor = true } label: { Label(L("Add", "إضافة"), systemImage: "plus") }.font(.subheadline.weight(.semibold)).accessibilityIdentifier("budgetAdd") }
                if budgets.isEmpty { Card { EmptyPanel(title: L("No budgets", "لا توجد ميزانيات"), subtitle: L("Set a monthly category limit.", "حدد سقفاً شهرياً للفئة."), icon: "chart.pie") } }
                ForEach(budgets) { budget in
                    let used = LedgerRules.used(budget, entries: finance.snapshot.entries)
                    Card {
                        HStack {
                            CategoryIcon(category: budget.category)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(budget.category.title).font(.headline)
                                Text(ReportService.money(used, currency: finance.snapshot.currency) + " / " + ReportService.money(budget.limitCents, currency: finance.snapshot.currency)).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Menu { Button(L("Edit", "تعديل")) { selected = budget; editor = true }; Button(L("Delete", "حذف"), role: .destructive) { deleting = budget } } label: { Image(systemName: "ellipsis.circle").font(.title2) }.accessibilityLabel(L("Budget options", "خيارات الميزانية"))
                        }
                        ProgressView(value: min(1, Double(used) / Double(budget.limitCents))).tint(used > budget.limitCents ? Palette.expense : budget.category.tint)
                        HStack {
                            Text((used > budget.limitCents ? L("Over by ", "تجاوز بمقدار ") : L("Left ", "متبقي ")) + ReportService.money(abs(budget.limitCents - used), currency: finance.snapshot.currency))
                                .font(.caption.weight(.medium)).foregroundColor(used > budget.limitCents ? Palette.expense : .secondary)
                            Spacer()
                            Text("\(Int(Double(used) / Double(budget.limitCents) * 100))%").font(.caption.monospacedDigit())
                        }
                    }
                }
            }.padding(18)
        }.background(Palette.page).navigationTitle(L("Budgets", "الميزانيات"))
            .sheet(isPresented: $editor, onDismiss: { selected = nil }) { BudgetEditorScreen(month: month, budget: selected) }
            .confirmationDialog(L("Delete budget?", "حذف الميزانية؟"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) {
                Button(L("Delete", "حذف"), role: .destructive) { if let deleting { finance.remove(deleting) }; deleting = nil }
            }
    }
}
