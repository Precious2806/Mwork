import UIKit

final class LoginViewController: UIViewController {

    var onSuccessLogin: (() -> Void)?

    private let emailField = PrimaryTextField(placeholder: "Email")
    private let passwordField = PrimaryTextField(placeholder: "Password")

    private let forgotButton = UIButton(type: .system)
    private let loginButton = PrimaryButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Sign In"
        view.backgroundColor = Theme.brandBackground

        setupUI()
        setupActions()
        validate()
    }

    private func setupUI() {
        // Email
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none
        emailField.autocorrectionType = .no
        emailField.returnKeyType = .next
        emailField.delegate = self

        // Password
        passwordField.isSecureTextEntry = true
        passwordField.returnKeyType = .done
        passwordField.delegate = self
        passwordField.enablePasswordToggle() // 👁️ показать/скрыть

        // Forgot password button
        forgotButton.setTitle("Forgot password?", for: .normal)
        forgotButton.setTitleColor(Theme.brandOrange.withAlphaComponent(0.9), for: .normal)
        forgotButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        forgotButton.contentHorizontalAlignment = .leading
        forgotButton.translatesAutoresizingMaskIntoConstraints = false

        // Login button
        loginButton.setTitle("Sign In", for: .normal)

        let stack = UIStackView(arrangedSubviews: [
            emailField,
            passwordField,
            forgotButton,
            loginButton
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            // чуть ниже, чем раньше
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 56),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])

        emailField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        passwordField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(didTapLogin), for: .touchUpInside)
        forgotButton.addTarget(self, action: #selector(didTapForgot), for: .touchUpInside)
    }

    @objc private func textChanged() {
        validate()
    }

    private func validate() {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = passwordField.text ?? ""

        // пока простая валидация
        loginButton.isEnabled = !email.isEmpty && password.count >= 4
    }

    @objc private func didTapLogin() {
        // пока mock
        onSuccessLogin?()
    }

    @objc private func didTapForgot() {
        let alert = UIAlertController(
            title: "Not implemented yet",
            message: "Password recovery will be added later.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension LoginViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === emailField {
            passwordField.becomeFirstResponder()
            return true
        }

        if textField === passwordField {
            textField.resignFirstResponder()
            if loginButton.isEnabled {
                didTapLogin()
            }
            return true
        }

        return true
    }
}
