import UIKit

final class HomeViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let viewModel = HomeViewModel()

    // MARK: - Labels

    private let totalRidesLabel = UILabel()
    private let totalDistanceLabel = UILabel()
    private let monthlyRidesLabel = UILabel()
    private let monthlyDistanceLabel = UILabel()

    private let nextServiceValueLabel = UILabel()
    private let nextServiceTitleDynamicLabel = UILabel()
    private let nextServiceIconCircle = UIView()
    private let nextServiceIconView = UIImageView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        setLeftNavTitle("Home")

        setupLayout()
        buildUI()
        updateUI()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateUI),
            name: .rideDataUpdated,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 28

        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    // MARK: - Build UI

    private func buildUI() {
        contentStack.addArrangedSubview(makeHeader())
        contentStack.addArrangedSubview(makeStatsGrid())
        contentStack.addArrangedSubview(makeSectionTitle("Быстрые действия"))

        contentStack.addArrangedSubview(makeAction(
            title: "Начать поездку",
            subtitle: "Запустить отслеживание маршрута",
            icon: "location.fill",
            color: Theme.brandOrange,
            action: { [weak self] in
                self?.tabBarController?.selectedIndex = 1
            }
        ))

        contentStack.addArrangedSubview(makeAction(
            title: "Спланировать маршрут",
            subtitle: "Создать новое путешествие",
            icon: "mappin.circle.fill",
            color: .systemYellow,
            action: { [weak self] in
                let vc = AddRouteViewController()
                self?.present(vc, animated: true)
            }
        ))

        contentStack.addArrangedSubview(makeAction(
            title: "Записать ТО",
            subtitle: "Добавить новое сервисное событие",
            icon: "wrench.fill",
            color: .systemGray,
            action: { [weak self] in
                let vc = AddMaintenanceItemViewController()
                let nav = UINavigationController(rootViewController: vc)
                nav.modalPresentationStyle = .pageSheet
                self?.present(nav, animated: true)
            }
        ))
    }

    // MARK: - Header

    private func makeHeader() -> UIView {
        let container = UIView()

        let title = UILabel()
        title.text = "MotoRide"
        title.textColor = .white
        title.font = UIFont.systemFont(ofSize: 34, weight: .bold)

        let subtitle = UILabel()
        subtitle.text = "Добро пожаловать, Райдер"
        subtitle.textColor = UIColor.white.withAlphaComponent(0.6)
        subtitle.font = UIFont.systemFont(ofSize: 16)

        let stack = UIStackView(arrangedSubviews: [title, subtitle])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        return container
    }

    // MARK: - Stats Grid

    private func makeStatsGrid() -> UIView {

        let vertical = UIStackView()
        vertical.axis = .vertical
        vertical.spacing = 16

        let row1 = UIStackView()
        row1.axis = .horizontal
        row1.spacing = 16
        row1.distribution = .fillEqually

        let row2 = UIStackView()
        row2.axis = .horizontal
        row2.spacing = 16
        row2.distribution = .fillEqually

        row1.addArrangedSubview(makeStatCard(
            title: "Всего поездок",
            valueLabel: totalRidesLabel,
            subtitleLabel: makeSecondaryLabel("+ в этом месяце"),
            icon: "chart.line.uptrend.xyaxis"
        ))

        row1.addArrangedSubview(makeStatCard(
            title: "Общий пробег",
            valueLabel: totalDistanceLabel,
            subtitleLabel: makeSecondaryLabel("км"),
            icon: "location"
        ))

        row2.addArrangedSubview(makeStatCard(
            title: "В этом месяце",
            valueLabel: monthlyRidesLabel,
            subtitleLabel: monthlyDistanceLabel,
            icon: "calendar"
        ))

        row2.addArrangedSubview(makeNextServiceCard())

        vertical.addArrangedSubview(row1)
        vertical.addArrangedSubview(row2)

        return vertical
    }

    // MARK: - Stat Card

    private func makeStatCard(title: String,
                              valueLabel: UILabel,
                              subtitleLabel: UILabel,
                              icon: String,
                              highlight: Bool = false) -> UIView {

        let container = baseCard()

        let circle = UIView()
        circle.translatesAutoresizingMaskIntoConstraints = false
        circle.backgroundColor = highlight
            ? Theme.brandOrange.withAlphaComponent(0.15)
            : UIColor.white.withAlphaComponent(0.07)

        NSLayoutConstraint.activate([
            circle.widthAnchor.constraint(equalToConstant: 42),
            circle.heightAnchor.constraint(equalToConstant: 42)
        ])

        circle.layer.cornerRadius = 21

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = highlight ? Theme.brandOrange : .systemGray2
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        circle.addSubview(iconView)

        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 18),
            iconView.heightAnchor.constraint(equalToConstant: 18)
        ])

        let titleLabel = makeSecondaryLabel(title)

        valueLabel.textColor = .white
        valueLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)

        let stack = UIStackView(arrangedSubviews: [
            circle,
            titleLabel,
            valueLabel,
            subtitleLabel
        ])

        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            container.heightAnchor.constraint(equalToConstant: 160)
        ])

        addTapAnimation(to: container)

        return container
    }

    private func makeNextServiceCard() -> UIView {
        let container = baseCard()

        nextServiceIconCircle.translatesAutoresizingMaskIntoConstraints = false
        nextServiceIconCircle.layer.cornerRadius = 21
        nextServiceIconCircle.backgroundColor = Theme.brandOrange.withAlphaComponent(0.15)

        NSLayoutConstraint.activate([
            nextServiceIconCircle.widthAnchor.constraint(equalToConstant: 42),
            nextServiceIconCircle.heightAnchor.constraint(equalToConstant: 42)
        ])

        nextServiceIconView.image = UIImage(systemName: "wrench")
        nextServiceIconView.translatesAutoresizingMaskIntoConstraints = false
        nextServiceIconView.tintColor = Theme.brandOrange
        nextServiceIconView.contentMode = .scaleAspectFit

        nextServiceIconCircle.addSubview(nextServiceIconView)

        NSLayoutConstraint.activate([
            nextServiceIconView.centerXAnchor.constraint(equalTo: nextServiceIconCircle.centerXAnchor),
            nextServiceIconView.centerYAnchor.constraint(equalTo: nextServiceIconCircle.centerYAnchor),
            nextServiceIconView.widthAnchor.constraint(equalToConstant: 18),
            nextServiceIconView.heightAnchor.constraint(equalToConstant: 18)
        ])

        let sectionLabel = makeSecondaryLabel("След. ТО")

        nextServiceValueLabel.textColor = .white
        nextServiceValueLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)

        nextServiceTitleDynamicLabel.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
        nextServiceTitleDynamicLabel.numberOfLines = 2

        let stack = UIStackView(arrangedSubviews: [
            nextServiceIconCircle,
            sectionLabel,
            nextServiceValueLabel,
            nextServiceTitleDynamicLabel
        ])

        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            container.heightAnchor.constraint(equalToConstant: 160)
        ])

        addTapAnimation(to: container, action: { [weak self] in
            self?.tabBarController?.selectedIndex = 3
        })

        return container
    }

    // MARK: - Action Block

    private func makeAction(title: String,
                            subtitle: String,
                            icon: String,
                            color: UIColor,
                            action: (() -> Void)? = nil) -> UIView {

        let container = baseCard()

        let circle = UIView()
        circle.translatesAutoresizingMaskIntoConstraints = false
        circle.backgroundColor = UIColor.white.withAlphaComponent(0.07)

        NSLayoutConstraint.activate([
            circle.widthAnchor.constraint(equalToConstant: 42),
            circle.heightAnchor.constraint(equalToConstant: 42)
        ])

        circle.layer.cornerRadius = 21

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = color
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false

        circle.addSubview(iconView)

        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 18),
            iconView.heightAnchor.constraint(equalToConstant: 18)
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)

        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        subtitleLabel.font = UIFont.systemFont(ofSize: 14)

        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrow.tintColor = UIColor.white.withAlphaComponent(0.4)
        arrow.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            arrow.widthAnchor.constraint(equalToConstant: 10),
            arrow.heightAnchor.constraint(equalToConstant: 16)
        ])

        let spacer = UIView()

        let horizontal = UIStackView(arrangedSubviews: [
            circle,
            textStack,
            spacer,
            arrow
        ])

        horizontal.axis = .horizontal
        horizontal.alignment = .center
        horizontal.spacing = 16
        horizontal.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(horizontal)

        NSLayoutConstraint.activate([
            horizontal.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            horizontal.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            horizontal.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            horizontal.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -18),
            container.heightAnchor.constraint(equalToConstant: 90)
        ])

        addTapAnimation(to: container, action: action)

        return container
    }

    // MARK: - Update UI

    @objc private func updateUI() {
        totalRidesLabel.text = viewModel.totalRidesText
        totalDistanceLabel.text = viewModel.totalDistanceText
        monthlyRidesLabel.text = viewModel.monthlyRidesText
        monthlyDistanceLabel.text = viewModel.monthlyDistanceText

        let accentColor = viewModel.nextServiceAccentColor

        nextServiceValueLabel.text = viewModel.nextServiceValueText
        nextServiceTitleDynamicLabel.text = viewModel.nextServiceTitleText
        nextServiceTitleDynamicLabel.textColor = accentColor

        nextServiceIconView.tintColor = accentColor
        nextServiceIconCircle.backgroundColor = accentColor.withAlphaComponent(0.15)
    }

    // MARK: - Helpers

    private func baseCard() -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        view.layer.cornerRadius = 20
        return view
    }

    private func makeSecondaryLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.white.withAlphaComponent(0.6)
        label.font = UIFont.systemFont(ofSize: 13)
        return label
    }

    private func makeSectionTitle(_ text: String) -> UIView {
        let label = UILabel()
        label.text = text
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        return label
    }

    private func addTapAnimation(to view: UIView, action: (() -> Void)? = nil) {
        let tap = ActionTapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.actionHandler = action
        view.addGestureRecognizer(tap)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view else { return }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()

        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                view.transform = .identity
            }
        }

        if let tap = gesture as? ActionTapGestureRecognizer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                tap.actionHandler?()
            }
        }
    }
}

// MARK: - Gesture helper

final class ActionTapGestureRecognizer: UITapGestureRecognizer {
    var actionHandler: (() -> Void)?
}
