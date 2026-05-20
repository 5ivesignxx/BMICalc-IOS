import Foundation

// MARK: - BMI Category Enum
enum BMICategory {
    case underweight
    case normal
    case overweight
    case obese

    var message: String {
        switch self {
        case .underweight:
            return "You are Underweight"
        case .normal:
            return "Your Weight is Normal"
        case .overweight:
            return "You are Overweight"
        case .obese:
            return "You are Obese"
        }
    }

    var advice: String {
        switch self {
        case .underweight:
            return "Consider consulting a nutritionist to develop a healthy weight-gain plan with balanced meals and strength training."
        case .normal:
            return "Great job! Maintain your healthy lifestyle with regular exercise and a balanced diet."
        case .overweight:
            return "Consider adopting a balanced diet and increasing physical activity. Consult your doctor for personalized guidance."
        case .obese:
            return "Please consult a healthcare professional for a medically supervised weight management program."
        }
    }

    var isHealthy: Bool {
        return self == .normal
    }
}

// MARK: - Gender Enum
enum Gender: String {
    case male = "Male"
    case female = "Female"
}

// MARK: - BMI Person Class (OOP)
class BMIPerson {
    // MARK: Properties
    var name: String
    var age: Int
    var gender: Gender
    var weightKg: Double
    var heightCm: Double

    // MARK: Computed Properties
    var heightM: Double {
        return heightCm / 100.0
    }

    // MARK: Initializer
    init(name: String = "", age: Int, gender: Gender, weightKg: Double, heightCm: Double) {
        self.name = name
        self.age = age
        self.gender = gender
        self.weightKg = weightKg
        self.heightCm = heightCm
    }

    // MARK: - BMI Calculation Method
    func calculateBMI() -> Double {
        guard heightM > 0 else { return 0 }
        let bmi = weightKg / (heightM * heightM)
        return (bmi * 10).rounded() / 10  // Round to 1 decimal
    }

    // MARK: - BMI Category Method
    func getBMICategory() -> BMICategory {
        let bmi = calculateBMI()

        switch bmi {
        case ..<18.5:
            return .underweight
        case 18.5..<25.0:
            return .normal
        case 25.0..<30.0:
            return .overweight
        default:
            return .obese
        }
    }

    // MARK: - BMI Result Summary
    func getBMIResult() -> BMIResult {
        let bmi = calculateBMI()
        let category = getBMICategory()
        return BMIResult(
            bmiValue: bmi,
            category: category,
            person: self
        )
    }
}

// MARK: - BMI Result Model
struct BMIResult {
    let bmiValue: Double
    let category: BMICategory
    let person: BMIPerson

    var formattedBMI: String {
        return String(format: "%.1f", bmiValue)
    }

    var categoryRange: String {
        switch category {
        case .underweight: return "Below 18.5"
        case .normal:      return "18.5 – 24.9"
        case .overweight:  return "25.0 – 29.9"
        case .obese:       return "30.0 and above"
        }
    }
}
