import SwiftUI
import FinanceCore
@MainActor struct OnboardingScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @EnvironmentObject var session: SessionViewModel
    @Binding var finished: Bool
    @State private var name = ""
    @State private var currency = LedgerCurrency.USD
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "chart.line.uptrend.xyaxis.circle.fill").font(.system(size: 55)).foregroundColor(Palette.mint)
                    Text("finora.").font(.system(size: 52, weight: .heavy, design: .rounded))
                    Text(L("Make sense of your money.", "افهم أموالك بشكل أفضل.")).font(.largeTitle.bold())
                    Text(L("A private space to track income, spending and monthly budgets.", "مساحة خاصة لمتابعة الدخل والمصروفات والميزانية الشهرية.")).foregroundColor(.white.opacity(0.75))
                }.foregroundColor(.white).padding(27).frame(maxWidth: .infinity, alignment: .leading)
                    .background(LinearGradient(colors: [Palette.navy, Palette.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 28))
                Card {
                    Text(L("Your local profile", "ملفك الشخصي المحلي")).font(.headline)
                    TextField(L("Name (optional)", "الاسم (اختياري)"), text: $name).textFieldStyle(.roundedBorder)
                    Picker(L("Ledger currency", "عملة السجل"), selection: $currency) {
                        ForEach(LedgerCurrency.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                PrimaryButton(title: L("Start with demo data", "ابدأ بالبيانات التجريبية")) { complete(sample: true) }.accessibilityIdentifier("startDemo")
                Button(L("Start with an empty ledger", "ابدأ بسجل فارغ")) { complete(sample: false) }.frame(maxWidth: .infinity).accessibilityIdentifier("startEmpty")
                Text(L("All data stays on this device. No bank account connection or server sign-in.", "تظل البيانات على جهازك. لا يوجد اتصال بحساب مصرفي أو تسجيل دخول لخادم.")).font(.caption).foregroundStyle(.secondary)
            }.padding(24)
        }.background(Palette.page)
    }
    private func complete(sample: Bool) {
        session.saveName(name)
        finance.chooseCurrency(currency)
        if sample { finance.loadSample() }
        if finance.error == nil { finished = true }
    }
}
