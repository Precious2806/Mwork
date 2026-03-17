import UIKit

final class ProfileViewController: UIViewController {

    var onLogoutTap: (() -> Void)?

    private let viewModel = ProfileViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        setLeftNavTitle("Profile")

        setupLayout()
        buildUI()
    }

    // MARK: - Layout

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 22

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
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    // MARK: - Build UI

    private func buildUI() {
        contentStack.addArrangedSubview(makeProfileCard())

        contentStack.addArrangedSubview(makeSectionTitle("НАСТРОЙКИ"))
        contentStack.addArrangedSubview(makeSettingsBlock(rows: [
            makeRow(
                title: "Уведомления",
                icon: "bell",
                action: { [weak self] in
                    self?.openPlaceholder(title: "Уведомления", message: "У вас нет уведомлений")
                }
            ),
            makeDivider(),
            makeRow(
                title: "Конфиденциальность",
                icon: "shield",
                action: { [weak self] in
                    self?.openPlaceholder(title: "Конфиденциальность", message: "Пока тут ничего нет")
                }
            ),
            makeDivider(),
            makeRow(
                title: "Помощь и поддержка",
                icon: "questionmark.circle",
                action: { [weak self] in
                    self?.openPlaceholder(title: "Помощь и поддержка", message: "Пока тут ничего нет")
                }
            )
        ]))

        contentStack.addArrangedSubview(makeSectionTitle("О ПРИЛОЖЕНИИ"))
        contentStack.addArrangedSubview(makeAboutBlock())

        contentStack.addArrangedSubview(makeLogoutButton())
    }

    // MARK: - Blocks

    private func makeProfileCard() -> UIView {
        let container = baseCard()
        container.translatesAutoresizingMaskIntoConstraints = false

        let avatar = UIView()
        avatar.translatesAutoresizingMaskIntoConstraints = false
        avatar.backgroundColor = Theme.brandOrange
        avatar.layer.cornerRadius = 32

        let avatarIcon = UIImageView(image: UIImage(systemName: "person"))
        avatarIcon.translatesAutoresizingMaskIntoConstraints = false
        avatarIcon.tintColor = .white
        avatarIcon.contentMode = .scaleAspectFit

        avatar.addSubview(avatarIcon)

        NSLayoutConstraint.activate([
            avatar.widthAnchor.constraint(equalToConstant: 64),
            avatar.heightAnchor.constraint(equalToConstant: 64),

            avatarIcon.centerXAnchor.constraint(equalTo: avatar.centerXAnchor),
            avatarIcon.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            avatarIcon.widthAnchor.constraint(equalToConstant: 24),
            avatarIcon.heightAnchor.constraint(equalToConstant: 24)
        ])

        let nameLabel = UILabel()
        nameLabel.text = viewModel.displayName
        nameLabel.textColor = .white
        nameLabel.font = .systemFont(ofSize: 19, weight: .semibold)

        let emailLabel = UILabel()
        emailLabel.text = viewModel.email
        emailLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        emailLabel.font = .systemFont(ofSize: 15)
        emailLabel.numberOfLines = 1

        let textStack = UIStackView(arrangedSubviews: [nameLabel, emailLabel])
        textStack.axis = .vertical
        textStack.spacing = 6

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = UIColor.white.withAlphaComponent(0.4)
        chevron.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            chevron.widthAnchor.constraint(equalToConstant: 10),
            chevron.heightAnchor.constraint(equalToConstant: 16)
        ])

        let spacer = UIView()

        let row = UIStackView(arrangedSubviews: [avatar, textStack, spacer, chevron])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 16
        row.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            row.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -18),
            container.heightAnchor.constraint(equalToConstant: 128)
        ])

        addTapAnimation(to: container) { [weak self] in
            self?.openProfileDetails()
        }

        return container
    }

    private func makeSettingsBlock(rows: [UIView]) -> UIView {
        let container = baseCard()

        let stack = UIStackView(arrangedSubviews: rows)
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6)
        ])

        return container
    }

    private func makeAboutBlock() -> UIView {
        let container = baseCard()

        let versionRow = makeStaticRow(
            title: "Версия приложения",
            icon: "info.circle",
            value: viewModel.appVersion
        )

        let developerRow = makeStaticRow(
            title: "Разработчик",
            icon: "person",
            value: viewModel.developerName
        )

        let termsRow = makeRow(
            title: "Условия использования",
            icon: "info.circle",
            action: { [weak self] in
                self?.openPlaceholder(title: "Условия использования", message: "Пока тут ничего нет")
            }
        )

        let stack = UIStackView(arrangedSubviews: [
            versionRow,
            makeDivider(),
            developerRow,
            makeDivider(),
            termsRow
        ])

        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6)
        ])

        return container
    }

    private func makeLogoutButton() -> UIView {
        let container = baseCard()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 68).isActive = true

        let icon = UIImageView(image: UIImage(systemName: "rectangle.portrait.and.arrow.right"))
        icon.tintColor = .systemRed
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.contentMode = .scaleAspectFit

        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 20),
            icon.heightAnchor.constraint(equalToConstant: 20)
        ])

        let label = UILabel()
        label.text = "Выйти"
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 18, weight: .medium)

        let row = UIStackView(arrangedSubviews: [icon, label])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(row)

        NSLayoutConstraint.activate([
            row.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            row.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])

        addTapAnimation(to: container) { [weak self] in
            self?.didTapLogout()
        }

        return container
    }

    // MARK: - Rows

    private func makeRow(title: String,
                         icon: String,
                         action: (() -> Void)? = nil) -> UIView {

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 62).isActive = true

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = UIColor.white.withAlphaComponent(0.6)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22)
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 17, weight: .regular)

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = UIColor.white.withAlphaComponent(0.4)
        chevron.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            chevron.widthAnchor.constraint(equalToConstant: 10),
            chevron.heightAnchor.constraint(equalToConstant: 16)
        ])

        let spacer = UIView()

        let row = UIStackView(arrangedSubviews: [iconView, titleLabel, spacer, chevron])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 14
        row.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            row.topAnchor.constraint(equalTo: container.topAnchor),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        if let action {
            addTapAnimation(to: container, action: action)
        }

        return container
    }

    private func makeStaticRow(title: String,
                               icon: String,
                               value: String) -> UIView {

        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.heightAnchor.constraint(equalToConstant: 62).isActive = true

        let iconView = UIImageView(image: UIImage(systemName: icon))
        iconView.tintColor = UIColor.white.withAlphaComponent(0.6)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.contentMode = .scaleAspectFit

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22)
        ])

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 17, weight: .regular)

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.textColor = UIColor.white.withAlphaComponent(0.55)
        valueLabel.font = .systemFont(ofSize: 17, weight: .regular)
        valueLabel.textAlignment = .right

        let spacer = UIView()

        let row = UIStackView(arrangedSubviews: [iconView, titleLabel, spacer, valueLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 14
        row.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
            row.topAnchor.constraint(equalTo: container.topAnchor),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        return container
    }

    // MARK: - Helpers

    private func baseCard() -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        view.layer.cornerRadius = 22
        return view
    }

    private func makeDivider() -> UIView {
        let divider = UIView()
        divider.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return divider
    }

    private func makeSectionTitle(_ text: String) -> UIView {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.white.withAlphaComponent(0.45)
        label.font = .systemFont(ofSize: 15, weight: .medium)
        return label
    }

    private func addTapAnimation(to view: UIView, action: (() -> Void)? = nil) {
        let tap = ProfileActionTapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tap.actionHandler = action
        view.addGestureRecognizer(tap)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let view = gesture.view else { return }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()

        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                view.transform = .identity
            }
        }

        if let tap = gesture as? ProfileActionTapGestureRecognizer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                tap.actionHandler?()
            }
        }
    }

    // MARK: - Actions

    private func openProfileDetails() {
        let vc = ProfileDetailsViewController(
            displayName: viewModel.displayName,
            email: viewModel.email
        )
        navigationController?.pushViewController(vc, animated: true)
    }

    private func openPlaceholder(title: String, message: String) {
        let vc = ProfilePlaceholderViewController(titleText: title, message: message)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func didTapLogout() {
        onLogoutTap?()
    }
}

