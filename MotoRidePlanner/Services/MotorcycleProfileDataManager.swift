import Foundation

final class MotorcycleProfileDataManager {

    static let shared = MotorcycleProfileDataManager()

    private let sessionService = SessionService()
    private(set) var profile: MotorcycleProfile?

    private init() {
        load()
    }

    private var storageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "motorcycle_profile_\(userId)"
    }

    func save(profile: MotorcycleProfile) {
        self.profile = profile
        persist()
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    func reloadForCurrentUser() {
        load()
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    private func persist() {
        guard let key = storageKey else { return }

        if let profile,
           let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    private func load() {
        guard let key = storageKey,
              let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(MotorcycleProfile.self, from: data)
        else {
            profile = nil
            return
        }

        profile = decoded
    }
}
