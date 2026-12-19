import SwiftUI
@MainActor struct ProfileScreen: View {
    @EnvironmentObject var session: SessionViewModel
    @State private var name = ""
    var body: some View {
        Form {
            Section {
                HStack {
                    Image(systemName: "person.crop.circle.fill").font(.system(size: 46)).foregroundColor(Palette.mint)
                    VStack(alignment: .leading) { Text(L("Local profile", "ملف محلي")).font(.headline); Text(L("No server account", "لا يوجد حساب على خادم")).font(.caption).foregroundStyle(.secondary) }
                }
                TextField(L("Display name", "الاسم"), text: $name)
                Button(L("Save profile", "حفظ الملف")) { session.saveName(name) }
            }
            Section(L("Security", "الأمان")) {
                Toggle(L("Face ID / device passcode", "بصمة الوجه / رمز الجهاز"), isOn: Binding(get: { session.lockEnabled }, set: { enabled in Task { await session.changeLock(enabled) } })).disabled(session.authenticating)
                Text(L("Lock your app using your device credentials. No passwords stored by Finora.", "اقفل التطبيق ببيانات جهازك. لا يخزن Finora كلمات مرور.")).font(.caption).foregroundStyle(.secondary)
                if let error = session.error { Text(error).font(.caption).foregroundColor(.red) }
            }
        }.navigationTitle(L("Profile", "الملف الشخصي")).onAppear { name = session.name }
    }
}
