import LocalAuthentication
import Foundation

protocol DeviceAuthenticating {
    func authenticate() async throws -> Bool
}
struct DeviceAuthentication: DeviceAuthenticating {
    func authenticate() async throws -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            throw error ?? NSError(domain: "Finora.Auth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Set a device passcode before enabling app lock."])
        }
        return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your Finora ledger")
    }
}
