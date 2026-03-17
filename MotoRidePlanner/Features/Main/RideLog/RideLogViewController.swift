import UIKit

final class RideLogViewController: UIViewController {

    private let tableView = UITableView()
    private let manager = RideLogDataManager.shared

    private var sections: [(date: Date, routes: [Route])] = []
    private let calendar = Calendar.current

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = Theme.brandBackground
        setLeftNavTitle("Ride Log")

        setupTable()
        rebuildSections()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reload),
            name: .routesUpdated,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func reload() {
        rebuildSections()
        tableView.reloadData()
    }

    private func rebuildSections() {
        let routes = manager.completedRoutes

        let grouped = Dictionary(grouping: routes) {
            calendar.startOfDay(for: $0.createdAt)
        }

        let sortedDates = grouped.keys.sorted(by: >)

        sections = sortedDates.map { date in
            let dayRoutes = grouped[date]!
                .sorted { $0.createdAt > $1.createdAt }
            return (date: date, routes: dayRoutes)
        }
    }

    private func setupTable() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.register(RouteCell.self, forCellReuseIdentifier: "RouteCell")
        tableView.delegate = self
        tableView.dataSource = self

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func titleForSection(date: Date) -> String {

        if calendar.isDateInToday(date) {
            return "Сегодня"
        }

        if calendar.isDateInYesterday(date) {
            return "Вчера"
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "d MMMM"

        return formatter.string(from: date)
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

extension RideLogViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        sections[section].routes.count
    }

    func tableView(_ tableView: UITableView,
                   titleForHeaderInSection section: Int) -> String? {
        titleForSection(date: sections[section].date)
    }

    func tableView(_ tableView: UITableView,
                   viewForHeaderInSection section: Int) -> UIView? {

        let label = UILabel()
        label.text = titleForSection(date: sections[section].date)
        label.textColor = .white
        label.font = .systemFont(ofSize: 18, weight: .bold)

        let container = UIView()
        container.backgroundColor = .clear
        container.addSubview(label)

        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 4),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6)
        ])

        return container
    }

    func tableView(_ tableView: UITableView,
                   heightForHeaderInSection section: Int) -> CGFloat {
        36
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let route = sections[indexPath.section].routes[indexPath.row]

        let cell = tableView.dequeueReusableCell(withIdentifier: "RouteCell",
                                                 for: indexPath) as! RouteCell
        cell.configure(with: route)
        return cell
    }
}

extension RideLogViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {

        tableView.deselectRow(at: indexPath, animated: true)

        let route = sections[indexPath.section].routes[indexPath.row]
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

    func tableView(_ tableView: UITableView,
                   leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let route = sections[indexPath.section].routes[indexPath.row]

        let repeatAction = UIContextualAction(style: .normal, title: "Повторить") { [weak self] _, _, done in
            RideLogDataManager.shared.restore(route)
            done(true)

            self?.tabBarController?.selectedIndex = 1
        }

        repeatAction.backgroundColor = .systemGreen
        let config = UISwipeActionsConfiguration(actions: [repeatAction])
        config.performsFirstActionWithFullSwipe = false
        return config
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath)
    -> UISwipeActionsConfiguration? {

        let route = sections[indexPath.section].routes[indexPath.row]

        let delete = UIContextualAction(style: .destructive, title: "Удалить") { _, _, done in
            RideLogDataManager.shared.delete(id: route.id)
            done(true)
        }

        let config = UISwipeActionsConfiguration(actions: [delete])
        config.performsFirstActionWithFullSwipe = false
        return config
    }
}
