import UIKit

final class MaintenanceViewController: UIViewController {

    private let viewModel = MaintenanceViewModel()

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()

    private let motorcycleCard = UIView()
    private let bikeIconContainer = UIView()
    private let bikeIconView = UIImageView()

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let mileageValueLabel = UILabel()
    private let mileageCaptionLabel = UILabel()
    private let chevronView = UIImageView()

    private let divider = UIView()
    private let maintenanceSectionTitle = UILabel()
    private let maintenanceTableView = UITableView()
    private var maintenanceTableHeightConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        setLeftNavTitle("Service")

        setupNavigation()
        setupLayout()
        setupMotorcycleCard()
        setupMaintenanceSection()
        updateUI()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateUI),
            name: .rideDataUpdated,
            object: nil
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateMaintenanceTableHeight()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupNavigation() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(addMaintenanceTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = Theme.brandOrange
    }

    private func setupLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false

        scrollView.showsVerticalScrollIndicator = false
        stackView.axis = .vertical
        stackView.spacing = 24

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),

            stackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    private func setupMotorcycleCard() {
        motorcycleCard.translatesAutoresizingMaskIntoConstraints = false
        motorcycleCard.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        motorcycleCard.layer.cornerRadius = 24

        addTapAnimation(to: motorcycleCard, action: { [weak self] in
            self?.openEditMotorcycle()
        })

        bikeIconContainer.translatesAutoresizingMaskIntoConstraints = false
        bikeIconContainer.backgroundColor = Theme.brandOrange
        bikeIconContainer.layer.cornerRadius = 20

        bikeIconView.translatesAutoresizingMaskIntoConstraints = false
        bikeIconView.image = UIImage(systemName: "bicycle")
        bikeIconView.tintColor = .white
        bikeIconView.contentMode = .scaleAspectFit

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 21, weight: .semibold)
        titleLabel.numberOfLines = 1

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.55)
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        subtitleLabel.numberOfLines = 2

        mileageValueLabel.translatesAutoresizingMaskIntoConstraints = false
        mileageValueLabel.textColor = .white
        mileageValueLabel.font = .systemFont(ofSize: 18, weight: .medium)

        mileageCaptionLabel.translatesAutoresizingMaskIntoConstraints = false
        mileageCaptionLabel.textColor = UIColor.white.withAlphaComponent(0.55)
        mileageCaptionLabel.font = .systemFont(ofSize: 15, weight: .regular)

        chevronView.translatesAutoresizingMaskIntoConstraints = false
        chevronView.image = UIImage(systemName: "chevron.right")
        chevronView.tintColor = UIColor.white.withAlphaComponent(0.45)
        chevronView.contentMode = .scaleAspectFit

        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.backgroundColor = UIColor.white.withAlphaComponent(0.08)

        motorcycleCard.addSubview(bikeIconContainer)
        bikeIconContainer.addSubview(bikeIconView)
        motorcycleCard.addSubview(titleLabel)
        motorcycleCard.addSubview(subtitleLabel)
        motorcycleCard.addSubview(chevronView)
        motorcycleCard.addSubview(divider)
        motorcycleCard.addSubview(mileageValueLabel)
        motorcycleCard.addSubview(mileageCaptionLabel)

        NSLayoutConstraint.activate([
            bikeIconContainer.topAnchor.constraint(equalTo: motorcycleCard.topAnchor, constant: 24),
            bikeIconContainer.leadingAnchor.constraint(equalTo: motorcycleCard.leadingAnchor, constant: 20),
            bikeIconContainer.widthAnchor.constraint(equalToConstant: 76),
            bikeIconContainer.heightAnchor.constraint(equalToConstant: 76),

            bikeIconView.centerXAnchor.constraint(equalTo: bikeIconContainer.centerXAnchor),
            bikeIconView.centerYAnchor.constraint(equalTo: bikeIconContainer.centerYAnchor),
            bikeIconView.widthAnchor.constraint(equalToConstant: 34),
            bikeIconView.heightAnchor.constraint(equalToConstant: 34),

            titleLabel.topAnchor.constraint(equalTo: motorcycleCard.topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: bikeIconContainer.trailingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: chevronView.leadingAnchor, constant: -12),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: bikeIconContainer.trailingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: chevronView.leadingAnchor, constant: -12),

            chevronView.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            chevronView.trailingAnchor.constraint(equalTo: motorcycleCard.trailingAnchor, constant: -20),
            chevronView.widthAnchor.constraint(equalToConstant: 12),
            chevronView.heightAnchor.constraint(equalToConstant: 18),

            divider.topAnchor.constraint(equalTo: bikeIconContainer.bottomAnchor, constant: 24),
            divider.leadingAnchor.constraint(equalTo: motorcycleCard.leadingAnchor, constant: 20),
            divider.trailingAnchor.constraint(equalTo: motorcycleCard.trailingAnchor, constant: -20),
            divider.heightAnchor.constraint(equalToConstant: 1),

            mileageValueLabel.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 22),
            mileageValueLabel.leadingAnchor.constraint(equalTo: motorcycleCard.leadingAnchor, constant: 20),
            mileageValueLabel.bottomAnchor.constraint(equalTo: motorcycleCard.bottomAnchor, constant: -24),

            mileageCaptionLabel.centerYAnchor.constraint(equalTo: mileageValueLabel.centerYAnchor),
            mileageCaptionLabel.leadingAnchor.constraint(equalTo: mileageValueLabel.trailingAnchor, constant: 12),
            mileageCaptionLabel.trailingAnchor.constraint(lessThanOrEqualTo: motorcycleCard.trailingAnchor, constant: -20)
        ])

        stackView.addArrangedSubview(motorcycleCard)
    }

    private func setupMaintenanceSection() {
        maintenanceSectionTitle.text = "Предстоящее ТО"
        maintenanceSectionTitle.textColor = .white
        maintenanceSectionTitle.font = .systemFont(ofSize: 22, weight: .bold)

        maintenanceTableView.translatesAutoresizingMaskIntoConstraints = false
        maintenanceTableView.backgroundColor = .clear
        maintenanceTableView.separatorStyle = .none
        maintenanceTableView.showsVerticalScrollIndicator = false
        maintenanceTableView.isScrollEnabled = false
        maintenanceTableView.dataSource = self
        maintenanceTableView.delegate = self
        maintenanceTableView.register(MaintenanceItemCell.self, forCellReuseIdentifier: "MaintenanceItemCell")

        maintenanceTableHeightConstraint = maintenanceTableView.heightAnchor.constraint(equalToConstant: 0)
        maintenanceTableHeightConstraint?.isActive = true

        stackView.addArrangedSubview(maintenanceSectionTitle)
        stackView.addArrangedSubview(maintenanceTableView)
    }

    @objc private func updateUI() {
        titleLabel.text = viewModel.motorcycleTitleText
        subtitleLabel.text = viewModel.motorcycleSubtitleText
        mileageValueLabel.text = viewModel.totalMileageText
        mileageCaptionLabel.text = viewModel.mileageCaptionText

        maintenanceTableView.reloadData()
        updateMaintenanceTableHeight()
    }

    private func updateMaintenanceTableHeight() {
        maintenanceTableView.layoutIfNeeded()
        maintenanceTableHeightConstraint?.constant = maintenanceTableView.contentSize.height
    }

    @objc private func openEditMotorcycle() {
        let vc = EditMotorcycleViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func addMaintenanceTapped() {
        let vc = AddMaintenanceItemViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
    }

    private func openEditMaintenanceItem(id: UUID) {
        guard let item = MaintenanceDataManager.shared.item(id: id) else { return }
        let vc = AddMaintenanceItemViewController(item: item)
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet
        present(nav, animated: true)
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

extension MaintenanceViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = viewModel.maintenanceItems.count
        return max(count, 1)
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        if viewModel.maintenanceItems.isEmpty {
            let cell = UITableViewCell(style: .default, reuseIdentifier: "EmptyCell")
            cell.backgroundColor = .clear
            cell.selectionStyle = .none

            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            container.backgroundColor = UIColor.white.withAlphaComponent(0.05)
            container.layer.cornerRadius = 20

            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = "Пока нет событий ТО. Нажми плюс, чтобы добавить первое."
            label.textColor = UIColor.white.withAlphaComponent(0.6)
            label.font = .systemFont(ofSize: 15)
            label.numberOfLines = 0

            container.addSubview(label)
            cell.contentView.addSubview(container)

            NSLayoutConstraint.activate([
                container.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 7),
                container.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor),
                container.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -7),

                label.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
                label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 18),
                label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -18),
                label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -18)
            ])

            return cell
        }

        let item = viewModel.maintenanceItems[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "MaintenanceItemCell",
                                                 for: indexPath) as! MaintenanceItemCell
        cell.configure(with: item)
        return cell
    }
}

