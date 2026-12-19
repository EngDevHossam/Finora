import SwiftUI
import Charts
import FinanceCore

@MainActor struct DashboardScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @EnvironmentObject var session: SessionViewModel
    @State private var month = Date()
    @State private var editor = false
    @State private var hide = false
    private var monthly: [Entry] { LedgerRules.entries(finance.snapshot.entries, in: month) }
    var body: some View {
        let totals = LedgerRules.summary(monthly)
        let currency = finance.snapshot.currency
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L("Personal ledger", "السجل الشخصي")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        Text(session.name.isEmpty ? L("Hello there", "أهلاً بك") : L("Hello, ", "أهلاً، ") + session.name).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Spacer()
                    Button { editor = true } label: {
                        Image(systemName: "plus").font(.title3.bold()).foregroundColor(.white).frame(width: 45, height: 45)
                            .background(Palette.blue, in: Circle())
                    }.accessibilityLabel(L("Add transaction", "إضافة معاملة")).accessibilityIdentifier("dashboardAdd")
                }
                MonthPicker(month: $month)
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Text(L("Total balance", "الرصيد الإجمالي")).font(.subheadline).foregroundColor(.white.opacity(0.75))
                        Spacer()
                        Button { hide.toggle() } label: { Image(systemName: hide ? "eye.slash" : "eye").foregroundColor(.white.opacity(0.8)) }.accessibilityLabel(L("Hide or show balance", "إخفاء أو إظهار الرصيد"))
                    }
                    Text(hide ? "••••••" : ReportService.money(LedgerRules.summary(finance.snapshot.entries).balance, currency: currency))
                        .font(.system(size: 35, weight: .bold, design: .rounded)).foregroundColor(.white).minimumScaleFactor(0.55).lineLimit(1)
                    Rectangle().fill(.white.opacity(0.15)).frame(height: 1)
                    HStack(alignment: .top) {
                        metric(L("Income", "الدخل"), totals.income, currency, "arrow.down.left", Palette.mint)
                        Spacer()
                        metric(L("Expenses", "المصروفات"), totals.expense, currency, "arrow.up.right", Color(red: 1, green: 0.68, blue: 0.62))
                    }
                }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
                    .background(LinearGradient(colors: [Palette.navy, Palette.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25))
                Card {
                    HStack { SectionTitle(title: L("Cash flow", "التدفق النقدي")); Text(currency.rawValue).font(.caption).foregroundStyle(.secondary) }
                    if monthly.isEmpty { EmptyPanel(title: L("No activity", "لا يوجد نشاط"), subtitle: L("Add your first transaction.", "أضف أول معاملة."), icon: "chart.bar") }
                    else {
                        CashFlowChart(entries: monthly, month: month).frame(height: 155)
                        HStack { legend(Palette.income, L("Income", "الدخل")); legend(Palette.expense, L("Expenses", "المصروفات")) }.font(.caption)
                    }
                }
                HStack { SectionTitle(title: L("Recent activity", "آخر المعاملات")); Spacer(); NavigationLink(L("See all", "عرض الكل")) { TransactionsScreen() }.font(.subheadline.weight(.semibold)) }
                Card {
                    let recent = Array(monthly.sorted { $0.date > $1.date }.prefix(4))
                    if recent.isEmpty { EmptyPanel(title: L("No transactions", "لا توجد معاملات"), subtitle: L("Your activity will appear here.", "ستظهر معاملاتك هنا."), icon: "list.bullet.rectangle") }
                    else {
                        ForEach(recent) { item in NavigationLink { TransactionDetailScreen(entryID: item.id) } label: { EntryRow(entry: item, currency: currency) }.buttonStyle(.plain) }
                    }
                }
            }.padding(18)
        }.background(Palette.page).navigationTitle("Finora").navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $editor) { TransactionEditorScreen() }
    }
    private func metric(_ label: String, _ cents: Int64, _ currency: LedgerCurrency, _ image: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(label, systemImage: image).font(.caption.weight(.semibold)).foregroundColor(color)
            Text(hide ? "••••" : ReportService.money(cents, currency: currency)).font(.headline).foregroundColor(.white).minimumScaleFactor(0.6).lineLimit(1)
        }
    }
    private func legend(_ color: Color, _ title: String) -> some View {
        HStack(spacing: 5) { Circle().fill(color).frame(width: 9,height: 9); Text(title).foregroundStyle(.secondary) }
    }
}
@MainActor struct CashFlowChart: View {
    let entries: [Entry]
    let month: Date
    var body: some View {
        Chart {
            ForEach(0..<5, id: \.self) { week in
                let items = entries.filter { min(4, (Calendar.current.component(.day, from: $0.date) - 1) / 7) == week }
                let summary = LedgerRules.summary(items)
                BarMark(x: .value("Week", "W\(week + 1)"), y: .value("Income", Double(summary.income) / 100))
                    .foregroundStyle(Palette.income).position(by: .value("Direction", "Income")).cornerRadius(4)
                BarMark(x: .value("Week", "W\(week + 1)"), y: .value("Expenses", Double(summary.expense) / 100))
                    .foregroundStyle(Palette.expense).position(by: .value("Direction", "Expenses")).cornerRadius(4)
            }
        }.chartLegend(.hidden).accessibilityLabel(L("Weekly income and expenses chart", "رسم الدخل والمصروفات الأسبوعية"))
    }
}
