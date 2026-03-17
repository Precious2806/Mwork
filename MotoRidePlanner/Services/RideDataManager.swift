import Foundation

final class RideDataManager {

    static let shared = RideDataManager()

    private let rideLogManager = RideLogDataManager.shared
    private let motorcycleManager = MotorcycleProfileDataManager.shared

    private init() {}

    var totalRides: Int {
        rideLogManager.completedRoutes.count
    }

    var totalDistance: Double {
        (motorcycleManager.profile?.baseMileage ?? 0) + rideLogManager.totalCompletedDistance
    }

    var monthlyRides: Int {
        rideLogManager.monthlyCompletedRides
    }

    var monthlyDistance: Double {
        rideLogManager.monthlyCompletedDistance
    }

    var nextServiceInKm: Double {
        let maintenanceItems = MaintenanceDataManager.shared.items
        let upcoming = maintenanceItems
            .map { $0.dueMileage - totalDistance }
            .sorted(by: <)
            .first

        if let upcoming {
            return upcoming
        }

        let defaultInterval: Double = 3000
        let remainder = totalDistance.truncatingRemainder(dividingBy: defaultInterval)
        return defaultInterval - remainder
    }

    func notifyUpdate() {
        NotificationCenter.default.post(name: .rideDataUpdated, object: nil)
    }
}
