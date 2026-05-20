import UIKit

class ResultViewController: UIViewController {

    // MARK: - Properties
    private let result: BMIResult

    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    // Header
    private let headerView = UIView()
    private let backButton = UIButton(type: .system)
    private let headerTitle = UILabel()

    // BMI Gauge Card
    private let gaugeCard = UIView()
    private let bmiValueLabel = UILabel()
    private let bmiTitleLabel = UILabel()
    private let categoryBadge = UIView()
    private let categoryLabel = UILabel()

    // BMI Gauge Bar
    private let gaugeBarBg = UIView()
    private let gaugeIndicator = UIView()
    private let gaugeBarStack = UIStackView()

    // Status Message Card
    private let messageCard = UIView()
    private let messageIconLabel = UILabel()
    private let statusMessageLabel = UILabel()

    // Advice Card
    private let adviceCard = UIView()
    private let adviceTitleLabel = UILabel()
    private let adviceTextLabel = UILabel()

    // Details Card
    private let detailsCard = UIView()
    private let detailsTitleLabel = UILabel()
    private let detailsStack = UIStackView()

    // Recalculate button
    private let recalcButton = UIButton(type: .system)

    // MARK: - Init
    init(result: BMIResult) {
        self.result = result
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        animateIn()
    }

    // MARK: - Colors based on category
    private var categoryColor: UIColor {
        switch result.category {
        case .underweight: return UIColor(red: 0.9, green: 0.5, blue: 0.1, alpha: 1.0)
        case .normal:      return UIColor(red: 0.1, green: 0.72, blue: 0.45, alpha: 1.0)
        case .overweight:  return UIColor(red: 0.9, green: 0.28, blue: 0.28, alpha: 1.0)
        case .obese:       return UIColor(red: 0.7, green: 0.1, blue: 0.1, alpha: 1.0)
        }
    }

    private var categoryIcon: String {
        switch result.category {
        case .underweight: return "⚠️"
        case .normal:      return "✅"
        case .overweight:  return "⚠️"
        case .obese:       return "🔴"
        }
    }

