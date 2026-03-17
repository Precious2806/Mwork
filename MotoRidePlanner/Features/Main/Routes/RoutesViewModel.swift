import Foundation
import YandexMapsMobile

final class RoutesViewModel {

    private let manager = RoutesDataManager.shared
    private let geocoder = YandexGeocoderService.shared

    var routes: [Route] {
        manager.routes
    }

    func addRoute(name: String,
                  start: String,
                  end: String,
                  distance: Double,
                  time: TimeInterval,
                  difficulty: RouteDifficulty,
                  completion: @escaping (Bool) -> Void) {

        geocoder.geocode(address: start) { [weak self] startPoint in
            guard let self else { return }
            guard let startPoint else {
                DispatchQueue.main.async { completion(false) }
                return
            }

            self.geocoder.geocode(address: end) { [weak self] endPoint in
                guard let self else { return }
                guard let endPoint else {
                    DispatchQueue.main.async { completion(false) }
                    return
                }

                let route = Route(
                    id: UUID(),
                    name: name,
                    startLocation: start,
                    endLocation: end,
                    startLatitude: startPoint.latitude,
                    startLongitude: startPoint.longitude,
                    endLatitude: endPoint.latitude,
                    endLongitude: endPoint.longitude,
                    distance: distance,
                    estimatedTime: time,
                    difficulty: difficulty,
                    createdAt: Date()
                )

                self.manager.addRoute(route)

                DispatchQueue.main.async { completion(true) }
            }
        }
    }

    func deleteRoute(id: UUID) {
        manager.deleteRoute(id: id)
    }

    func finishRoute(_ route: Route) {
        let actualRoute = manager.routes.first(where: { $0.id == route.id }) ?? route
        manager.deleteRoute(id: actualRoute.id)
        RideLogDataManager.shared.addCompleted(actualRoute)
    }
}
