import UIKit

final class RouteCell: UITableViewCell {

    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {
        super.init(style: style,
                   reuseIdentifier: reuseIdentifier)

        backgroundColor = .clear
        selectionStyle = .none
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with route: Route) {

        contentView.subviews.forEach { $0.removeFromSuperview() }

        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        card.layer.cornerRadius = 20
        card.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        let title = UILabel()
        title.text = route.name
        title.textColor = .white
        title.font = UIFont.systemFont(ofSize: 18, weight: .semibold)

        let difficultyLabel = UILabel()
        difficultyLabel.text = route.difficulty.rawValue
        difficultyLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        difficultyLabel.textColor = colorForDifficulty(route.difficulty)

        let details = UILabel()
        details.text = "\(Int(route.distance)) км • \(formatTime(route.estimatedTime))"
        details.textColor = UIColor.white.withAlphaComponent(0.6)
        details.font = UIFont.systemFont(ofSize: 14)

        let stack = UIStackView(arrangedSubviews: [title, difficultyLabel, details])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
    }

    private func colorForDifficulty(_ difficulty: RouteDifficulty) -> UIColor {
        switch difficulty {
        case .easy: return .systemGreen
        case .medium: return .systemYellow
        case .hard: return .systemRed
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        return "\(hours)ч \(minutes)м"
    }
}