    // MARK: - Setup UI
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.97, blue: 1.0, alpha: 1.0)
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true

        setupHeader()
        setupGaugeCard()
        setupMessageCard()
        setupAdviceCard()
        setupDetailsCard()
        setupRecalcButton()
    }

    private func setupHeader() {
        headerView.backgroundColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)

        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .white
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        headerTitle.text = "Your BMI Result"
        headerTitle.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        headerTitle.textColor = .white
        headerTitle.textAlignment = .center
    }

    private func setupGaugeCard() {
        gaugeCard.backgroundColor = .white
        gaugeCard.layer.cornerRadius = 20
        applyShadow(to: gaugeCard)

        bmiValueLabel.text = result.formattedBMI
        bmiValueLabel.font = UIFont.systemFont(ofSize: 64, weight: .heavy)
        bmiValueLabel.textColor = categoryColor
        bmiValueLabel.textAlignment = .center

        bmiTitleLabel.text = "Body Mass Index"
        bmiTitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        bmiTitleLabel.textColor = UIColor(red: 0.55, green: 0.6, blue: 0.7, alpha: 1.0)
        bmiTitleLabel.textAlignment = .center

        categoryBadge.backgroundColor = categoryColor.withAlphaComponent(0.12)
        categoryBadge.layer.cornerRadius = 14

        categoryLabel.text = result.category.message
        categoryLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        categoryLabel.textColor = categoryColor
        categoryLabel.textAlignment = .center

        // BMI Gauge Bar (color segments: blue, green, yellow, red)
        setupGaugeBar()
    }

    private func setupGaugeBar() {
        // The gauge bar is a colored segmented bar showing BMI zones
        gaugeBarBg.layer.cornerRadius = 6
        gaugeBarBg.clipsToBounds = true

        // Segments (Underweight, Normal, Overweight, Obese)
        let segments: [(UIColor, CGFloat)] = [
            (UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0), 0.22),
            (UIColor(red: 0.1, green: 0.72, blue: 0.45, alpha: 1.0), 0.28),
            (UIColor(red: 1.0, green: 0.7, blue: 0.1, alpha: 1.0), 0.25),
            (UIColor(red: 0.9, green: 0.28, blue: 0.28, alpha: 1.0), 0.25)
        ]

        gaugeBarStack.axis = .horizontal
        gaugeBarStack.distribution = .fill
        gaugeBarStack.spacing = 2

        for (color, weight) in segments {
            let seg = UIView()
            seg.backgroundColor = color
            gaugeBarStack.addArrangedSubview(seg)
            seg.translatesAutoresizingMaskIntoConstraints = false
        }
        _ = segments // suppress warning

        // Indicator dot
        gaugeIndicator.backgroundColor = .white
        gaugeIndicator.layer.cornerRadius = 7
        gaugeIndicator.layer.borderWidth = 2.5
        gaugeIndicator.layer.borderColor = categoryColor.cgColor
        gaugeIndicator.layer.shadowColor = UIColor.black.cgColor
        gaugeIndicator.layer.shadowOpacity = 0.25
        gaugeIndicator.layer.shadowRadius = 3
    }

    private func setupMessageCard() {
        messageCard.backgroundColor = categoryColor.withAlphaComponent(0.08)
        messageCard.layer.cornerRadius = 16
        messageCard.layer.borderWidth = 1.5
        messageCard.layer.borderColor = categoryColor.withAlphaComponent(0.3).cgColor

        messageIconLabel.text = categoryIcon
        messageIconLabel.font = UIFont.systemFont(ofSize: 36)
        messageIconLabel.textAlignment = .center

        statusMessageLabel.text = result.category.message
        statusMessageLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        // Red for unhealthy, green for normal (as per requirements)
        statusMessageLabel.textColor = result.category.isHealthy
            ? UIColor(red: 0.1, green: 0.72, blue: 0.45, alpha: 1.0)
            : UIColor(red: 0.85, green: 0.2, blue: 0.2, alpha: 1.0)
        statusMessageLabel.textAlignment = .center
        statusMessageLabel.numberOfLines = 0
    }

    private func setupAdviceCard() {
        adviceCard.backgroundColor = .white
        adviceCard.layer.cornerRadius = 16
        applyShadow(to: adviceCard)

        adviceTitleLabel.text = "💡 Recommendation"
        adviceTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        adviceTitleLabel.textColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)

        adviceTextLabel.text = result.category.advice
        adviceTextLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        adviceTextLabel.textColor = UIColor(red: 0.3, green: 0.35, blue: 0.45, alpha: 1.0)
        adviceTextLabel.numberOfLines = 0
        adviceTextLabel.lineBreakMode = .byWordWrapping
    }

    private func setupDetailsCard() {
        detailsCard.backgroundColor = .white
        detailsCard.layer.cornerRadius = 16
        applyShadow(to: detailsCard)

        detailsTitleLabel.text = "📊 Details"
        detailsTitleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        detailsTitleLabel.textColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)

        detailsStack.axis = .vertical
        detailsStack.spacing = 10

        // Detail rows
        let rows: [(String, String)] = [
            ("Name", result.person.name.isEmpty ? "—" : result.person.name),
            ("Age", "\(result.person.age) years"),
            ("Gender", result.person.gender.rawValue),
            ("Weight", "\(String(format: "%.1f", result.person.weightKg)) kg"),
            ("Height", "\(String(format: "%.1f", result.person.heightCm)) cm"),
            ("BMI Range", result.categoryRange)
        ]

        for (title, value) in rows {
            let row = makeDetailRow(title: title, value: value)
            detailsStack.addArrangedSubview(row)
        }
    }

    private func makeDetailRow(title: String, value: String) -> UIView {
        let container = UIView()
        let titleLbl = UILabel()
        let valueLbl = UILabel()
        let separator = UIView()

        titleLbl.text = title
        titleLbl.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        titleLbl.textColor = UIColor(red: 0.55, green: 0.6, blue: 0.7, alpha: 1.0)

        valueLbl.text = value
        valueLbl.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        valueLbl.textColor = UIColor(red: 0.1, green: 0.15, blue: 0.25, alpha: 1.0)
        valueLbl.textAlignment = .right

        separator.backgroundColor = UIColor(red: 0.92, green: 0.94, blue: 0.98, alpha: 1.0)

        [titleLbl, valueLbl, separator].forEach {
            container.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            titleLbl.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            titleLbl.centerYAnchor.constraint(equalTo: container.centerYAnchor),

            valueLbl.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            valueLbl.centerYAnchor.constraint(equalTo: container.centerYAnchor),

            separator.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 0.5),

            container.heightAnchor.constraint(equalToConstant: 36)
        ])

        return container
    }

    private func setupRecalcButton() {
        recalcButton.setTitle("Recalculate", for: .normal)
        recalcButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        recalcButton.setTitleColor(UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0), for: .normal)
        recalcButton.backgroundColor = .white
        recalcButton.layer.cornerRadius = 14
        recalcButton.layer.borderWidth = 2
        recalcButton.layer.borderColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0).cgColor
        applyShadow(to: recalcButton)
        recalcButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
    }

    private func applyShadow(to view: UIView) {
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.07
        view.layer.shadowRadius = 10
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
    }

    // MARK: - Constraints
    private func setupConstraints() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        contentView.addSubview(headerView)
        headerView.addSubview(backButton)
        headerView.addSubview(headerTitle)

        contentView.addSubview(gaugeCard)
        gaugeCard.addSubview(bmiValueLabel)
        gaugeCard.addSubview(bmiTitleLabel)
        gaugeCard.addSubview(categoryBadge)
        categoryBadge.addSubview(categoryLabel)
        gaugeCard.addSubview(gaugeBarBg)
        gaugeBarBg.addSubview(gaugeBarStack)
        gaugeBarBg.addSubview(gaugeIndicator)

        contentView.addSubview(messageCard)
        messageCard.addSubview(messageIconLabel)
        messageCard.addSubview(statusMessageLabel)

        contentView.addSubview(adviceCard)
        adviceCard.addSubview(adviceTitleLabel)
        adviceCard.addSubview(adviceTextLabel)

        contentView.addSubview(detailsCard)
        detailsCard.addSubview(detailsTitleLabel)
        detailsCard.addSubview(detailsStack)

        contentView.addSubview(recalcButton)

        [scrollView, contentView, headerView, backButton, headerTitle,
         gaugeCard, bmiValueLabel, bmiTitleLabel, categoryBadge, categoryLabel,
         gaugeBarBg, gaugeBarStack, gaugeIndicator,
         messageCard, messageIconLabel, statusMessageLabel,
         adviceCard, adviceTitleLabel, adviceTextLabel,
         detailsCard, detailsTitleLabel, detailsStack,
         recalcButton].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }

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

            // Header
            headerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 100),

            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            backButton.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),

            headerTitle.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            headerTitle.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),

            // Gauge Card
            gaugeCard.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            gaugeCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            gaugeCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            bmiValueLabel.topAnchor.constraint(equalTo: gaugeCard.topAnchor, constant: 24),
            bmiValueLabel.centerXAnchor.constraint(equalTo: gaugeCard.centerXAnchor),

            bmiTitleLabel.topAnchor.constraint(equalTo: bmiValueLabel.bottomAnchor, constant: 2),
            bmiTitleLabel.centerXAnchor.constraint(equalTo: gaugeCard.centerXAnchor),

            categoryBadge.topAnchor.constraint(equalTo: bmiTitleLabel.bottomAnchor, constant: 12),
            categoryBadge.centerXAnchor.constraint(equalTo: gaugeCard.centerXAnchor),

            categoryLabel.topAnchor.constraint(equalTo: categoryBadge.topAnchor, constant: 8),
            categoryLabel.bottomAnchor.constraint(equalTo: categoryBadge.bottomAnchor, constant: -8),
            categoryLabel.leadingAnchor.constraint(equalTo: categoryBadge.leadingAnchor, constant: 20),
            categoryLabel.trailingAnchor.constraint(equalTo: categoryBadge.trailingAnchor, constant: -20),

            // Gauge bar
            gaugeBarBg.topAnchor.constraint(equalTo: categoryBadge.bottomAnchor, constant: 20),
            gaugeBarBg.leadingAnchor.constraint(equalTo: gaugeCard.leadingAnchor, constant: 20),
            gaugeBarBg.trailingAnchor.constraint(equalTo: gaugeCard.trailingAnchor, constant: -20),
            gaugeBarBg.heightAnchor.constraint(equalToConstant: 12),
            gaugeBarBg.bottomAnchor.constraint(equalTo: gaugeCard.bottomAnchor, constant: -28),

            gaugeBarStack.topAnchor.constraint(equalTo: gaugeBarBg.topAnchor),
            gaugeBarStack.bottomAnchor.constraint(equalTo: gaugeBarBg.bottomAnchor),
            gaugeBarStack.leadingAnchor.constraint(equalTo: gaugeBarBg.leadingAnchor),
            gaugeBarStack.trailingAnchor.constraint(equalTo: gaugeBarBg.trailingAnchor),

            gaugeIndicator.centerYAnchor.constraint(equalTo: gaugeBarBg.centerYAnchor),
            gaugeIndicator.widthAnchor.constraint(equalToConstant: 14),
            gaugeIndicator.heightAnchor.constraint(equalToConstant: 14),

            // Message Card
            messageCard.topAnchor.constraint(equalTo: gaugeCard.bottomAnchor, constant: 12),
            messageCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            messageCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            messageIconLabel.topAnchor.constraint(equalTo: messageCard.topAnchor, constant: 20),
            messageIconLabel.centerXAnchor.constraint(equalTo: messageCard.centerXAnchor),

            statusMessageLabel.topAnchor.constraint(equalTo: messageIconLabel.bottomAnchor, constant: 8),
            statusMessageLabel.leadingAnchor.constraint(equalTo: messageCard.leadingAnchor, constant: 16),
            statusMessageLabel.trailingAnchor.constraint(equalTo: messageCard.trailingAnchor, constant: -16),
            statusMessageLabel.bottomAnchor.constraint(equalTo: messageCard.bottomAnchor, constant: -20),

            // Advice Card
            adviceCard.topAnchor.constraint(equalTo: messageCard.bottomAnchor, constant: 12),
            adviceCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            adviceCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            adviceTitleLabel.topAnchor.constraint(equalTo: adviceCard.topAnchor, constant: 18),
            adviceTitleLabel.leadingAnchor.constraint(equalTo: adviceCard.leadingAnchor, constant: 18),

            adviceTextLabel.topAnchor.constraint(equalTo: adviceTitleLabel.bottomAnchor, constant: 8),
            adviceTextLabel.leadingAnchor.constraint(equalTo: adviceCard.leadingAnchor, constant: 18),
            adviceTextLabel.trailingAnchor.constraint(equalTo: adviceCard.trailingAnchor, constant: -18),
            adviceTextLabel.bottomAnchor.constraint(equalTo: adviceCard.bottomAnchor, constant: -18),

            // Details Card
            detailsCard.topAnchor.constraint(equalTo: adviceCard.bottomAnchor, constant: 12),
            detailsCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            detailsCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            detailsTitleLabel.topAnchor.constraint(equalTo: detailsCard.topAnchor, constant: 18),
            detailsTitleLabel.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 18),

            detailsStack.topAnchor.constraint(equalTo: detailsTitleLabel.bottomAnchor, constant: 12),
            detailsStack.leadingAnchor.constraint(equalTo: detailsCard.leadingAnchor, constant: 18),
            detailsStack.trailingAnchor.constraint(equalTo: detailsCard.trailingAnchor, constant: -18),
            detailsStack.bottomAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: -18),

            // Recalculate button
            recalcButton.topAnchor.constraint(equalTo: detailsCard.bottomAnchor, constant: 20),
            recalcButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            recalcButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            recalcButton.heightAnchor.constraint(equalToConstant: 54),
            recalcButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
        ])

        // Position indicator on gauge bar after layout
        DispatchQueue.main.async {
            self.positionGaugeIndicator()
        }
    }

    // MARK: - Gauge Indicator Position
    private func positionGaugeIndicator() {
        let bmi = result.bmiValue
        let barWidth = gaugeBarBg.bounds.width
        guard barWidth > 0 else { return }

        // Map BMI (10...40+) to 0...1 fraction along the bar
        let clampedBMI = max(10.0, min(bmi, 40.0))
        let fraction = (clampedBMI - 10.0) / 30.0

        let x = barWidth * CGFloat(fraction)
        gaugeIndicator.center = CGPoint(x: x, y: gaugeBarBg.bounds.height / 2)
    }

    // MARK: - Animations
    private func animateIn() {
        let cards = [gaugeCard, messageCard, adviceCard, detailsCard, recalcButton]
        cards.forEach {
            $0.alpha = 0
            $0.transform = CGAffineTransform(translationX: 0, y: 30)
        }

        for (i, card) in cards.enumerated() {
            UIView.animate(withDuration: 0.5, delay: Double(i) * 0.1 + 0.1,
                           usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5) {
                card.alpha = 1
                card.transform = .identity
            }
        }
    }

    // MARK: - Actions
    @objc private func backTapped() {
        dismiss(animated: true)
    }
}
