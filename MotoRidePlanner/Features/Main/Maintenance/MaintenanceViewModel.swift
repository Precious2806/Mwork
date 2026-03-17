import Foundation
import UIKit

struct MaintenanceItemPresentation {
    let id: UUID
    let title: String
    let subtitle: String
    let remainingText: String
    let accentColor: UIColor
}

final class MaintenanceViewModel {

    private let motorcycleManager = MotorcycleProfileDataManager.shared
    private let rideDataManager = RideDataManager.shared
    private let maintenanceManager = MaintenanceDataManager.shared

    var profile: MotorcycleProfile? {
        motorcycleManager.profile
    }

    var motorcycleTitleText: String {
        guard let profile else { return "Добавить мотоцикл" }
        return profile.displayName
    }

    var motorcycleSubtitleText: String {
        guard let profile else { return "Марка, модель, год и стартовый пробег" }
        return "Модель \(profile.year)"
    }

    var totalMileageText: String {
        "\(Int(rideDataManager.totalDistance)) км"
    }

    var mileageCaptionText: String {
        "общий пробег"
    }

    var maintenanceItems: [MaintenanceItemPresentation] {
        maintenanceManager.items
            .sorted { remainingKm(for: $0) < remainingKm(for: $1) }
            .map { item in
                let remaining = remainingKm(for: item)

                return MaintenanceItemPresentation(
                    id: item.id,
                    title: item.title,
                    subtitle: makeSubtitle(for: item),
                    remainingText: remainingText(for: remaining),
                    accentColor: accentColor(for: remaining)
                )
            }
    }

    func deleteItem(id: UUID) {
        maintenanceManager.delete(id: id)
    }

    private func remainingKm(for item: MaintenanceItem) -> Double {
        item.dueMileage - rideDataManager.totalDistance
    }

    private func remainingText(for remaining: Double) -> String {
        if remaining <= 0 {
            return "Пора сделать"
        }

        return "Через \(Int(remaining)) км"
    }

    private func accentColor(for remaining: Double) -> UIColor {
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

    private func makeSubtitle(for item: MaintenanceItem) -> String {
        let mileageText = "Последнее ТО на \(Int(item.lastServiceMileage)) км"

        if let note = item.note, !note.isEmpty {
            return "\(mileageText) • \(note)"
        }

        return mileageText
    }
}
