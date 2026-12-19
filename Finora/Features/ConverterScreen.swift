import SwiftUI
import FinanceCore
@MainActor struct ConverterScreen: View {
    @StateObject private var model = ConverterViewModel()
    @State private var amount = "100"
    @State private var from = "USD"
    @State private var to = "EUR"
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Card {
                    Text(L("Amount", "المبلغ")).font(.caption).foregroundStyle(.secondary)
                    TextField("0.00", text: $amount).font(.system(size: 35, weight: .bold, design: .rounded)).keyboardType(.decimalPad)
                    Picker(L("From", "من"), selection: $from) { ForEach(Array(Set(model.codes + [from, to])).sorted(), id: \.self) { Text($0).tag($0) } }
                    Button { let previous = from; from = to; to = previous } label: { Image(systemName: "arrow.up.arrow.down").font(.title2).frame(maxWidth: .infinity) }.accessibilityLabel(L("Swap currencies", "تبديل العملات"))
                    Picker(L("To", "إلى"), selection: $to) { ForEach(Array(Set(model.codes + [from, to])).sorted(), id: \.self) { Text($0).tag($0) } }
                    Divider()
                    if let cents = try? LedgerRules.parseCents(amount), let result = model.convert(Decimal(cents) / 100, from: from, to: to) {
                        Text(NSDecimalNumber(decimal: result).doubleValue.formatted(.number.precision(.fractionLength(2))) + " " + to).font(.largeTitle.bold()).foregroundColor(Palette.income).minimumScaleFactor(0.6)
                    } else { Text("—").font(.largeTitle.bold()) }
                    if let table = model.table {
                        Text((model.cached ? L("Cached rates • ", "أسعار مخزنة • ") : L("Reference rates • ", "أسعار مرجعية • ")) + table.date).font(.caption).foregroundStyle(.secondary)
                    }
                }
                if model.loading { ProgressView() }
                if let error = model.error { Text(error).font(.footnote).foregroundStyle(.secondary) }
                PrimaryButton(title: L("Refresh exchange rates", "تحديث أسعار الصرف")) { Task { await model.refresh() } }.disabled(model.loading)
                Text(L("Reference rates from Frankfurter, not bank quotes. Conversion is separate from your ledger and does not change recorded amounts.", "أسعار مرجعية من Frankfurter وليست أسعار البنوك. التحويل مستقل عن السجل ولا يغير مبالغه.")).font(.caption).foregroundStyle(.secondary)
            }.padding(18)
        }.background(Palette.page).navigationTitle(L("Currency converter", "محول العملات")).task { if model.table == nil { await model.refresh() } }
            .onChange(of: model.codes) { codes in if !codes.contains(to) { to = codes.first(where: { $0 != from }) ?? "USD" } }
    }
}
