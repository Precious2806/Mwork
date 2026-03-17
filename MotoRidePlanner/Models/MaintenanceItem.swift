import Foundation

struct MaintenanceItem: Codable {
    let id: UUID
    var title: String
    var note: String?
    var lastServiceMileage: Double
    var intervalKm: Double
    var createdAt: Date

    var dueMileage: Double {
        lastServiceMileage + intervalKm
    }
}
