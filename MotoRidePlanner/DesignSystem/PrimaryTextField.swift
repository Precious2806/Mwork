import UIKit

final class PrimaryTextField: UITextField {

    private let horizontalInset: CGFloat = 14
    private let rightAccessoryInset: CGFloat = 12

    init(placeholder: String) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false

        backgroundColor = UIColor.white.withAlphaComponent(0.06)
        textColor = .white
        tintColor = Theme.brandOrange

        borderStyle = .none
        layer.cornerRadius = 12
        layer.masksToBounds = true

        font = .systemFont(ofSize: 16)

        attributedPlaceholder = NSAttributedString(
            string: placeholder ?? "",
            attributes: [
                .foregroundColor: UIColor.white.withAlphaComponent(0.35)
            ]
        )

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        adjustedTextRect(forBounds: bounds)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        adjustedTextRect(forBounds: bounds)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        adjustedTextRect(forBounds: bounds)
    }

    override func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        let viewWidth = rightView?.bounds.width ?? 0
        let viewHeight = rightView?.bounds.height ?? 0

        return CGRect(
            x: bounds.width - viewWidth - rightAccessoryInset,
            y: (bounds.height - viewHeight) / 2,
            width: viewWidth,
            height: viewHeight
        )
    }

    private func adjustedTextRect(forBounds bounds: CGRect) -> CGRect {
        let rightWidth = (rightView?.bounds.width ?? 0) + rightAccessoryInset + 8

        return CGRect(
            x: horizontalInset,
            y: 0,
            width: bounds.width - horizontalInset - rightWidth - 8,
            height: bounds.height
        )
    }
}
