import UIKit

final class RoutesViewController: UIViewController {

    private let viewModel = RoutesViewModel()
    private let tableView = UITableView()

    private let headerContainer = UIView()
    private let headerTitleLabel = UILabel()
    private let headerSubtitleLabel = UILabel()

    private let floatingButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false

        button.backgroundColor = UIColor.white.withAlphaComponent(0.035)
        button.layer.cornerRadius = 30
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor

        button.tintColor = Theme.brandOrange

        let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .medium)
        button.setImage(UIImage(systemName: "plus", withConfiguration: config), for: .normal)

        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        setLeftNavTitle("Routes")

        setupTable()
        setupTableHeader()
        setupFloatingButton()
        updateHeader()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reload),
            name: .routesUpdated,
            object: nil
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTableHeaderFrameIfNeeded()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func reload() {
        updateHeader()
        tableView.reloadData()
        updateTableHeaderFrameIfNeeded()

        for cell in tableView.visibleCells {
            cell.alpha = 0
            cell.transform = CGAffineTransform(translationX: 0, y: 20)

            UIView.animate(withDuration: 0.3) {
                cell.alpha = 1
                cell.transform = .identity
            }
        }
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(RouteCell.self, forCellReuseIdentifier: "RouteCell")
        tableView.delegate = self
        tableView.dataSource = self
        tableView.showsVerticalScrollIndicator = false
        tableView.contentInsetAdjustmentBehavior = .never

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupTableHeader() {
        headerContainer.backgroundColor = .clear

        headerTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerTitleLabel.text = "Маршруты"
        headerTitleLabel.textColor = .white
        headerTitleLabel.font = .systemFont(ofSize: 34, weight: .bold)

        headerSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerSubtitleLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        headerSubtitleLabel.font = .systemFont(ofSize: 16)
        headerSubtitleLabel.numberOfLines = 1

        headerContainer.addSubview(headerTitleLabel)
        headerContainer.addSubview(headerSubtitleLabel)

        NSLayoutConstraint.activate([
            headerTitleLabel.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 24),
            headerTitleLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            headerTitleLabel.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),

            headerSubtitleLabel.topAnchor.constraint(equalTo: headerTitleLabel.bottomAnchor, constant: 6),
            headerSubtitleLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
            headerSubtitleLabel.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
            headerSubtitleLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -28)
        ])

        tableView.tableHeaderView = headerContainer
    }

    private func updateTableHeaderFrameIfNeeded() {
        let targetWidth = tableView.bounds.width
        guard targetWidth > 0 else { return }

        let size = headerContainer.systemLayoutSizeFitting(
            CGSize(width: targetWidth, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        if headerContainer.frame.width != targetWidth || headerContainer.frame.height != size.height {
            headerContainer.frame = CGRect(x: 0, y: 0, width: targetWidth, height: size.height)
            tableView.tableHeaderView = headerContainer
        }
    }

    private func updateHeader() {
        let count = viewModel.routes.count
        headerSubtitleLabel.text = "\(count) \(routesCountText(for: count))"
    }

    private func routesCountText(for count: Int) -> String {
        let remainder10 = count % 10
        let remainder100 = count % 100

        if remainder10 == 1 && remainder100 != 11 {
            return "сохраненный маршрут"
        } else if (2...4).contains(remainder10) && !(12...14).contains(remainder100) {
            return "сохраненных маршрута"
        } else {
            return "сохраненных маршрутов"
        }
    }

    private func setupFloatingButton() {
        floatingButton.addTarget(self, action: #selector(openAddRoute), for: .touchUpInside)

        view.addSubview(floatingButton)

        NSLayoutConstraint.activate([
            floatingButton.widthAnchor.constraint(equalToConstant: 60),
            floatingButton.heightAnchor.constraint(equalToConstant: 60),
            floatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            floatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    @objc private func openAddRoute() {
        let vc = AddRouteViewController()
        present(vc, animated: true)
    }

    private func animateTap(on view: UIView, completion: @escaping () -> Void) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()

        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            UIView.animate(withDuration: 0.15, animations: {
                view.transform = .identity
            }) { _ in
                completion()
            }
        }
    }
}

extension RoutesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        viewModel.routes.count
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "RouteCell",
                                                 for: indexPath) as! RouteCell
        cell.configure(with: viewModel.routes[indexPath.row])
        return cell
    }
}

extension RoutesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let route = viewModel.routes[indexPath.row]

        let delete = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, done in
            self?.viewModel.deleteRoute(id: route.id)
            done(true)
        }

        delete.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        let config = UISwipeActionsConfiguration(actions: [delete])
        config.performsFirstActionWithFullSwipe = false
        return config
    }

    func tableView(_ tableView: UITableView,
                   leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let route = viewModel.routes[indexPath.row]

        let finish = UIContextualAction(style: .normal, title: "Завершить") { [weak self] _, _, done in
            self?.viewModel.finishRoute(route)
            done(true)
        }

        finish.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        let config = UISwipeActionsConfiguration(actions: [finish])
        config.performsFirstActionWithFullSwipe = false
        return config
    }

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let route = viewModel.routes[indexPath.row]
        let vc = RouteDetailsViewController(route: route)
        vc.modalPresentationStyle = .fullScreen

        if let cell = tableView.cellForRow(at: indexPath) {
            animateTap(on: cell) {
                self.present(vc, animated: true)
            }
        } else {
            present(vc, animated: true)
        }
    }
}
