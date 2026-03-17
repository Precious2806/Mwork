import Foundation

final class RoutesDataManager {

    static let shared = RoutesDataManager()

    private let sessionService = SessionService()
    private(set) var routes: [Route] = []

    private init() {
        loadRoutes()
    }

    private var storageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "routes_\(userId)"
    }

    func addRoute(_ route: Route) {
        routes.append(route)
        saveRoutes()
        NotificationCenter.default.post(name: .routesUpdated, object: nil)
    }

    func deleteRoute(id: UUID) {
        routes.removeAll { $0.id == id }
        saveRoutes()
        NotificationCenter.default.post(name: .routesUpdated, object: nil)
    }

    func updateRoute(_ updated: Route) {
        guard let idx = routes.firstIndex(where: { $0.id == updated.id }) else { return }
        routes[idx] = updated
        saveRoutes()
        NotificationCenter.default.post(name: .routesUpdated, object: nil)
    }

    func reloadForCurrentUser() {
        loadRoutes()
        NotificationCenter.default.post(name: .routesUpdated, object: nil)
    }

    private func saveRoutes() {
        guard let key = storageKey else { return }
        if let data = try? JSONEncoder().encode(routes) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func loadRoutes() {
        guard let key = storageKey,
              let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([Route].self, from: data)
        else {
            routes = []
            return
        }

        routes = decoded
    }
}
