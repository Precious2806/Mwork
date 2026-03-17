import Foundation

struct MotorcycleProfile: Codable {
    var brand: String
    var model: String
    var year: Int
    var baseMileage: Double

    var displayName: String {
        "\(brand) \(model)"
    }
}
