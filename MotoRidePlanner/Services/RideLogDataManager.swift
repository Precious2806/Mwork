import Foundation

private struct RideCompletionRecord: Codable {
    let routeId: UUID
    var distance: Double
    let completedAt: Date
}

final class RideLogDataManager {

    static let shared = RideLogDataManager()

    private let sessionService = SessionService()
    private let calendar = Calendar.current

    private(set) var completedRoutes: [Route] = []
    private(set) var totalCompletedDistance: Double = 0
    private(set) var monthlyCompletedDistance: Double = 0
    private(set) var monthlyCompletedRides: Int = 0

    private var completionRecords: [RideCompletionRecord] = []

    private init() {
        load()
    }

    private var routesStorageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "completed_routes_\(userId)"
    }

    private var distanceStorageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "completed_distance_total_\(userId)"
    }

    private var completionRecordsStorageKey: String? {
        guard let userId = sessionService.currentUserId else { return nil }
        return "completed_route_records_\(userId)"
    }

    func addCompleted(_ route: Route) {
        let completedRoute = Route(
            id: UUID(),
            name: route.name,
            startLocation: route.startLocation,
            endLocation: route.endLocation,
            startLatitude: route.startLatitude,
            startLongitude: route.startLongitude,
            endLatitude: route.endLatitude,
            endLongitude: route.endLongitude,
            distance: route.distance,
            estimatedTime: route.estimatedTime,
            difficulty: route.difficulty,
            createdAt: Date()
        )

        completedRoutes.insert(completedRoute, at: 0)

        let record = RideCompletionRecord(
            routeId: completedRoute.id,
            distance: completedRoute.distance,
            completedAt: completedRoute.createdAt
        )
        completionRecords.append(record)

        totalCompletedDistance += completedRoute.distance
        recalculateMonthlyStats()

        save()

        NotificationCenter.default.post(name: .routesUpdated, object: nil)
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    func updateCompleted(_ updated: Route) {
        guard let index = completedRoutes.firstIndex(where: { $0.id == updated.id }) else { return }

        let oldDistance = completedRoutes[index].distance
        completedRoutes[index] = updated

        if let recordIndex = completionRecords.lastIndex(where: { $0.routeId == updated.id }) {
            let delta = updated.distance - completionRecords[recordIndex].distance
            completionRecords[recordIndex].distance = updated.distance

            totalCompletedDistance += delta
            if totalCompletedDistance < 0 {
                totalCompletedDistance = 0
            }
        } else {
            totalCompletedDistance += max(0, updated.distance - oldDistance)
        }

        recalculateMonthlyStats()
        save()

        NotificationCenter.default.post(name: .routesUpdated, object: nil)
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    func delete(id: UUID) {
        guard let routeIndex = completedRoutes.firstIndex(where: { $0.id == id }) else { return }

        let removedRoute = completedRoutes.remove(at: routeIndex)

        if let recordIndex = completionRecords.lastIndex(where: { $0.routeId == id }) {
            let removedRecord = completionRecords.remove(at: recordIndex)
            totalCompletedDistance -= removedRecord.distance
        } else {
            totalCompletedDistance -= removedRoute.distance
        }

        if totalCompletedDistance < 0 {
            totalCompletedDistance = 0
        }

        recalculateMonthlyStats()
        save()

        NotificationCenter.default.post(name: .routesUpdated, object: nil)
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    func restore(_ route: Route) {
        let restoredRoute = Route(
            id: UUID(),
            name: route.name,
            startLocation: route.startLocation,
            endLocation: route.endLocation,
            startLatitude: route.startLatitude,
            startLongitude: route.startLongitude,
            endLatitude: route.endLatitude,
            endLongitude: route.endLongitude,
            distance: route.distance,
            estimatedTime: route.estimatedTime,
            difficulty: route.difficulty,
            createdAt: Date()
        )

        RoutesDataManager.shared.addRoute(restoredRoute)

        NotificationCenter.default.post(name: .routesUpdated, object: nil)
    }

    func reloadForCurrentUser() {
        load()

        NotificationCenter.default.post(name: .routesUpdated, object: nil)
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }

    private func recalculateMonthlyStats() {
        let now = Date()

        let monthlyRecords = completionRecords.filter {
            calendar.isDate($0.completedAt, equalTo: now, toGranularity: .month)
        }

        monthlyCompletedDistance = monthlyRecords.reduce(0) { $0 + $1.distance }
        monthlyCompletedRides = monthlyRecords.count
    }

    private func save() {
        if let routesKey = routesStorageKey,
           let data = try? JSONEncoder().encode(completedRoutes) {
            UserDefaults.standard.set(data, forKey: routesKey)
        }

        if let distanceKey = distanceStorageKey {
            UserDefaults.standard.set(totalCompletedDistance, forKey: distanceKey)
        }

        if let recordsKey = completionRecordsStorageKey,
           let data = try? JSONEncoder().encode(completionRecords) {
            UserDefaults.standard.set(data, forKey: recordsKey)
        }
    }

    private func load() {
        if let routesKey = routesStorageKey,
           let data = UserDefaults.standard.data(forKey: routesKey),
           let decoded = try? JSONDecoder().decode([Route].self, from: data) {
            completedRoutes = decoded
        } else {
            completedRoutes = []
        }

        if let distanceKey = distanceStorageKey {
            totalCompletedDistance = UserDefaults.standard.object(forKey: distanceKey) as? Double ?? 0
        } else {
            totalCompletedDistance = 0
        }

        if let recordsKey = completionRecordsStorageKey,
           let data = UserDefaults.standard.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([RideCompletionRecord].self, from: data) {
            completionRecords = decoded
        } else {
            completionRecords = []
        }

        recalculateMonthlyStats()
    }
}
