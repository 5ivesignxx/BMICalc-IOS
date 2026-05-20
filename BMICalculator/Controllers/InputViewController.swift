import UIKit

class InputViewController: UIViewController {

    // MARK: - UI Components
    private let scrollView      = UIScrollView()
    private let contentView     = UIView()
    private let headerView      = UIView()
    private let appTitleLabel   = UILabel()
    private let appSubtitleLabel = UILabel()
    private let historyButton   = UIButton(type: .system)
    private let cardView        = UIView()
    private let nameLabel       = UILabel()
    private let nameTextField   = UITextField()
    private let ageLabel        = UILabel()
    private let ageTextField    = UITextField()
    private let genderLabel     = UILabel()
    private let genderSegment   = UISegmentedControl(items: ["♂  Male", "♀  Female"])
    private let weightLabel     = UILabel()
    private let weightTextField = UITextField()
    private let weightUnitLabel = UILabel()
    private let heightLabel     = UILabel()
    private let heightTextField = UITextField()
    private let heightUnitLabel = UILabel()
    private let rangeCard       = UIView()
    private let rangeTitle      = UILabel()
    private let rangeStack      = UIStackView()
    private let calculateButton = UIButton(type: .system)

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        setupDismissKeyboard()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let g = headerView.layer.sublayers?.first as? CAGradientLayer {
            g.frame = headerView.bounds
        }
    }

    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.97, blue: 1.0, alpha: 1.0)
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true

        // Header gradient
        let grad = CAGradientLayer()
        grad.colors = [UIColor(red: 0.22, green: 0.45, blue: 0.9, alpha: 1).cgColor,
                       UIColor(red: 0.12, green: 0.28, blue: 0.65, alpha: 1).cgColor]
        grad.startPoint = CGPoint(x: 0, y: 0); grad.endPoint = CGPoint(x: 1, y: 1)
        headerView.layer.insertSublayer(grad, at: 0)
        headerView.layer.masksToBounds = true

        appTitleLabel.text = "BMI Calculator"
        appTitleLabel.font = UIFont.systemFont(ofSize: 28, weight: .heavy)
        appTitleLabel.textColor = .white; appTitleLabel.textAlignment = .center

        appSubtitleLabel.text = "Know your Body Mass Index"
        appSubtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        appSubtitleLabel.textColor = UIColor(white: 1, alpha: 0.75)
        appSubtitleLabel.textAlignment = .center

        historyButton.setImage(UIImage(systemName: "clock.arrow.circlepath"), for: .normal)
        historyButton.tintColor = .white
        historyButton.addTarget(self, action: #selector(historyTapped), for: .touchUpInside)

        // Card
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 22
        cardView.layer.shadowColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 0.12).cgColor
        cardView.layer.shadowOpacity = 1; cardView.layer.shadowRadius = 16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 6)

        // Form
        configureLabel(nameLabel,   text: "FULL NAME")
        configureTextField(nameTextField,   placeholder: "Enter your name",  keyboardType: .default)
        configureLabel(ageLabel,    text: "AGE (YEARS)")
        configureTextField(ageTextField,    placeholder: "e.g. 25",           keyboardType: .numberPad)
        configureLabel(genderLabel, text: "GENDER")

        genderSegment.selectedSegmentIndex = 0
        genderSegment.backgroundColor = UIColor(red: 0.93, green: 0.95, blue: 1.0, alpha: 1.0)
        genderSegment.selectedSegmentTintColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)
        genderSegment.setTitleTextAttributes(
            [.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 14, weight: .bold)], for: .selected)
        genderSegment.setTitleTextAttributes(
            [.foregroundColor: UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1), .font: UIFont.systemFont(ofSize: 14, weight: .medium)], for: .normal)

        configureLabel(weightLabel, text: "WEIGHT")
        configureTextField(weightTextField, placeholder: "e.g. 70",           keyboardType: .decimalPad)
        configureUnitLabel(weightUnitLabel, text: "kg")
        configureLabel(heightLabel, text: "HEIGHT")
        configureTextField(heightTextField, placeholder: "e.g. 175",          keyboardType: .decimalPad)
        configureUnitLabel(heightUnitLabel, text: "cm")

        // Range reference
        setupRangeCard()

        // Button
        calculateButton.setTitle("  Calculate BMI  →", for: .normal)
        calculateButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        calculateButton.setTitleColor(.white, for: .normal)
        calculateButton.backgroundColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)
        calculateButton.layer.cornerRadius = 15
        calculateButton.layer.shadowColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 0.45).cgColor
        calculateButton.layer.shadowOpacity = 1; calculateButton.layer.shadowRadius = 10
        calculateButton.layer.shadowOffset = CGSize(width: 0, height: 5)
        calculateButton.addTarget(self, action: #selector(calculateTapped), for: .touchUpInside)
        calculateButton.addTarget(self, action: #selector(btnDown), for: .touchDown)
        calculateButton.addTarget(self, action: #selector(btnUp), for: [.touchUpInside,.touchUpOutside,.touchCancel])
    }

    private func setupRangeCard() {
        rangeCard.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 1.0, alpha: 1.0)
        rangeCard.layer.cornerRadius = 14
        rangeCard.layer.borderWidth = 1
        rangeCard.layer.borderColor = UIColor(red: 0.88, green: 0.91, blue: 0.98, alpha: 1.0).cgColor

        rangeTitle.text = "BMI Reference Ranges"
        rangeTitle.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        rangeTitle.textColor = UIColor(red: 0.45, green: 0.5, blue: 0.65, alpha: 1.0)

        rangeStack.axis = .horizontal
        rangeStack.distribution = .fillEqually
        rangeStack.spacing = 4

        let items: [(String, String, UIColor)] = [
            ("< 18.5",    "Under-\nweight", UIColor(red: 0.25, green: 0.6, blue: 1.0, alpha: 1.0)),
            ("18.5–24.9", "Normal",         UIColor(red: 0.1,  green: 0.72, blue: 0.45, alpha: 1.0)),
            ("25–29.9",   "Over-\nweight",  UIColor(red: 1.0,  green: 0.6, blue: 0.1, alpha: 1.0)),
            ("≥ 30",      "Obese",          UIColor(red: 0.9,  green: 0.28, blue: 0.28, alpha: 1.0)),
        ]
        for (range, label, color) in items {
            let box = UIView()
            box.backgroundColor = color.withAlphaComponent(0.1)
            box.layer.cornerRadius = 8
            let r = UILabel(); r.text = range; r.font = UIFont.systemFont(ofSize: 10, weight: .bold)
            r.textColor = color; r.textAlignment = .center; r.adjustsFontSizeToFitWidth = true
            let l = UILabel(); l.text = label; l.font = UIFont.systemFont(ofSize: 10, weight: .medium)
            l.textColor = color.withAlphaComponent(0.85); l.textAlignment = .center
            l.numberOfLines = 2; l.adjustsFontSizeToFitWidth = true
            [r, l].forEach { box.addSubview($0); $0.translatesAutoresizingMaskIntoConstraints = false }
            NSLayoutConstraint.activate([
                r.topAnchor.constraint(equalTo: box.topAnchor, constant: 6),
                r.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 4),
                r.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -4),
                l.topAnchor.constraint(equalTo: r.bottomAnchor, constant: 2),
                l.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 4),
                l.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -4),
                l.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -6),
            ])
            rangeStack.addArrangedSubview(box)
        }
    }

    private func configureLabel(_ l: UILabel, text: String) {
        l.text = text
        l.font = UIFont.systemFont(ofSize: 11, weight: .bold)
        l.textColor = UIColor(red: 0.5, green: 0.55, blue: 0.68, alpha: 1.0)
    }

    private func configureTextField(_ tf: UITextField, placeholder: String, keyboardType: UIKeyboardType) {
        tf.placeholder = placeholder; tf.keyboardType = keyboardType; tf.returnKeyType = .done
        tf.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        tf.textColor = UIColor(red: 0.1, green: 0.15, blue: 0.28, alpha: 1.0)
        tf.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 1.0, alpha: 1.0)
        tf.layer.cornerRadius = 12; tf.layer.borderWidth = 1.5
        tf.layer.borderColor = UIColor(red: 0.88, green: 0.91, blue: 0.97, alpha: 1.0).cgColor
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 0)); tf.leftViewMode = .always
        tf.delegate = self
    }

    private func configureUnitLabel(_ l: UILabel, text: String) {
        l.text = text; l.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        l.textColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)
    }

    // MARK: - Constraints
    private func setupConstraints() {
        view.addSubview(scrollView); scrollView.addSubview(contentView)
        contentView.addSubview(headerView)
        [appTitleLabel, appSubtitleLabel, historyButton].forEach { headerView.addSubview($0) }
        contentView.addSubview(cardView)
        [nameLabel, nameTextField, ageLabel, ageTextField, genderLabel, genderSegment,
         weightLabel, weightTextField, weightUnitLabel, heightLabel, heightTextField,
         heightUnitLabel, rangeCard, calculateButton].forEach { cardView.addSubview($0) }
        [rangeTitle, rangeStack].forEach { rangeCard.addSubview($0) }

        [scrollView, contentView, headerView, appTitleLabel, appSubtitleLabel, historyButton,
         cardView, nameLabel, nameTextField, ageLabel, ageTextField, genderLabel, genderSegment,
         weightLabel, weightTextField, weightUnitLabel, heightLabel, heightTextField,
         heightUnitLabel, rangeCard, rangeTitle, rangeStack, calculateButton]
            .forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            headerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 148),

            appTitleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            appTitleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 62),
            appSubtitleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            appSubtitleLabel.topAnchor.constraint(equalTo: appTitleLabel.bottomAnchor, constant: 5),
            historyButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -18),
            historyButton.centerYAnchor.constraint(equalTo: appTitleLabel.centerYAnchor),
            historyButton.widthAnchor.constraint(equalToConstant: 36),
            historyButton.heightAnchor.constraint(equalToConstant: 36),

            cardView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -22),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28),

            nameLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 28),
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            nameTextField.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 7),
            nameTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            nameTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            nameTextField.heightAnchor.constraint(equalToConstant: 50),

            ageLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 18),
            ageLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            ageTextField.topAnchor.constraint(equalTo: ageLabel.bottomAnchor, constant: 7),
            ageTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            ageTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            ageTextField.heightAnchor.constraint(equalToConstant: 50),

            genderLabel.topAnchor.constraint(equalTo: ageTextField.bottomAnchor, constant: 18),
            genderLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            genderSegment.topAnchor.constraint(equalTo: genderLabel.bottomAnchor, constant: 7),
            genderSegment.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            genderSegment.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            genderSegment.heightAnchor.constraint(equalToConstant: 46),

            weightLabel.topAnchor.constraint(equalTo: genderSegment.bottomAnchor, constant: 18),
            weightLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            weightTextField.topAnchor.constraint(equalTo: weightLabel.bottomAnchor, constant: 7),
            weightTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            weightTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -58),
            weightTextField.heightAnchor.constraint(equalToConstant: 50),
            weightUnitLabel.centerYAnchor.constraint(equalTo: weightTextField.centerYAnchor),
            weightUnitLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -22),

            heightLabel.topAnchor.constraint(equalTo: weightTextField.bottomAnchor, constant: 18),
            heightLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            heightTextField.topAnchor.constraint(equalTo: heightLabel.bottomAnchor, constant: 7),
            heightTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            heightTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -58),
            heightTextField.heightAnchor.constraint(equalToConstant: 50),
            heightUnitLabel.centerYAnchor.constraint(equalTo: heightTextField.centerYAnchor),
            heightUnitLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -22),

            rangeCard.topAnchor.constraint(equalTo: heightTextField.bottomAnchor, constant: 20),
            rangeCard.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            rangeCard.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            rangeTitle.topAnchor.constraint(equalTo: rangeCard.topAnchor, constant: 10),
            rangeTitle.leadingAnchor.constraint(equalTo: rangeCard.leadingAnchor, constant: 12),
            rangeStack.topAnchor.constraint(equalTo: rangeTitle.bottomAnchor, constant: 8),
            rangeStack.leadingAnchor.constraint(equalTo: rangeCard.leadingAnchor, constant: 10),
            rangeStack.trailingAnchor.constraint(equalTo: rangeCard.trailingAnchor, constant: -10),
            rangeStack.bottomAnchor.constraint(equalTo: rangeCard.bottomAnchor, constant: -10),

            calculateButton.topAnchor.constraint(equalTo: rangeCard.bottomAnchor, constant: 24),
            calculateButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            calculateButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            calculateButton.heightAnchor.constraint(equalToConstant: 56),
            calculateButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -26),
        ])
    }

    // MARK: - Actions
    @objc private func calculateTapped() {
        view.endEditing(true)

        guard let ageText = ageTextField.text, let age = Int(ageText), age > 0, age < 120 else {
            showAlert("Please enter a valid age between 1 and 119."); return
        }
        guard let wText = weightTextField.text, let weight = Double(wText), weight > 1, weight < 500 else {
            showAlert("Please enter a valid weight in kg (1–500)."); return
        }
        guard let hText = heightTextField.text, let height = Double(hText), height > 50, height < 300 else {
            showAlert("Please enter a valid height in cm (50–300)."); return
        }

        let gender: Gender = genderSegment.selectedSegmentIndex == 0 ? .male : .female
        let name = nameTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""

        // OOP: instantiate BMIPerson and calculate BMI
        let person = BMIPerson(name: name, age: age, gender: gender, weightKg: weight, heightCm: height)
        let result = person.getBMIResult()

        // Persist result
        BMIHistoryManager.shared.save(result: result)

        let vc = ResultViewController(result: result)
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .coverVertical
        present(vc, animated: true)
    }

    @objc private func historyTapped() {
        let vc = HistoryViewController()
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .coverVertical
        present(vc, animated: true)
    }

    @objc private func btnDown() {
        UIView.animate(withDuration: 0.1) {
            self.calculateButton.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            self.calculateButton.alpha = 0.88
        }
    }

    @objc private func btnUp() {
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 6) {
            self.calculateButton.transform = .identity; self.calculateButton.alpha = 1
        }
    }

    private func showAlert(_ msg: String) {
        let a = UIAlertController(title: "Invalid Input", message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default)); present(a, animated: true)
    }

    private func setupDismissKeyboard() {
        let t = UITapGestureRecognizer(target: self, action: #selector(dismissKB))
        t.cancelsTouchesInView = false; view.addGestureRecognizer(t)
    }
    @objc private func dismissKB() { view.endEditing(true) }

    @objc private func keyboardWillShow(_ n: Notification) {
        if let f = (n.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect) {
            scrollView.contentInset.bottom = f.height + 20
        }
    }
    @objc private func keyboardWillHide(_ n: Notification) { scrollView.contentInset.bottom = 0 }
    deinit { NotificationCenter.default.removeObserver(self) }
}

// MARK: - UITextFieldDelegate
extension InputViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder(); return true }
    func textFieldDidBeginEditing(_ tf: UITextField) {
        UIView.animate(withDuration: 0.2) {
            tf.layer.borderColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0).cgColor
            tf.backgroundColor = .white
        }
    }
    func textFieldDidEndEditing(_ tf: UITextField) {
        UIView.animate(withDuration: 0.2) {
            tf.layer.borderColor = UIColor(red: 0.88, green: 0.91, blue: 0.97, alpha: 1.0).cgColor
            tf.backgroundColor = UIColor(red: 0.96, green: 0.97, blue: 1.0, alpha: 1.0)
        }
    }
}
