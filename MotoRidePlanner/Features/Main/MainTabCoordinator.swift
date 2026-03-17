import UIKit

final class MainTabCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    var onLogout: (() -> Void)?
    private(set) var rootViewController: UITabBarController = UITabBarController()

    private var rideLogNavController: UINavigationController?

    func start() {
        rootViewController.view.backgroundColor = Theme.brandBackground

        let home = makeNav(root: HomeViewController(), title: "Home", systemImage: "house", tag: 0)
        let routes = makeNav(root: RoutesViewController(), title: "Routes", systemImage: "map", tag: 1)

        let rideLogVC = RideLogViewController()
        let rideLog = makeNav(root: rideLogVC, title: "Ride Log", systemImage: "list.bullet.rectangle", tag: 2)
        self.rideLogNavController = rideLog

        let maintenance = makeNav(root: MaintenanceViewController(), title: "Service", systemImage: "wrench.and.screwdriver", tag: 3)

        let profileVC = ProfileViewController()
        profileVC.onLogoutTap = { [weak self] in self?.onLogout?() }
        let profile = makeNav(root: profileVC, title: "Profile", systemImage: "person", tag: 4)

        rootViewController.viewControllers = [home, routes, rideLog, maintenance, profile]

        updateRideLogBadge()

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(updateRideLogBadge),
                                               name: .routesUpdated,
                                               object: nil)

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(updateRideLogBadge),
                                               name: .rideDataUpdated,
                                               object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func updateRideLogBadge() {
        let count = RideLogDataManager.shared.completedRoutes.count
        rideLogNavController?.tabBarItem.badgeValue = (count > 0) ? "\(count)" : nil
    }

    private func makeNav(root: UIViewController,
                         title: String,
                         systemImage: String,
                         tag: Int) -> UINavigationController {

        root.title = title
        root.navigationItem.largeTitleDisplayMode = .never

        let nav = UINavigationController(rootViewController: root)
        nav.navigationBar.prefersLargeTitles = false
        nav.view.backgroundColor = Theme.brandBackground

        nav.tabBarItem = UITabBarItem(
            title: title,
            image: UIImage(systemName: systemImage),
            tag: tag
        )

        addBottomBorder(to: nav.navigationBar)

        return nav
    }

    private func addBottomBorder(to navBar: UINavigationBar) {
        let borderHeight: CGFloat = 0.5

        let border = UIView()
        border.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        border.translatesAutoresizingMaskIntoConstraints = false

        navBar.addSubview(border)

        NSLayoutConstraint.activate([
            border.leadingAnchor.constraint(equalTo: navBar.leadingAnchor),
            border.trailingAnchor.constraint(equalTo: navBar.trailingAnchor),
            border.bottomAnchor.constraint(equalTo: navBar.bottomAnchor),
            border.heightAnchor.constraint(equalToConstant: borderHeight)
        ])
    }
}
