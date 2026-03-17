import UIKit

final class RegisterConfirmViewController: UIViewController {

    var onFinish: (() -> Void)?

    private let email: String
    private let password: String

    private let confirmField = PrimaryTextField(placeholder: "Confirm password")
    private let finishButton = PrimaryButton()

    init(email: String, password: String) {
        self.email = email
        self.password = password
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Confirm"
        view.backgroundColor = Theme.brandBackground
        navigationItem.largeTitleDisplayMode = .never

        setupUI()
        validate()
    }

    private func setupUI() {
        confirmField.isSecureTextEntry = true
        confirmField.returnKeyType = .done
        confirmField.delegate = self
        confirmField.enablePasswordToggle()

        finishButton.setTitle("Create Account", for: .normal)
        finishButton.addTarget(self, action: #selector(didTapFinish), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [confirmField, finishButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 56),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])

        confirmField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
    }

    @objc private func textChanged() { validate() }

    private func validate() {
        finishButton.isEnabled = (confirmField.text ?? "") == password && password.count >= 6
    }

    @objc private func didTapFinish() {
        onFinish?()
    }
}

extension RegisterConfirmViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if finishButton.isEnabled { didTapFinish() }
        return true
    }
}
