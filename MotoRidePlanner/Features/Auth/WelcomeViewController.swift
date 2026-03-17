import UIKit

final class WelcomeViewController: UIViewController {

    var onLoginTap: (() -> Void)?
    var onRegisterTap: (() -> Void)?

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "MotoRide Planner"
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        label.textAlignment = .left
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let loginButton = PrimaryButton()
    private let registerButton = SecondaryButton()

    private let buttonStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.brandBackground
        navigationItem.title = ""

        setupUI()

        // начальные состояния для анимации
        titleLabel.alpha = 0
        buttonStack.alpha = 0
        titleLabel.transform = CGAffineTransform(translationX: 0, y: 10)
        buttonStack.transform = CGAffineTransform(translationX: 0, y: 18)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // чтобы анимация не повторялась при возврате назад
        guard titleLabel.alpha == 0 else { return }

        UIView.animate(withDuration: 0.45,
                       delay: 0.05,
                       options: [.curveEaseOut]) {
            self.titleLabel.alpha = 1
            self.titleLabel.transform = .identity
        }

        UIView.animate(withDuration: 0.45,
                       delay: 0.16,
                       options: [.curveEaseOut]) {
            self.buttonStack.alpha = 1
            self.buttonStack.transform = .identity
        }
    }

    private func setupUI() {
        loginButton.setTitle("Sign In", for: .normal)
        registerButton.setTitle("Create Account", for: .normal)

        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(didTapRegister), for: .touchUpInside)

        buttonStack.addArrangedSubview(loginButton)
        buttonStack.addArrangedSubview(registerButton)

        view.addSubview(titleLabel)
        view.addSubview(buttonStack)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            buttonStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 230),
            buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    @objc private func didTapLogin() {
        onLoginTap?()
    }

    @objc private func didTapRegister() {
        onRegisterTap?()
    }
}
