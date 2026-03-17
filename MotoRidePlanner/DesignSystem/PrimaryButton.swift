import UIKit

final class PrimaryButton: UIButton {

    override var isEnabled: Bool {
        didSet { updateAppearance() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        // внешний вид
        layer.cornerRadius = 14
        layer.masksToBounds = true

        titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        setTitleColor(.white, for: .normal)

        // высота кнопки через constraint
        heightAnchor.constraint(equalToConstant: 52).isActive = true

        // начальное состояние
        updateAppearance()
    }

    private func updateAppearance() {
        if isEnabled {
            backgroundColor = Theme.brandOrange
            alpha = 1.0
        } else {
            backgroundColor = Theme.brandOrange
            alpha = 0.45
        }
    }

    // эффект нажатия
    override var isHighlighted: Bool {
        didSet {
            guard isEnabled else { return }
            UIView.animate(withDuration: 0.12) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
                self.alpha = self.isHighlighted ? 0.85 : 1.0
            }
        }
    }
}
