import SwiftUI
@MainActor struct AboutScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "chart.line.uptrend.xyaxis.circle.fill").font(.system(size: 55)).foregroundColor(Palette.mint)
                Text("Finora").font(.largeTitle.bold())
                Text(L("Personal finance, made clear.", "إدارة مالية شخصية بوضوح.")).font(.title3)
                Card {
                    Text(L("Privacy", "الخصوصية")).font(.headline)
                    Text(L("Finora stores your ledger locally. It does not connect to banks, move money, or provide financial advice. Reference exchange rates are fetched separately without sending your ledger.", "يخزن Finora سجلك محلياً. لا يتصل بالبنوك ولا يحول الأموال ولا يقدم نصائح مالية. يتم جلب أسعار الصرف دون إرسال السجل.")).foregroundStyle(.secondary)
                }
                Text("Version 1.0").font(.caption).foregroundStyle(.secondary)
            }.padding(24)
        }.background(Palette.page).navigationTitle(L("About", "عن التطبيق"))
    }
}
