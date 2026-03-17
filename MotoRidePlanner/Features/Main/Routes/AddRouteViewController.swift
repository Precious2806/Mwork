import UIKit
import CoreLocation
import YandexMapsMobile

final class AddRouteViewController: UIViewController {

    private let viewModel = RoutesViewModel()

    private let nameField = PrimaryTextField(placeholder: "Название маршрута")
    private let startField = PrimaryTextField(placeholder: "Точка старта")
    private let endField = PrimaryTextField(placeholder: "Точка финиша")

    private let difficultySegment: UISegmentedControl = {
        let control = UISegmentedControl(items: RouteDifficulty.allCases.map { $0.rawValue })
        control.selectedSegmentIndex = 0
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()

    private let saveButton: PrimaryButton = {
        let button = PrimaryButton()
        button.setTitle("Сохранить маршрут", for: .normal)
        return button
    }()

    private let loader: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .medium)
        v.hidesWhenStopped = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let locationManager = CLLocationManager()
    private var isResolvingCurrentLocation = false
    private var shouldResolveCurrentLocationAfterPermission = false

    private let currentLocationButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: "location.fill"), for: .normal)
        button.tintColor = Theme.brandOrange
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.brandBackground
        title = "Новый маршрут"

        setupLocationManager()
        setupUI()
        setupStartLocationButton()
        updateDifficultyColors()
    }

    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    private func setupUI() {
        difficultySegment.addTarget(self, action: #selector(difficultyChanged), for: .valueChanged)
        saveButton.addTarget(self, action: #selector(saveRoute), for: .touchUpInside)
        currentLocationButton.addTarget(self, action: #selector(useCurrentLocationTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            nameField,
            startField,
            endField,
            difficultySegment,
            saveButton
        ])

        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        view.addSubview(loader)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            loader.centerXAnchor.constraint(equalTo: saveButton.centerXAnchor),
            loader.centerYAnchor.constraint(equalTo: saveButton.centerYAnchor)
        ])
    }

    private func setupStartLocationButton() {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 48))
        container.backgroundColor = .clear
        container.isUserInteractionEnabled = true

        container.addSubview(currentLocationButton)

        NSLayoutConstraint.activate([
            currentLocationButton.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            currentLocationButton.centerYAnchor.constraint(equalTo: container.centerYAnchor),
            currentLocationButton.widthAnchor.constraint(equalToConstant: 20),
            currentLocationButton.heightAnchor.constraint(equalToConstant: 20)
        ])

        startField.rightView = container
        startField.rightViewMode = .always
        startField.clearButtonMode = .whileEditing
    }

    @objc private func difficultyChanged() {
        updateDifficultyColors()
    }

    private func updateDifficultyColors() {
        let difficulty = RouteDifficulty.allCases[difficultySegment.selectedSegmentIndex]
        difficultySegment.selectedSegmentTintColor = colorForDifficulty(difficulty)

        difficultySegment.setTitleTextAttributes([
            .foregroundColor: UIColor.white.withAlphaComponent(0.55)
        ], for: .normal)

        difficultySegment.setTitleTextAttributes([
            .foregroundColor: UIColor.black
        ], for: .selected)
    }

    private func colorForDifficulty(_ difficulty: RouteDifficulty) -> UIColor {
        switch difficulty {
        case .easy: return UIColor.systemGreen.withAlphaComponent(0.85)
        case .medium: return UIColor.systemYellow.withAlphaComponent(0.9)
        case .hard: return UIColor.systemRed.withAlphaComponent(0.85)
        }
    }

    @objc private func useCurrentLocationTapped() {
        guard !isResolvingCurrentLocation else { return }

        let status = locationManager.authorizationStatus

        switch status {
        case .notDetermined:
            shouldResolveCurrentLocationAfterPermission = true
            locationManager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            shouldResolveCurrentLocationAfterPermission = false
            requestCurrentLocation()

        case .denied, .restricted:
            shouldResolveCurrentLocationAfterPermission = false
            showLocationAccessAlert()

        @unknown default:
            shouldResolveCurrentLocationAfterPermission = false
            showSimpleAlert(
                title: "Ошибка геолокации",
                message: "Не удалось определить статус доступа к геопозиции."
            )
        }
    }

    private func requestCurrentLocation() {
        guard !isResolvingCurrentLocation else { return }

        isResolvingCurrentLocation = true
        currentLocationButton.isEnabled = false
        currentLocationButton.alpha = 0.5

        locationManager.requestLocation()
    }

    @objc private func saveRoute() {
        guard
            let name = nameField.text, !name.isEmpty,
            let start = startField.text, !start.isEmpty,
            let end = endField.text, !end.isEmpty
        else { return }

        setLoading(true)

        let difficulty = RouteDifficulty.allCases[difficultySegment.selectedSegmentIndex]

        viewModel.addRoute(
            name: name,
            start: start,
            end: end,
            distance: 0,
            time: 0,
            difficulty: difficulty
        ) { [weak self] success in
            guard let self else { return }

            self.setLoading(false)

            if success {
                self.dismiss(animated: true)
            } else {
                let alert = UIAlertController(
                    title: "Адрес не найден",
                    message: "Проверь названия старта и финиша и попробуй ещё раз.",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "Ок", style: .default))
                self.present(alert, animated: true)
            }
        }
    }

    private func setLoading(_ isLoading: Bool) {
        saveButton.isEnabled = !isLoading
        nameField.isEnabled = !isLoading
        startField.isEnabled = !isLoading
        endField.isEnabled = !isLoading
        difficultySegment.isEnabled = !isLoading
        currentLocationButton.isEnabled = !isLoading && !isResolvingCurrentLocation

        if isLoading {
            saveButton.setTitle("", for: .normal)
            loader.startAnimating()
        } else {
            saveButton.setTitle("Сохранить маршрут", for: .normal)
            loader.stopAnimating()
        }
    }

    private func finishResolvingLocation() {
        isResolvingCurrentLocation = false
        currentLocationButton.isEnabled = true
        currentLocationButton.alpha = 1.0
    }

    private func showLocationAccessAlert() {
        let alert = UIAlertController(
            title: "Нет доступа к геопозиции",
            message: "Разреши доступ к местоположению в настройках, чтобы подставлять текущую точку старта.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Ок", style: .cancel))
        alert.addAction(UIAlertAction(title: "Настройки", style: .default) { _ in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(url)
        })

        present(alert, animated: true)
    }

    private func showSimpleAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Ок", style: .default))
        present(alert, animated: true)
    }
}