extension MaintenanceViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        viewModel.maintenanceItems.isEmpty ? 106 : 118
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        guard !viewModel.maintenanceItems.isEmpty else { return nil }

        let item = viewModel.maintenanceItems[indexPath.row]

        let delete = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, done in
            self?.viewModel.deleteItem(id: item.id)
            done(true)
        }

        delete.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        let config = UISwipeActionsConfiguration(actions: [delete])
        config.performsFirstActionWithFullSwipe = false
        return config
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard !viewModel.maintenanceItems.isEmpty else { return }

        tableView.deselectRow(at: indexPath, animated: true)
        let item = viewModel.maintenanceItems[indexPath.row]

        if let cell = tableView.cellForRow(at: indexPath) {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.prepare()
            generator.impactOccurred()

            UIView.animate(withDuration: 0.1, animations: {
                cell.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
            }) { _ in
                UIView.animate(withDuration: 0.15, animations: {
                    cell.transform = .identity
                }) { _ in
                    self.openEditMaintenanceItem(id: item.id)
                }
            }
        } else {
            openEditMaintenanceItem(id: item.id)
        }
    }
}

private final class MaintenanceItemCell: UITableViewCell {

    private let cardView = UIView()
    private let leftBadge = UIView()
    private let leftIcon = UIImageView()

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let rightTitleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        cardView.layer.cornerRadius = 20

