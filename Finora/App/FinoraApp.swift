import SwiftUI
import FinanceCore

@main @MainActor struct FinoraApp: App {
    private let finance: FinanceViewModel?
    private let startupError: String?
    @StateObject private var session = SessionViewModel()
    @AppStorage("arabic") private var arabic = false
    @AppStorage("appearance") private var appearance = "system"
    private let testing = ProcessInfo.processInfo.arguments.contains("--ui-testing")
    init() {
        do { finance = FinanceViewModel(repository: try CoreDataLedger(inMemory: ProcessInfo.processInfo.arguments.contains("--ui-testing"))); startupError = nil }
        catch { finance = nil; startupError = error.localizedDescription }
    }
    var body: some Scene {
        WindowGroup {
            Group {
                if let finance { RootScreen(testing: testing).environmentObject(finance).environmentObject(session).id(arabic) }
                else {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle").font(.largeTitle)
                        Text("Unable to open ledger").font(.title2.bold())
                        Text(startupError ?? "Restart the app and try again.").font(.footnote)
                    }.padding(24)
                }
            }.tint(Palette.income)
                .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
                .environment(\.layoutDirection, arabic ? .rightToLeft : .leftToRight)
                .environment(\.locale, Locale(identifier: arabic ? "ar" : "en"))
        }
    }
}
@MainActor private struct RootScreen: View {
    @EnvironmentObject var finance: FinanceViewModel
    @EnvironmentObject var session: SessionViewModel
    @Environment(\.scenePhase) private var phase
    @AppStorage("onboarded") private var onboarded = false
    @State private var testFinished = false
    let testing: Bool
    var body: some View {
        Group {
            if session.locked && !testing { LockScreen() }
            else if !finance.isReady {
                VStack(spacing: 15) {
                    Text(L("Unable to read the ledger", "تعذر قراءة السجل")).font(.headline)
                    PrimaryButton(title: L("Retry", "إعادة المحاولة")) { finance.reload() }
                }.padding(24)
            } else if !(testing ? testFinished : onboarded) {
                OnboardingScreen(finished: testing ? $testFinished : $onboarded)
            } else {
                MainTabs()
            }
        }
        .onChange(of: phase) { value in if value == .background { session.relock() } }
        .overlay {
            if phase != .active && session.lockEnabled && !testing {
                ZStack { Palette.navy.ignoresSafeArea(); Image(systemName: "lock.fill").font(.largeTitle).foregroundColor(.white) }
            }
        }
        .alert(L("Finora", "Finora"), isPresented: Binding(get: { finance.error != nil }, set: { if !$0 { finance.error = nil } })) {
            Button(L("OK", "حسناً")) { finance.error = nil }
        } message: { Text(finance.error ?? "") }
    }
}
@MainActor struct MainTabs: View {
    var body: some View {
        TabView {
            NavigationStack { DashboardScreen() }.tabItem { Label(L("Overview", "نظرة عامة"), systemImage: "house.fill") }
            NavigationStack { TransactionsScreen() }.tabItem { Label(L("Activity", "المعاملات"), systemImage: "list.bullet.rectangle") }
            NavigationStack { BudgetsScreen() }.tabItem { Label(L("Budgets", "الميزانيات"), systemImage: "target") }
            NavigationStack { InsightsScreen() }.tabItem { Label(L("Insights", "التحليلات"), systemImage: "chart.bar.xaxis") }
            NavigationStack { SettingsScreen() }.tabItem { Label(L("Settings", "الإعدادات"), systemImage: "gearshape") }
        }
    }
}
