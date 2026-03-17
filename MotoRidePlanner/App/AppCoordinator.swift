import UIKit

final class AppCoordinator: Coordinator {

    var childCoordinators: [Coordinator] = []

    private let window: UIWindow
    private let sessionService = SessionService()

    init(window: UIWindow) {
        self.window = window
    }

    func start() {
        window.makeKeyAndVisible()
        route()
    }

    private func route() {
        sessionService.isLoggedIn ? showMain() : showAuth()
    }

    private func setRoot(_ vc: UIViewController) {
        window.rootViewController = vc
    }

    private func showAuth() {
        childCoordinators.removeAll()

        let nav = UINavigationController()
        nav.navigationBar.prefersLargeTitles = false
        setRoot(nav)

        let auth = AuthCoordinator(navigationController: nav)

        auth.onFinishAuth = { [weak self] in
            guard let self else { return }
            self.sessionService.saveSession(userId: "mock_user")
            self.showMain()
        }

        add(auth)
        auth.start()
    }

    private func showMain() {
        childCoordinators.removeAll()

        RoutesDataManager.shared.reloadForCurrentUser()

        let main = MainTabCoordinator()

        main.onLogout = { [weak self] in
            guard let self else { return }
            self.sessionService.clearSession()
            RoutesDataManager.shared.reloadForCurrentUser()
            self.showAuth()
        }

        add(main)
        main.start()
        setRoot(main.rootViewController)
    }
}
