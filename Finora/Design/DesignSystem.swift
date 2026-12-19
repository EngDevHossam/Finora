import SwiftUI
import FinanceCore

func L(_ english: String, _ arabic: String) -> String {
    UserDefaults.standard.bool(forKey: "arabic") ? arabic : english
}
enum Palette {
    static let navy = Color(red: 0.06, green: 0.11, blue: 0.23)
    static let blue = Color(red: 0.14, green: 0.28, blue: 0.52)
    static let mint = Color(red: 0.27, green: 0.74, blue: 0.62)
    static let income = Color(red: 0.10, green: 0.55, blue: 0.41)
    static let expense = Color(red: 0.90, green: 0.34, blue: 0.30)
    static let page = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
}
extension LedgerCategory {
    var title: String {
        switch self {
        case .salary: return L("Salary", "الراتب")
        case .freelance: return L("Freelance", "عمل حر")
        case .otherIncome: return L("Other income", "دخل آخر")
        case .groceries: return L("Groceries", "بقالة")
        case .dining: return L("Dining", "مطاعم")
        case .transport: return L("Transport", "مواصلات")
        case .housing: return L("Housing", "السكن")
        case .shopping: return L("Shopping", "تسوق")
        case .health: return L("Health", "الصحة")
        case .utilities: return L("Utilities", "الفواتير")
        case .entertainment: return L("Entertainment", "ترفيه")
        case .other: return L("Other", "أخرى")
        }
    }
    var symbol: String {
        switch self {
        case .salary: return "briefcase.fill"
        case .freelance: return "laptopcomputer"
        case .otherIncome: return "arrow.down.left"
        case .groceries: return "cart.fill"
        case .dining: return "fork.knife"
        case .transport: return "tram.fill"
        case .housing: return "house.fill"
        case .shopping: return "bag.fill"
        case .health: return "heart.fill"
        case .utilities: return "bolt.fill"
        case .entertainment: return "film.fill"
        case .other: return "ellipsis"
        }
    }
    var tint: Color {
        switch self {
        case .salary, .freelance, .otherIncome: return Palette.income
        case .groceries: return .green
        case .dining: return .orange
        case .transport: return .blue
        case .housing: return .indigo
        case .shopping: return .purple
        case .health: return .pink
        case .utilities: return .teal
        case .entertainment: return .cyan
        case .other: return .gray
        }
    }
}
@MainActor struct Card<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View { VStack(alignment: .leading, spacing: 14) { content }.padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Palette.card, in: RoundedRectangle(cornerRadius: 22)) }
}
@MainActor struct SectionTitle: View {
    let title: String
    var body: some View { Text(title).font(.title3.bold()).frame(maxWidth: .infinity, alignment: .leading) }
}
@MainActor struct PrimaryButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.headline).foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(Palette.blue, in: RoundedRectangle(cornerRadius: 16))
        }.buttonStyle(.plain)
    }
}
@MainActor struct CategoryIcon: View {
    let category: LedgerCategory
    var body: some View {
        Image(systemName: category.symbol).font(.system(size: 16, weight: .semibold)).foregroundColor(category.tint)
            .frame(width: 45, height: 45).background(category.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
            .accessibilityHidden(true)
    }
}
@MainActor struct EntryRow: View {
    let entry: Entry
    let currency: LedgerCurrency
    var body: some View {
        HStack(spacing: 12) {
            CategoryIcon(category: entry.category)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title).font(.subheadline.weight(.semibold)).lineLimit(1)
                Text(entry.category.title + " · " + entry.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 6)
            Text((entry.direction == .income ? "+" : "−") + ReportService.money(entry.cents, currency: currency))
                .font(.subheadline.weight(.semibold)).foregroundColor(entry.direction == .income ? Palette.income : .primary).minimumScaleFactor(0.65).lineLimit(1)
        }.padding(.vertical, 5)
    }
}
@MainActor struct EmptyPanel: View {
    let title: String
    let subtitle: String
    let icon: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 34, weight: .light)).foregroundColor(Palette.mint)
            Text(title).font(.headline)
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).padding(28)
    }
}
@MainActor struct MonthPicker: View {
    @Binding var month: Date
    var body: some View {
        HStack {
            Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 38) }.accessibilityLabel(L("Previous month", "الشهر السابق"))
            Spacer()
            Text(month.formatted(.dateTime.month(.wide).year())).font(.subheadline.weight(.semibold))
            Spacer()
            Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 38) }.accessibilityLabel(L("Next month", "الشهر التالي"))
        }.foregroundColor(.primary).background(Palette.card, in: RoundedRectangle(cornerRadius: 14))
    }
    private func shift(_ value: Int) { month = Calendar.current.date(byAdding: .month, value: value, to: month) ?? month }
}