extension AddRouteViewController: CLLocationManagerDelegate {

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus

        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            if shouldResolveCurrentLocationAfterPermission {
                shouldResolveCurrentLocationAfterPermission = false
                requestCurrentLocation()
            }

        case .denied, .restricted:
            let shouldShowAlert = shouldResolveCurrentLocationAfterPermission
            shouldResolveCurrentLocationAfterPermission = false
            finishResolvingLocation()

            if shouldShowAlert {
                showLocationAccessAlert()
            }

        case .notDetermined:
            break

        @unknown default:
            shouldResolveCurrentLocationAfterPermission = false
            finishResolvingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let bestLocation = locations
            .filter({ $0.horizontalAccuracy > 0 })
            .sorted(by: { $0.horizontalAccuracy < $1.horizontalAccuracy })
            .first
        else {
            finishResolvingLocation()
            showSimpleAlert(
                title: "Локация не найдена",
                message: "Не удалось получить текущее местоположение."
            )
            return
        }

        let point = YMKPoint(
            latitude: bestLocation.coordinate.latitude,
            longitude: bestLocation.coordinate.longitude
        )

        YandexGeocoderService.shared.reverseGeocode(point: point) { [weak self] address in
            DispatchQueue.main.async {
                guard let self else { return }

                self.finishResolvingLocation()

                guard let address, !address.isEmpty else {
                    self.showSimpleAlert(
                        title: "Адрес не найден",
                        message: "Не удалось определить адрес по текущей геопозиции."
                    )
                    return
                }

                self.startField.text = address
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finishResolvingLocation()

        showSimpleAlert(
            title: "Ошибка геолокации",
            message: "Не удалось получить текущее местоположение."
        )
    }
}
