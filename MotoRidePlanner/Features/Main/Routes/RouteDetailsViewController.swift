import UIKit
import YandexMapsMobile

final class RouteDetailsViewController: UIViewController {

    private let route: Route

    private var mapView: YMKMapView!
    private var drivingRouter: YMKDrivingRouter?
    private var drivingSession: YMKDrivingSession?

    private let distanceLabel = UILabel()
    private let timeLabel = UILabel()

    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.black.withAlphaComponent(0.28)
        button.layer.cornerRadius = 20
        return button
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textColor = UIColor.black.withAlphaComponent(0.88)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.black.withAlphaComponent(0.68)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    init(route: Route) {
        self.route = route
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var prefersStatusBarHidden: Bool {
        true
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.brandBackground

        setupMap()
        setupRouter()
        setupUI()
        requestRoute()
    }

    private func setupMap() {
        mapView = YMKMapView(frame: .zero)
        mapView.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupRouter() {
        drivingRouter = YMKDirectionsFactory.instance().createDrivingRouter(withType: .online)
    }

    private func setupUI() {
        titleLabel.text = route.name
        subtitleLabel.text = "\(route.startLocation) → \(route.endLocation)"

        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

        view.addSubview(mapView)
        view.addSubview(closeButton)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)

        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.52),

            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            closeButton.widthAnchor.constraint(equalToConstant: 40),
            closeButton.heightAnchor.constraint(equalToConstant: 40),

            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -16),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -8),

            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            subtitleLabel.bottomAnchor.constraint(equalTo: mapView.bottomAnchor, constant: -24)
        ])

        distanceLabel.textColor = .white
        distanceLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        distanceLabel.text = route.distance > 0 ? "Дистанция: \(Int(route.distance)) км" : "Дистанция: —"

        timeLabel.textColor = .white
        timeLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        timeLabel.text = route.estimatedTime > 0 ? "Время: \(formatTime(route.estimatedTime))" : "Время: —"

        let difficultyTitleLabel = UILabel()
        difficultyTitleLabel.text = "Сложность"
        difficultyTitleLabel.font = .systemFont(ofSize: 13, weight: .medium)
        difficultyTitleLabel.textColor = UIColor.white.withAlphaComponent(0.55)

        let difficultyValueLabel = UILabel()
        difficultyValueLabel.text = route.difficulty.rawValue
        difficultyValueLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        difficultyValueLabel.textColor = route.difficulty.uiColor

        let difficultyStack = UIStackView(arrangedSubviews: [difficultyTitleLabel, difficultyValueLabel])
        difficultyStack.axis = .vertical
        difficultyStack.spacing = 6

        let statsCard = makeCard(with: [
            distanceLabel,
            timeLabel,
            difficultyStack
        ])
        statsCard.translatesAutoresizingMaskIntoConstraints = false

        let openInMapsButton = UIButton(type: .system)
        openInMapsButton.translatesAutoresizingMaskIntoConstraints = false
        openInMapsButton.setTitle("Открыть в Яндекс.Картах", for: .normal)
        openInMapsButton.setTitleColor(.white, for: .normal)
        openInMapsButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        openInMapsButton.backgroundColor = Theme.brandOrange
        openInMapsButton.layer.cornerRadius = 16
        openInMapsButton.addTarget(self, action: #selector(openInYandexMaps), for: .touchUpInside)

        let bottomContainer = UIView()
        bottomContainer.translatesAutoresizingMaskIntoConstraints = false
        bottomContainer.backgroundColor = Theme.brandBackground
        bottomContainer.layer.cornerRadius = 28
        bottomContainer.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        bottomContainer.clipsToBounds = true

        view.addSubview(bottomContainer)
        bottomContainer.addSubview(statsCard)
        bottomContainer.addSubview(openInMapsButton)

        NSLayoutConstraint.activate([
            bottomContainer.topAnchor.constraint(equalTo: mapView.bottomAnchor, constant: -24),
            bottomContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            statsCard.topAnchor.constraint(equalTo: bottomContainer.topAnchor, constant: 28),
            statsCard.leadingAnchor.constraint(equalTo: bottomContainer.leadingAnchor, constant: 20),
            statsCard.trailingAnchor.constraint(equalTo: bottomContainer.trailingAnchor, constant: -20),

            openInMapsButton.topAnchor.constraint(equalTo: statsCard.bottomAnchor, constant: 20),
            openInMapsButton.leadingAnchor.constraint(equalTo: bottomContainer.leadingAnchor, constant: 20),
            openInMapsButton.trailingAnchor.constraint(equalTo: bottomContainer.trailingAnchor, constant: -20),
            openInMapsButton.heightAnchor.constraint(equalToConstant: 54),
            openInMapsButton.bottomAnchor.constraint(lessThanOrEqualTo: bottomContainer.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }

    private func makeCard(with views: [UIView]) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        card.layer.cornerRadius = 20
        card.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])

        return card
    }

    private func requestRoute() {
        guard let router = drivingRouter else { return }

        let startPoint = YMKRequestPoint(
            point: YMKPoint(
                latitude: route.startLatitude,
                longitude: route.startLongitude
            ),
            type: YMKRequestPointType.waypoint,
            pointContext: nil,
            drivingArrivalPointId: nil
        )

        let endPoint = YMKRequestPoint(
            point: YMKPoint(
                latitude: route.endLatitude,
                longitude: route.endLongitude
            ),
            type: YMKRequestPointType.waypoint,
            pointContext: nil,
            drivingArrivalPointId: nil
        )

        let options = YMKDrivingOptions(
            initialAzimuth: nil,
            routesCount: 1,
            avoidTolls: nil,
            avoidUnpaved: nil,
            avoidPoorConditions: nil,
            departureTime: nil,
            annotationLanguage: nil
        )

        drivingSession = router.requestRoutes(
            with: [startPoint, endPoint],
            drivingOptions: options,
            vehicleOptions: YMKDrivingVehicleOptions(),
            routeHandler: { [weak self] (routes: [YMKDrivingRoute]?, error: Error?) in
                guard let self = self,
                      let firstRoute = routes?.first else { return }

                let distanceMeters = firstRoute.metadata.weight.distance.value
                let timeSeconds = firstRoute.metadata.weight.time.value
                let distanceKm = distanceMeters / 1000.0

                DispatchQueue.main.async {
                    self.distanceLabel.text = "Дистанция: \(Int(distanceKm)) км"
                    self.timeLabel.text = "Время: \(self.formatTime(timeSeconds))"
                    self.drawRoute(firstRoute)
                }

                var updatedRoute = self.route
                updatedRoute.distance = distanceKm
                updatedRoute.estimatedTime = timeSeconds

                RoutesDataManager.shared.updateRoute(updatedRoute)
                RideLogDataManager.shared.updateCompleted(updatedRoute)
            }
        )
    }

    private func drawRoute(_ route: YMKDrivingRoute) {
        let mapObjects = mapView.mapWindow.map.mapObjects
        mapObjects.clear()

        _ = mapObjects.addPolyline(with: route.geometry)

        moveCameraToRoute(route.geometry)
    }

    private func moveCameraToRoute(_ geometry: YMKPolyline) {
        let points = geometry.points
        guard !points.isEmpty else { return }

        var minLat = points[0].latitude
        var maxLat = points[0].latitude
        var minLon = points[0].longitude
        var maxLon = points[0].longitude

        for point in points {
            minLat = min(minLat, point.latitude)
            maxLat = max(maxLat, point.latitude)
            minLon = min(minLon, point.longitude)
            maxLon = max(maxLon, point.longitude)
        }

        let center = YMKPoint(
            latitude: (minLat + maxLat) / 2.0,
            longitude: (minLon + maxLon) / 2.0
        )

        mapView.mapWindow.map.move(
            with: YMKCameraPosition(
                target: center,
                zoom: 11,
                azimuth: 0,
                tilt: 0
            ),
            animation: YMKAnimation(type: .smooth, duration: 0.35)
        )
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    @objc private func openInYandexMaps() {
        let urlString = "yandexmaps://maps.yandex.ru/?rtext=\(route.startLatitude),\(route.startLongitude)~\(route.endLatitude),\(route.endLongitude)&rtt=auto"

        guard
            let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let url = URL(string: encoded)
        else { return }

        UIApplication.shared.open(url)
    }

    private func formatTime(_ seconds: Double) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        return "\(hours)ч \(minutes)м"
    }
}