        leftBadge.translatesAutoresizingMaskIntoConstraints = false
        leftBadge.layer.cornerRadius = 18

        leftIcon.translatesAutoresizingMaskIntoConstraints = false
        leftIcon.contentMode = .scaleAspectFit

        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.numberOfLines = 2

        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.55)
        subtitleLabel.font = .systemFont(ofSize: 13)
        subtitleLabel.numberOfLines = 2

        rightTitleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        rightTitleLabel.textAlignment = .right
        rightTitleLabel.numberOfLines = 2
        rightTitleLabel.textColor = .white

        contentView.addSubview(cardView)
        cardView.addSubview(leftBadge)
        leftBadge.addSubview(leftIcon)

        let leftTextStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        leftTextStack.axis = .vertical
        leftTextStack.spacing = 4

        let rightTextStack = UIStackView(arrangedSubviews: [rightTitleLabel])
        rightTextStack.axis = .vertical
        rightTextStack.spacing = 4
        rightTextStack.alignment = .trailing

        let mainStack = UIStackView(arrangedSubviews: [leftBadge, leftTextStack, UIView(), rightTextStack])
        mainStack.axis = .horizontal
        mainStack.alignment = .center
        mainStack.spacing = 14
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        cardView.addSubview(mainStack)

        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 7),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -7),

            leftBadge.widthAnchor.constraint(equalToConstant: 36),
            leftBadge.heightAnchor.constraint(equalToConstant: 36),

            leftIcon.centerXAnchor.constraint(equalTo: leftBadge.centerXAnchor),
            leftIcon.centerYAnchor.constraint(equalTo: leftBadge.centerYAnchor),
            leftIcon.widthAnchor.constraint(equalToConstant: 18),
            leftIcon.heightAnchor.constraint(equalToConstant: 18),

            mainStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18),
            mainStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 18),
            mainStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -18),
            mainStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -18)
        ])
    }

    func configure(with item: MaintenanceItemPresentation) {
        titleLabel.text = item.title
        titleLabel.textColor = item.accentColor
        subtitleLabel.text = item.subtitle
        rightTitleLabel.text = item.remainingText
        rightTitleLabel.textColor = .white

        leftBadge.backgroundColor = item.accentColor.withAlphaComponent(0.16)
        leftIcon.image = UIImage(systemName: "wrench.and.screwdriver.fill")
        leftIcon.tintColor = item.accentColor
    }
}
