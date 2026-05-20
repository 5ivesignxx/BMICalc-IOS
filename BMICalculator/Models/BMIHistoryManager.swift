import Foundation

// MARK: - BMI History Entry (Codable for persistence)
struct BMIHistoryEntry: Codable {
    let id: UUID
    let name: String
    let age: Int
    let gender: String
    let weightKg: Double
    let heightCm: Double
    let bmiValue: Double
    let categoryRaw: String   // store raw string of category
    let date: Date

    init(result: BMIResult) {
        self.id = UUID()
        self.name = result.person.name
        self.age = result.person.age
        self.gender = result.person.gender.rawValue
        self.weightKg = result.person.weightKg
        self.heightCm = result.person.heightCm
        self.bmiValue = result.bmiValue
        self.categoryRaw = result.category.message
        self.date = Date()
    }

    var formattedBMI: String { String(format: "%.1f", bmiValue) }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }

    var isHealthy: Bool { categoryRaw == BMICategory.normal.message }
}

// MARK: - History Manager (Singleton)
final class BMIHistoryManager {
    static let shared = BMIHistoryManager()
    private init() {}

    private let key = "bmi_history_entries"
    private let maxEntries = 20

    // MARK: - Save
    func save(result: BMIResult) {
        var entries = loadAll()
        let entry = BMIHistoryEntry(result: result)
        entries.insert(entry, at: 0)
        if entries.count > maxEntries { entries = Array(entries.prefix(maxEntries)) }
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    // MARK: - Load All
    func loadAll() -> [BMIHistoryEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([BMIHistoryEntry].self, from: data) else {
            return []
        }
        return entries
    }

    // MARK: - Clear
    func clearAll() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}
