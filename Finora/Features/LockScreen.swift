import SwiftUI
@MainActor struct LockScreen: View {
    @EnvironmentObject var session: SessionViewModel
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.shield.fill").font(.system(size: 64)).foregroundColor(Palette.mint)
            Text(L("Your ledger is locked", "السجل مقفل")).font(.title.bold())
            Text(L("Authenticate with Face ID, Touch ID or your device passcode.", "استخدم بصمة الوجه أو الإصبع أو رمز الجهاز.")).foregroundStyle(.secondary).multilineTextAlignment(.center)
            PrimaryButton(title: L("Unlock Finora", "فتح Finora")) { Task { await session.unlock() } }.disabled(session.authenticating)
            if session.authenticating { ProgressView() }
            if let error = session.error { Text(error).font(.footnote).foregroundColor(.red) }
        }.padding(28).frame(maxWidth: .infinity, maxHeight: .infinity).background(Palette.page)
    }
}
