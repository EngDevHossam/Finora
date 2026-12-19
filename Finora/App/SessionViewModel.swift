import Foundation
import Combine

@MainActor final class SessionViewModel: ObservableObject {
    @Published var name: String = ""
    @Published private(set) var lockEnabled: Bool = false
    @Published private(set) var locked = false
    @Published private(set) var authenticating = false
    @Published var error: String?
    private let vault = Keychain()
    private let auth: DeviceAuthenticating
    init(auth: DeviceAuthenticating = DeviceAuthentication()) {
        self.auth = auth
        name = UserDefaults.standard.string(forKey: "profileName") ?? ""
        // Fail closed for an existing enabled lock if Keychain cannot be read now.
        lockEnabled = UserDefaults.standard.bool(forKey: "lockRequested")
        do {
            if let value = try vault.read("appLock") {
                lockEnabled = String(data: value, encoding: .utf8) == "enabled"
            }
        } catch { self.error = error.localizedDescription }
        locked = lockEnabled
    }
    func saveName(_ value: String) {
        name = String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
        UserDefaults.standard.set(name, forKey: "profileName")
    }
    func changeLock(_ enabled: Bool) async {
        guard !authenticating else { return }
        authenticating = true; defer { authenticating = false }
        do {
            guard try await auth.authenticate() else { return }
            try vault.set(Data((enabled ? "enabled" : "disabled").utf8), for: "appLock")
            UserDefaults.standard.set(enabled, forKey: "lockRequested")
            lockEnabled = enabled; locked = false; error = nil
        } catch { self.error = error.localizedDescription }
    }
    func relock() { if lockEnabled && !authenticating { locked = true } }
    func unlock() async {
        guard locked, !authenticating else { return }
        authenticating = true; defer { authenticating = false }
        do {
            if try await auth.authenticate() { locked = false; error = nil }
        } catch { self.error = error.localizedDescription }
    }
}
