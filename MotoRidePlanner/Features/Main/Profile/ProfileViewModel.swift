import Foundation

final class ProfileViewModel {

    private let sessionService = SessionService()

    var displayName: String {
        "Алекс Райдер"
    }

    var email: String {
        sessionService.currentUserId ?? "alex.rider@email.com"
    }

    var appVersion: String {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            return version
        }
        return "1.0.0"
    }

    var developerName: String {
        "MotoRide Team"
    }
}
