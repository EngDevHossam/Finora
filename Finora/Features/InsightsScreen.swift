import SwiftUI
import Charts
import FinanceCore
@MainActor struct InsightsScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @State private var month = Date()
    private struct Spending: Identifiable {
        let category: LedgerCategory
        let cents: Int64
        var id: LedgerCategory { category }
    }
    private var monthly: [Entry] { LedgerRules.entries(finance.snapshot.entries, in: month) }
    private var spending: [Spending] {
        Dictionary(grouping: monthly.filter { $0.direction == .expense }, by: \.category)
            .map { Spending(category: $0.key, cents: $0.value.reduce(0) { $0 + $1.cents }) }.sorted { $0.cents > $1.cents }
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                MonthPicker(month: $month)
                let total = LedgerRules.summary(monthly)
                Card {
                    SectionTitle(title: L("Spending breakdown", "توزيع المصروفات"))
                    if spending.isEmpty { EmptyPanel(title: L("Nothing to chart", "لا توجد بيانات"), subtitle: L("Add an expense to see the breakdown.", "أضف مصروفاً لمشاهدة التوزيع."), icon: "chart.pie") }
                    else {
                        ZStack {
                            RingChart(segments: spending.map { ($0.category.tint, Double($0.cents) / Double(total.expense)) })
                                .frame(width: 154, height: 154)
                            VStack(spacing: 4) { Text(L("Spent", "المصروف")).font(.caption).foregroundStyle(.secondary); Text(ReportService.money(total.expense, currency: finance.snapshot.currency)).font(.headline).minimumScaleFactor(0.6).lineLimit(1) }.frame(width: 122)
                        }.frame(maxWidth: .infinity).padding(.vertical, 6).accessibilityLabel(L("Expense distribution", "توزيع المصروفات"))
                        ForEach(spending) { item in
                            HStack {
                                Circle().fill(item.category.tint).frame(width: 10, height: 10)
                                Text(item.category.title).font(.subheadline)
                                Spacer()
                                Text(ReportService.money(item.cents, currency: finance.snapshot.currency)).font(.subheadline.weight(.semibold))
                            }
                        }
                    }
                }
                Card {
                    SectionTitle(title: L("Last six months", "آخر ستة أشهر"))
                    let months = (0..<6).reversed().compactMap { Calendar.current.date(byAdding: .month, value: -$0, to: month) }
                    Chart {
                        ForEach(months, id: \.self) { date in
                            let summary = LedgerRules.summary(LedgerRules.entries(finance.snapshot.entries, in: date))
                            BarMark(x: .value("Month", date, unit: .month), y: .value("Income", Double(summary.income) / 100)).foregroundStyle(Palette.income).position(by: .value("Type", "Income"))
                            BarMark(x: .value("Month", date, unit: .month), y: .value("Expenses", Double(summary.expense) / 100)).foregroundStyle(Palette.expense).position(by: .value("Type", "Expenses"))
                        }
                    }.chartXAxis { AxisMarks(values: .stride(by: .month)) { _ in AxisGridLine(); AxisValueLabel(format: .dateTime.month(.abbreviated)) } }.chartLegend(.hidden).frame(height: 185)
                    HStack { Label(L("Income", "الدخل"), systemImage: "circle.fill").foregroundColor(Palette.income); Label(L("Expenses", "المصروفات"), systemImage: "circle.fill").foregroundColor(Palette.expense) }.font(.caption)
                }
                NavigationLink { ReportsScreen() } label: {
                    HStack { Image(systemName: "doc.text"); Text(L("Export monthly reports", "تصدير التقارير الشهرية")); Spacer(); Image(systemName: "chevron.right") }.padding(17).background(Palette.card, in: RoundedRectangle(cornerRadius: 17))
                }.buttonStyle(.plain)
            }.padding(18)
        }.background(Palette.page).navigationTitle(L("Insights", "التحليلات"))
    }
}
@MainActor private struct RingChart: View {
    let segments: [(Color, Double)]
    var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.12), lineWidth: 20)
            ForEach(segments.indices, id: \.self) { index in
                let start = segments.prefix(index).reduce(0.0) { $0 + $1.1 }
                Circle().trim(from: start, to: min(1, start + segments[index].1))
                    .stroke(segments[index].0, style: StrokeStyle(lineWidth: 20, lineCap: .butt)).rotationEffect(.degrees(-90))
            }
        }
    }
}
