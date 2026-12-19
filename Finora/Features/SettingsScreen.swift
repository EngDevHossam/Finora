import SwiftUI
import FinanceCore
@MainActor struct SettingsScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @EnvironmentObject var session: SessionViewModel
    @AppStorage("arabic") private var arabic = false
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("reminderEnabled") private var reminder = false
    @State private var reminderBusy = false
    @State private var error: String?
    @State private var clear = false
    var body: some View {
        List {
            Section {
                NavigationLink { ProfileScreen() } label: {
                    HStack(spacing: 13) {
                        Image(systemName: "person.crop.circle.fill").font(.system(size: 39)).foregroundColor(Palette.mint)
                        VStack(alignment: .leading) {
                            Text(session.name.isEmpty ? L("Your profile", "ملفك الشخصي") : session.name).font(.headline)
                            Text(session.lockEnabled ? L("App lock enabled", "القفل مفعل") : L("Local account", "حساب محلي")).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Section(L("Tools", "الأدوات")) {
                NavigationLink { ConverterScreen() } label: { Label(L("Currency converter", "محول العملات"), systemImage: "arrow.left.arrow.right.circle") }
                NavigationLink { ReportsScreen() } label: { Label(L("Reports & backup", "التقارير والنسخ الاحتياطي"), systemImage: "doc.text") }
                Toggle(isOn: Binding(get: { reminder }, set: { value in
                    Task { await setReminder(value) }
                })) { Label(L("Daily reminder at 8 PM", "تذكير يومي 8 مساءً"), systemImage: "bell") }.disabled(reminderBusy)
                if let error { Text(error).foregroundColor(.red).font(.caption) }
            }
            Section(L("Preferences", "التفضيلات")) {
                Picker(L("Language", "اللغة"), selection: $arabic) { Text("English").tag(false); Text("العربية").tag(true) }
                Picker(L("Appearance", "المظهر"), selection: $appearance) {
                    Text(L("System", "النظام")).tag("system"); Text(L("Light", "فاتح")).tag("light"); Text(L("Dark", "داكن")).tag("dark")
                }
                Picker(L("Ledger currency", "عملة السجل"), selection: Binding(get: { finance.snapshot.currency }, set: { finance.chooseCurrency($0) })) {
                    ForEach(LedgerCurrency.allCases) { Text($0.rawValue).tag($0) }
                }.disabled(!finance.snapshot.entries.isEmpty || !finance.snapshot.budgets.isEmpty)
                Text(L("Currency can only change when the ledger is empty.", "يمكن تغيير العملة فقط عندما يكون السجل فارغاً.")).font(.caption).foregroundStyle(.secondary)
            }
            Section(L("Data", "البيانات")) {
                Button(L("Load sample data", "تحميل بيانات تجريبية")) { finance.loadSample() }.disabled(!finance.snapshot.entries.isEmpty || !finance.snapshot.budgets.isEmpty)
                Button(L("Clear local ledger", "مسح السجل المحلي"), role: .destructive) { clear = true }
                NavigationLink { AboutScreen() } label: { Label(L("About Finora", "عن Finora"), systemImage: "info.circle") }
            }
        }.navigationTitle(L("Settings", "الإعدادات"))
            .confirmationDialog(L("Permanently clear transactions and budgets?", "حذف المعاملات والميزانيات نهائياً؟"), isPresented: $clear, titleVisibility: .visible) {
                Button(L("Clear ledger", "مسح السجل"), role: .destructive) { finance.clear() }
            }
    }
    private func setReminder(_ enabled: Bool) async {
        reminderBusy = true; defer { reminderBusy = false }
        do { try await ReminderService().setEnabled(enabled); reminder = enabled; error = nil }
        catch { self.error = error.localizedDescription }
    }
}
