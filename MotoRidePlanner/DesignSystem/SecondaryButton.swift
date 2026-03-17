import UIKit

final class SecondaryButton: UIButton {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false

        layer.cornerRadius = 14
        layer.borderWidth = 1
        layer.borderColor = Theme.brandOrange.withAlphaComponent(0.8).cgColor

        backgroundColor = .clear
        setTitleColor(Theme.brandOrange, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)

        heightAnchor.constraint(equalToConstant: 52).isActive = true
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.12) {
                self.alpha = self.isHighlighted ? 0.7 : 1.0
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
            }
        }
    }
}
