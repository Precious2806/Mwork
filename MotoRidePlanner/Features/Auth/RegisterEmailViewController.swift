import UIKit

final class RegisterEmailViewController: UIViewController {

    var onNext: ((String) -> Void)?

    private let emailField = PrimaryTextField(placeholder: "Email")
    private let nextButton = PrimaryButton()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Create Account"
        view.backgroundColor = Theme.brandBackground
        navigationItem.largeTitleDisplayMode = .never

        setupUI()
        validate()
    }

    private func setupUI() {
        emailField.keyboardType = .emailAddress
        emailField.autocapitalizationType = .none
        emailField.autocorrectionType = .no
        emailField.returnKeyType = .next
        emailField.delegate = self

        nextButton.setTitle("Next", for: .normal)
        nextButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [emailField, nextButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 56),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])

        emailField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }

    @objc private func textChanged() { validate() }

    private func validate() {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        nextButton.isEnabled = !email.isEmpty
    }

    @objc private func didTapNext() {
        let email = (emailField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        onNext?(email)
    }
}

extension RegisterEmailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if nextButton.isEnabled { didTapNext() }
        return true
    }
}
