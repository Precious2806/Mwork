import Foundation

final class SessionService {

    private let keychain = KeychainService(service: "MotoRidePlanner")
    private let sessionKey = "currentUserId"

    var currentUserId: String? {
        keychain.get(sessionKey)
    }

    var isLoggedIn: Bool {
        currentUserId != nil
    }

    func saveSession(userId: String) {
        _ = keychain.set(userId, for: sessionKey)
    }

    func clearSession() {
        _ = keychain.delete(sessionKey)
    }
}
