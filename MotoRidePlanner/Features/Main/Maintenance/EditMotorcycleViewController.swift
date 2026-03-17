import UIKit

final class EditMotorcycleViewController: UIViewController {

    private let motorcycleManager = MotorcycleProfileDataManager.shared

    private let brandField = PrimaryTextField(placeholder: "Марка")
    private let modelField = PrimaryTextField(placeholder: "Модель")
    private let yearField = PrimaryTextField(placeholder: "Год")
    private let mileageField = PrimaryTextField(placeholder: "Текущий пробег, км")

    private let saveButton: PrimaryButton = {
        let button = PrimaryButton()
        button.setTitle("Сохранить", for: .normal)
        return button
    }()

    private let yearPicker = UIPickerView()
    private let years: [Int] = {
        let currentYear = Calendar.current.component(.year, from: Date())
        return Array((1980...currentYear + 1).reversed())
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.brandBackground
        title = "Мотоцикл"

        setupFields()
        setupPicker()
        setupUI()
        fillCurrentData()
    }

    private func setupFields() {
        mileageField.keyboardType = .numberPad
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
    }

    private func setupPicker() {
        yearPicker.dataSource = self
        yearPicker.delegate = self
        yearField.inputView = yearPicker

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(systemItem: .flexibleSpace),
            UIBarButtonItem(title: "Готово", style: .done, target: self, action: #selector(donePickingYear))
        ]

        yearField.inputAccessoryView = toolbar
        mileageField.inputAccessoryView = toolbar
    }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [
            brandField,
            modelField,
            yearField,
            mileageField,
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

    private func fillCurrentData() {
        if let profile = motorcycleManager.profile {
            brandField.text = profile.brand
            modelField.text = profile.model
            yearField.text = "\(profile.year)"
            mileageField.text = "\(Int(profile.baseMileage))"

            if let index = years.firstIndex(of: profile.year) {
                yearPicker.selectRow(index, inComponent: 0, animated: false)
            }
        } else {
            let defaultYear = years.first ?? Calendar.current.component(.year, from: Date())
            yearField.text = "\(defaultYear)"
            yearPicker.selectRow(0, inComponent: 0, animated: false)
        }
    }

    @objc private func donePickingYear() {
        yearField.resignFirstResponder()
        mileageField.resignFirstResponder()
    }

    @objc private func saveTapped() {
        guard
            let brand = brandField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            !brand.isEmpty,
            let model = modelField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            !model.isEmpty,
            let yearText = yearField.text,
            let year = Int(yearText),
            let mileageText = mileageField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
            let baseMileage = Double(mileageText.replacingOccurrences(of: ",", with: "."))
        else {
            showAlert(
                title: "Не все заполнено",
                message: "Укажи марку, модель, год и текущий пробег."
            )
            return
        }

        let profile = MotorcycleProfile(
            brand: brand,
            model: model,
            year: year,
            baseMileage: baseMileage
        )

        motorcycleManager.save(profile: profile)
        navigationController?.popViewController(animated: true)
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

extension EditMotorcycleViewController: UIPickerViewDataSource, UIPickerViewDelegate {

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        years.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        "\(years[row])"
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        yearField.text = "\(years[row])"
    }
}
