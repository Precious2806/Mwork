import UIKit

final class RegisterPasswordViewController: UIViewController {

    var onNext: ((String, String) -> Void)?

    private let email: String

    private let passwordField = PrimaryTextField(placeholder: "Password")
    private let nextButton = PrimaryButton()

    init(email: String) {
        self.email = email
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Password"
        view.backgroundColor = Theme.brandBackground
        navigationItem.largeTitleDisplayMode = .never

        setupUI()
        validate()
    }

    private func setupUI() {
        passwordField.isSecureTextEntry = true
        passwordField.returnKeyType = .next
        passwordField.delegate = self
        passwordField.enablePasswordToggle()

        nextButton.setTitle("Next", for: .normal)
        nextButton.addTarget(self, action: #selector(didTapNext), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [passwordField, nextButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 56),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])

        passwordField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }

    @objc private func textChanged() { validate() }

    private func validate() {
        let pass = passwordField.text ?? ""
        nextButton.isEnabled = pass.count >= 6
    }

    @objc private func didTapNext() {
        onNext?(email, passwordField.text ?? "")
    }
}

extension RegisterPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if nextButton.isEnabled { didTapNext() }
        return true
    }
}
