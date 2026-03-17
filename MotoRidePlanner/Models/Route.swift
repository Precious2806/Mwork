import Foundation
import UIKit

enum RouteDifficulty: String, CaseIterable, Codable {
    case easy = "Легкая"
    case medium = "Средняя"
    case hard = "Сложная"

    var uiColor: UIColor {
        switch self {
        case .easy: return UIColor.systemGreen.withAlphaComponent(0.85)
        case .medium: return UIColor.systemYellow.withAlphaComponent(0.9)
        case .hard: return UIColor.systemRed.withAlphaComponent(0.85)
        }
    }
}

struct Route: Codable {
    let id: UUID
    let name: String
    
    let startLocation: String
    let endLocation: String
    
    let startLatitude: Double
    let startLongitude: Double
    
    let endLatitude: Double
    let endLongitude: Double
    
    var distance: Double          // км
    var estimatedTime: TimeInterval // сек
    
    let difficulty: RouteDifficulty
    let createdAt: Date
}
