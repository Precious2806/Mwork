import UIKit

final class AddMaintenanceItemViewController: UIViewController {

    private let titleField = PrimaryTextField(placeholder: "Название ТО")
    private let noteField = PrimaryTextField(placeholder: "Комментарий (необязательно)")
    private let lastMileageField = PrimaryTextField(placeholder: "На каком пробеге делали")
    private let intervalField = PrimaryTextField(placeholder: "Через сколько км повторить")

    private let saveButton: PrimaryButton = {
        let button = PrimaryButton()
        button.setTitle("Сохранить", for: .normal)
        return button
    }()

    private let manager = MaintenanceDataManager.shared
    private let rideDataManager = RideDataManager.shared
    private let editingItem: MaintenanceItem?

    init(item: MaintenanceItem? = nil) {
        self.editingItem = item
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        title = editingItem == nil ? "Новое ТО" : "Редактировать ТО"

        setupFields()
        setupUI()
        fillValues()
    }

    private func setupFields() {
        lastMileageField.keyboardType = .numberPad
        intervalField.keyboardType = .numberPad
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [
            titleField,
            noteField,
            lastMileageField,
            intervalField,
            saveButton
        ])

        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    private func fillValues() {
        if let item = editingItem {
            titleField.text = item.title
            noteField.text = item.note
            lastMileageField.text = "\(Int(item.lastServiceMileage))"
            intervalField.text = "\(Int(item.intervalKm))"
            return
        }

        lastMileageField.text = "\(Int(rideDataManager.totalDistance))"
    }

    @objc private func saveTapped() {
        guard
            let title = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            !title.isEmpty,
            let lastMileageText = lastMileageField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            let lastMileage = Double(lastMileageText.replacingOccurrences(of: ",", with: ".")),
            let intervalText = intervalField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            let interval = Double(intervalText.replacingOccurrences(of: ",", with: "."))
        else {
            showAlert(
                title: "Не все заполнено",
                message: "Укажи название ТО, пробег последнего обслуживания и интервал."
            )
            return
        }

        let note = noteField.text?.trimmingCharacters(in: .whitespacesAndNewlines)

        let item = MaintenanceItem(
            id: editingItem?.id ?? UUID(),
            title: title,
            note: note?.isEmpty == true ? nil : note,
            lastServiceMileage: lastMileage,
            intervalKm: interval,
            createdAt: editingItem?.createdAt ?? Date()
        )

        if editingItem == nil {
            manager.add(item)
        } else {
            manager.update(item)
        }

        dismiss(animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Ок", style: .default))
        present(alert, animated: true)
    }
}
