import Foundation
import UIKit

final class HomeViewModel {

    private let rideDataManager = RideDataManager.shared
    private let maintenanceManager = MaintenanceDataManager.shared

    var totalRidesText: String {
        "\(rideDataManager.totalRides)"
    }

    var totalDistanceText: String {
        "\(Int(rideDataManager.totalDistance)) км"
    }

    var monthlyRidesText: String {
        "\(rideDataManager.monthlyRides) поездок"
    }

    var monthlyDistanceText: String {
        "\(Int(rideDataManager.monthlyDistance)) км"
    }

    var nextServiceTitleText: String {
        mostRelevantMaintenanceItem?.title ?? "Нет активных ТО"
    }

    var nextServiceValueText: String {
        guard let remaining = mostRelevantRemainingKm else {
            return "—"
        }

        if remaining <= 0 {
            return "Пора"
        }

        return "Через \(Int(remaining)) км"
    }

    var nextServiceAccentColor: UIColor {
        guard let remaining = mostRelevantRemainingKm else {
            return Theme.brandOrange
        }

        if remaining <= 500 {
            return .systemRed
        } else if remaining <= 1500 {
            return Theme.brandOrange
        } else if remaining <= 3000 {
            return .systemYellow
        } else {
            return .systemGreen
        }
    }

    private var mostRelevantMaintenanceItem: MaintenanceItem? {
        maintenanceManager.items.min { remainingKm(for: $0) < remainingKm(for: $1) }
    }

    private var mostRelevantRemainingKm: Double? {
        guard let item = mostRelevantMaintenanceItem else { return nil }
        return remainingKm(for: item)
    }

    private func remainingKm(for item: MaintenanceItem) -> Double {
        item.dueMileage - rideDataManager.totalDistance
    }
}
