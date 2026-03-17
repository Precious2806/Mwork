import Foundation
import YandexMapsMobile

final class YandexGeocoderService {

    static let shared = YandexGeocoderService()

    private let searchManager: YMKSearchManager
    private var searchSession: YMKSearchSession?

    private init() {
        searchManager = YMKSearchFactory.instance().createSearchManager(with: .online)
    }

    func geocode(
        address: String,
        completion: @escaping (YMKPoint?) -> Void
    ) {
        let options = YMKSearchOptions()

        searchSession = searchManager.submit(
            withText: address,
            geometry: YMKGeometry(point: YMKPoint(latitude: 0, longitude: 0)),
            searchOptions: options
        ) { response, error in

            if let item = response?.collection.children.first,
               let point = item.obj?.geometry.first?.point {
                completion(point)
                return
            }

            completion(nil)
        }
    }

    func reverseGeocode(
        point: YMKPoint,
        completion: @escaping (String?) -> Void
    ) {
        let options = YMKSearchOptions()

        searchSession = searchManager.submit(
            with: point,
            zoom: nil,
            searchOptions: options
        ) { response, error in

            guard let item = response?.collection.children.first else {
                completion(nil)
                return
            }

            let name = item.obj?.name?.trimmingCharacters(in: .whitespacesAndNewlines)

            if let name, !name.isEmpty {
                completion(name)
                return
            }

            completion(nil)
        }
    }
}
