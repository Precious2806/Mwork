import Foundation

final class MaintenanceDataManager {

    static let shared = MaintenanceDataManager()

    private let sessionService = SessionService()
    private(set) var items: [MaintenanceItem] = []

    private init() {
        load()
    }

    private var storageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "maintenance_items_\(userId)"
    }

    func add(_ item: MaintenanceItem) {
        items.insert(item, at: 0)
        save()
        notifyChanged()
    }

    func update(_ updated: MaintenanceItem) {
        guard let index = items.firstIndex(where: { $0.id == updated.id }) else { return }
        items[index] = updated
        save()
        notifyChanged()
    }

    func item(id: UUID) -> MaintenanceItem? {
        items.first(where: { $0.id == id })
    }

    func delete(id: UUID) {
        items.removeAll { $0.id == id }
        save()
        notifyChanged()
    }

    func reloadForCurrentUser() {
        load()
        notifyChanged()
    }

    private func notifyChanged() {
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    private func save() {
        guard let key = storageKey else { return }
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let key = storageKey,
              let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([MaintenanceItem].self, from: data)
        else {
            items = []
            return
        }

        items = decoded
    }
}
