import UIKit

class HistoryViewController: UIViewController {

    // MARK: - Properties
    private var entries: [BMIHistoryEntry] = []

    // MARK: - UI
    private let headerView   = UIView()
    private let backButton   = UIButton(type: .system)
    private let titleLabel   = UILabel()
    private let clearButton  = UIButton(type: .system)
    private let tableView    = UITableView(frame: .zero, style: .plain)
    private let emptyLabel   = UILabel()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        loadEntries()
    }

    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.97, blue: 1.0, alpha: 1.0)

        // Header
        headerView.backgroundColor = UIColor(red: 0.18, green: 0.38, blue: 0.78, alpha: 1.0)

        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .white
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        titleLabel.text = "History"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white

        clearButton.setTitle("Clear", for: .normal)
        clearButton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        clearButton.setTitleColor(UIColor(white: 1, alpha: 0.85), for: .normal)
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)

        // Table
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.register(HistoryCell.self, forCellReuseIdentifier: HistoryCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 20, right: 0)

        // Empty state
        emptyLabel.text = "No calculations yet.\nGo calculate your BMI! 💪"
        emptyLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        emptyLabel.textColor = UIColor(red: 0.6, green: 0.65, blue: 0.75, alpha: 1.0)
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.isHidden = true
    }

    private func setupConstraints() {
        [headerView, tableView, emptyLabel].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [backButton, titleLabel, clearButton].forEach {
            headerView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 100),

            backButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            backButton.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16),
            backButton.widthAnchor.constraint(equalToConstant: 40),
            backButton.heightAnchor.constraint(equalToConstant: 40),

            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),

            clearButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -18),
            clearButton.centerYAnchor.constraint(equalTo: backButton.centerYAnchor),

            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func loadEntries() {
        entries = BMIHistoryManager.shared.loadAll()
        emptyLabel.isHidden = !entries.isEmpty
        tableView.reloadData()
    }

    // MARK: - Actions
    @objc private func backTapped() { dismiss(animated: true) }

    @objc private func clearTapped() {
        guard !entries.isEmpty else { return }
        let alert = UIAlertController(title: "Clear History",
                                      message: "Are you sure you want to delete all BMI records?",
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear All", style: .destructive) { _ in
            BMIHistoryManager.shared.clearAll()
            self.loadEntries()
        })
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource & Delegate
extension HistoryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return entries.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: HistoryCell.reuseID, for: indexPath) as! HistoryCell
        cell.configure(with: entries[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }

    // Swipe to delete
    func tableView(_ tableView: UITableView,
                   commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            var all = BMIHistoryManager.shared.loadAll()
            all.remove(at: indexPath.row)
            if let data = try? JSONEncoder().encode(all) {
                UserDefaults.standard.set(data, forKey: "bmi_history_entries")
            }
            entries.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            emptyLabel.isHidden = !entries.isEmpty
        }
    }
}

// MARK: - HistoryCell
final class HistoryCell: UITableViewCell {
    static let reuseID = "HistoryCell"

    private let card        = UIView()
    private let bmiLabel    = UILabel()
    private let nameLabel   = UILabel()
    private let dateLabel   = UILabel()
    private let categoryPill = UIView()
    private let categoryLbl = UILabel()
    private let dot         = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        setupCell()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func setupCell() {
        card.backgroundColor = .white
        card.layer.cornerRadius = 14
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.06
        card.layer.shadowRadius = 8
        card.layer.shadowOffset = CGSize(width: 0, height: 2)

        bmiLabel.font = UIFont.systemFont(ofSize: 26, weight: .heavy)
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        nameLabel.textColor = UIColor(red: 0.2, green: 0.25, blue: 0.35, alpha: 1.0)

        dateLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        dateLabel.textColor = UIColor(red: 0.6, green: 0.65, blue: 0.75, alpha: 1.0)

        categoryPill.layer.cornerRadius = 10
        categoryLbl.font = UIFont.systemFont(ofSize: 11, weight: .bold)

        dot.layer.cornerRadius = 4

        [card, bmiLabel, nameLabel, dateLabel, categoryPill, categoryLbl, dot].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        contentView.addSubview(card)
        [bmiLabel, dot, nameLabel, dateLabel, categoryPill].forEach { card.addSubview($0) }
        categoryPill.addSubview(categoryLbl)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            bmiLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            bmiLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            bmiLabel.widthAnchor.constraint(equalToConstant: 64),

            dot.leadingAnchor.constraint(equalTo: bmiLabel.trailingAnchor, constant: 0),
            dot.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            dot.widthAnchor.constraint(equalToConstant: 1),
            dot.heightAnchor.constraint(equalToConstant: 40),

            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            nameLabel.leadingAnchor.constraint(equalTo: dot.trailingAnchor, constant: 14),
            nameLabel.trailingAnchor.constraint(equalTo: categoryPill.leadingAnchor, constant: -8),

            dateLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            dateLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),

            categoryPill.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            categoryPill.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),

            categoryLbl.topAnchor.constraint(equalTo: categoryPill.topAnchor, constant: 5),
            categoryLbl.bottomAnchor.constraint(equalTo: categoryPill.bottomAnchor, constant: -5),
            categoryLbl.leadingAnchor.constraint(equalTo: categoryPill.leadingAnchor, constant: 10),
            categoryLbl.trailingAnchor.constraint(equalTo: categoryPill.trailingAnchor, constant: -10),
        ])
    }

    func configure(with entry: BMIHistoryEntry) {
        let color: UIColor = entry.isHealthy
            ? UIColor(red: 0.1, green: 0.72, blue: 0.45, alpha: 1.0)
            : UIColor(red: 0.85, green: 0.2, blue: 0.2, alpha: 1.0)

        bmiLabel.text = entry.formattedBMI
        bmiLabel.textColor = color
        nameLabel.text = entry.name.isEmpty ? "Anonymous" : entry.name
        dateLabel.text = entry.formattedDate
        categoryLbl.text = entry.categoryRaw
        categoryLbl.textColor = color
        categoryPill.backgroundColor = color.withAlphaComponent(0.1)
        dot.backgroundColor = UIColor(red: 0.9, green: 0.92, blue: 0.97, alpha: 1.0)
    }
}