// MARK: - Tap helper

final class ProfileActionTapGestureRecognizer: UITapGestureRecognizer {
    var actionHandler: (() -> Void)?
}

// MARK: - Placeholder screen

private final class ProfilePlaceholderViewController: UIViewController {

    private let titleText: String
    private let message: String

    init(titleText: String, message: String) {
        self.titleText = titleText
        self.message = message
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        title = titleText

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = message
        label.textColor = UIColor.white.withAlphaComponent(0.7)
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0

        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// MARK: - Profile details screen

private final class ProfileDetailsViewController: UIViewController {

    private let displayName: String
    private let email: String

    init(displayName: String, email: String) {
        self.displayName = displayName
        self.email = email
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        title = "Профиль"

        let avatar = UIView()
        avatar.translatesAutoresizingMaskIntoConstraints = false
        avatar.backgroundColor = Theme.brandOrange
        avatar.layer.cornerRadius = 44

        let avatarIcon = UIImageView(image: UIImage(systemName: "person"))
        avatarIcon.translatesAutoresizingMaskIntoConstraints = false
        avatarIcon.tintColor = .white
        avatarIcon.contentMode = .scaleAspectFit

        avatar.addSubview(avatarIcon)

        NSLayoutConstraint.activate([
            avatar.widthAnchor.constraint(equalToConstant: 88),
            avatar.heightAnchor.constraint(equalToConstant: 88),

            avatarIcon.centerXAnchor.constraint(equalTo: avatar.centerXAnchor),
            avatarIcon.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            avatarIcon.widthAnchor.constraint(equalToConstant: 30),
            avatarIcon.heightAnchor.constraint(equalToConstant: 30)
        ])

        let photoHint = UILabel()
        photoHint.translatesAutoresizingMaskIntoConstraints = false
        photoHint.text = "Фото профиля можно будет добавить следующим шагом"
        photoHint.textColor = UIColor.white.withAlphaComponent(0.5)
        photoHint.font = .systemFont(ofSize: 14)
        photoHint.textAlignment = .center
        photoHint.numberOfLines = 0

        let nameTitle = makeFieldTitle("Имя и фамилия")
        let nameValue = makeFieldValue(displayName)

        let emailTitle = makeFieldTitle("Электронная почта")
        let emailValue = makeFieldValue(email)

        let stack = UIStackView(arrangedSubviews: [
            avatar,
            photoHint,
            nameTitle,
            nameValue,
            emailTitle,
            emailValue
        ])

        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func makeFieldTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.white.withAlphaComponent(0.45)
        label.font = .systemFont(ofSize: 14, weight: .medium)
        return label
    }

    private func makeFieldValue(_ text: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        container.layer.cornerRadius = 16

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.textColor = .white
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.numberOfLines = 0

        container.addSubview(label)

        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: 320),

            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])

        return container
    }
}
