import UIKit

extension UITextField {

    func enablePasswordToggle() {
        let button = UIButton(type: .system)
        button.tintColor = Theme.brandOrange.withAlphaComponent(0.9)
        button.setImage(UIImage(systemName: "eye"), for: .normal)
        button.setImage(UIImage(systemName: "eye.slash"), for: .selected)
        button.addTarget(self, action: #selector(togglePasswordView), for: .touchUpInside)

        rightView = button
        rightViewMode = .always
    }

    @objc private func togglePasswordView(_ sender: UIButton) {
        sender.isSelected.toggle()
        isSecureTextEntry.toggle()

        if let text = text {
            self.text = ""
            insertText(text)
        }
    }
}
