import UIKit

final class AuthCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []

    let navigationController: UINavigationController
    var onFinishAuth: (() -> Void)?

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        let vc = WelcomeViewController()
        vc.onLoginTap = { [weak self] in self?.showLogin() }
        vc.onRegisterTap = { [weak self] in self?.showRegister() }
        navigationController.setViewControllers([vc], animated: false)
    }

    private func showLogin() {
        let vc = LoginViewController()
        vc.onSuccessLogin = { [weak self] in self?.onFinishAuth?() }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showRegister() {
        showRegisterEmail()
    }

    private func showRegisterEmail() {
        let vc = RegisterEmailViewController()
        vc.onNext = { [weak self] email in
            self?.showRegisterPassword(email: email)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showRegisterPassword(email: String) {
        let vc = RegisterPasswordViewController(email: email)
        vc.onNext = { [weak self] email, password in
            self?.showRegisterConfirm(email: email, password: password)
        }
        navigationController.pushViewController(vc, animated: true)
    }

    private func showRegisterConfirm(email: String, password: String) {
        let vc = RegisterConfirmViewController(email: email, password: password)
        vc.onFinish = { [weak self] in
            self?.onFinishAuth?()
        }
        navigationController.pushViewController(vc, animated: true)
    }
}
