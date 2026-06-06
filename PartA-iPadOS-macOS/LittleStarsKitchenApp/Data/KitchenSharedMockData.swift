// KitchenSharedMockData.swift
// LittleStars Kitchen – Shared mock-data structs for iOS/macOS and visionOS.
// PHYSICAL COPY: This file is duplicated verbatim into KitchenVision/.
// GDPR: staffFirstName stores first name ONLY.

import Foundation

// MARK: - Preparation Status
enum PreparationStatus: String, CaseIterable, Codable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case completed  = "Completed"
}

// MARK: - Meal Service
enum MealService: String, CaseIterable, Codable {
    case breakfast      = "Breakfast"
    case morningSnack   = "Morning Snack"
    case lunch          = "Lunch"
    case afternoonSnack = "Afternoon Snack"

    var icon: String {
        switch self {
        case .breakfast:      return "sun.horizon.fill"
        case .morningSnack:   return "apple.logo"
        case .lunch:          return "fork.knife"
        case .afternoonSnack: return "cup.and.saucer.fill"
        }
    }

    var scheduledHour: Int {
        switch self {
        case .breakfast: return 8; case .morningSnack: return 10
        case .lunch: return 12; case .afternoonSnack: return 15
        }
    }
}

// MARK: - Mock Structs
struct MockDish: Identifiable {
    let id = UUID()
    let name: String
    let ingredientCount: Int
    var preparationStatus: PreparationStatus
    let mealService: MealService
}

struct MockNutritionalLog: Identifiable {
    let id = UUID()
    let date: Date
    let mealService: MealService
    let caloriesServed: Int
    let oilyFishServed: Bool
    let freshFruitOrVegServed: Bool
    let dairyServed: Bool
    let meetsGuidelines: Bool
    let staffFirstName: String   // First name ONLY — GDPR data minimisation
}

struct MockPrepLog: Identifiable {
    let id = UUID()
    let dishName: String
    let preparedAt: Date
    let staffNote: String
    let isOnTime: Bool
}

// MARK: - Static Mock Data
struct KitchenSharedMockData {

    // MARK: Dishes — at least 8, covering all meal services
    static let dishes: [MockDish] = [
        MockDish(name: "Porridge with Banana",          ingredientCount: 3,  preparationStatus: .completed,  mealService: .breakfast),
        MockDish(name: "Wholegrain Toast",              ingredientCount: 2,  preparationStatus: .inProgress, mealService: .breakfast),
        MockDish(name: "Apple Slices",                  ingredientCount: 1,  preparationStatus: .notStarted, mealService: .morningSnack),
        MockDish(name: "Salmon Fishcakes",              ingredientCount: 7,  preparationStatus: .notStarted, mealService: .lunch),
        MockDish(name: "Garden Peas",                   ingredientCount: 1,  preparationStatus: .notStarted, mealService: .lunch),
        MockDish(name: "Sweet Potato Mash",             ingredientCount: 2,  preparationStatus: .notStarted, mealService: .lunch),
        MockDish(name: "Yoghurt with Mixed Berries",    ingredientCount: 3,  preparationStatus: .notStarted, mealService: .afternoonSnack),
        MockDish(name: "Breadsticks with Hummus",       ingredientCount: 4,  preparationStatus: .completed,  mealService: .morningSnack),
        MockDish(name: "Chicken with Roast Vegetables", ingredientCount: 6,  preparationStatus: .inProgress, mealService: .lunch),
        MockDish(name: "Cheese and Crackers",           ingredientCount: 3,  preparationStatus: .notStarted, mealService: .afternoonSnack),
    ]

    // MARK: Nutritional Logs — 28 across 7 days (4 services/day), ≥3 oily fish days
    static let nutritionalLogs: [MockNutritionalLog] = {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())

        func d(_ offset: Int) -> Date {
            cal.date(byAdding: .day, value: -offset, to: today) ?? today
        }

        // oilyFish on days 0 (today), 2, 4 at lunch → 3 distinct oily-fish days
        let rawLogs: [(Int, MealService, Int, Bool, Bool, Bool, String)] = [
            // (daysAgo, service, calories, oilyFish, freshProduce, dairy, staffFirstName)
            // Day 0
            (0, .breakfast,      350, false, true,  true,  "Priya"),
            (0, .morningSnack,   120, false, true,  false, "Priya"),
            (0, .lunch,          480, true,  true,  false, "Jordan"),
            (0, .afternoonSnack, 180, false, false, true,  "Jordan"),
            // Day 1
            (1, .breakfast,      320, false, false, true,  "Sam"),
            (1, .morningSnack,   110, false, true,  false, "Sam"),
            (1, .lunch,          510, false, true,  false, "Alex"),
            (1, .afternoonSnack, 190, false, true,  true,  "Alex"),
            // Day 2
            (2, .breakfast,      340, false, true,  true,  "Priya"),
            (2, .morningSnack,   130, false, true,  false, "Priya"),
            (2, .lunch,          495, true,  true,  false, "Jordan"),
            (2, .afternoonSnack, 175, false, false, true,  "Jordan"),
            // Day 3
            (3, .breakfast,      360, false, false, true,  "Sam"),
            (3, .morningSnack,   115, false, true,  false, "Sam"),
            (3, .lunch,          520, false, true,  false, "Alex"),
            (3, .afternoonSnack, 185, false, true,  true,  "Alex"),
            // Day 4
            (4, .breakfast,      330, false, true,  true,  "Priya"),
            (4, .morningSnack,   125, false, true,  false, "Priya"),
            (4, .lunch,          505, true,  true,  false, "Jordan"),
            (4, .afternoonSnack, 170, false, false, true,  "Jordan"),
            // Day 5
            (5, .breakfast,      310, false, false, true,  "Sam"),
            (5, .morningSnack,   100, false, true,  false, "Sam"),
            (5, .lunch,          475, false, true,  false, "Alex"),
            (5, .afternoonSnack, 195, false, true,  true,  "Alex"),
            // Day 6
            (6, .breakfast,      345, false, true,  true,  "Priya"),
            (6, .morningSnack,   135, false, true,  false, "Priya"),
            (6, .lunch,          490, false, true,  false, "Jordan"),
            (6, .afternoonSnack, 180, false, false, true,  "Jordan"),
        ]

        return rawLogs.map { (days, service, cal_, oily, fresh, dairy, name) in
            let meets = cal_ > 0 && fresh
            return MockNutritionalLog(
                date: d(days),
                mealService: service,
                caloriesServed: cal_,
                oilyFishServed: oily,
                freshFruitOrVegServed: fresh,
                dairyServed: dairy,
                meetsGuidelines: meets,
                staffFirstName: name
            )
        }
    }()

    // MARK: Prep Logs — at least 10, across 2 weeks, mix of isOnTime
    static let prepLogs: [MockPrepLog] = {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        func prep(_ daysAgo: Int, hour: Int, minute: Int) -> Date {
            var d = cal.date(byAdding: .day, value: -daysAgo, to: today) ?? today
            d = cal.date(bySettingHour: hour, minute: minute, second: 0, of: d) ?? d
            return d
        }
        return [
            MockPrepLog(dishName: "Salmon Fishcakes",          preparedAt: prep(0, hour: 11, minute: 45), staffNote: "Cooked from fresh", isOnTime: true),
            MockPrepLog(dishName: "Porridge with Banana",       preparedAt: prep(0, hour: 7, minute: 55),  staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Chicken with Roast Veg",    preparedAt: prep(1, hour: 12, minute: 15), staffNote: "Ran 15 min late",  isOnTime: false),
            MockPrepLog(dishName: "Yoghurt with Berries",       preparedAt: prep(1, hour: 14, minute: 50), staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Beef Stew",                  preparedAt: prep(2, hour: 12, minute: 5),  staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Scrambled Eggs on Toast",    preparedAt: prep(3, hour: 8, minute: 10),  staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Pasta Bolognese",            preparedAt: prep(4, hour: 12, minute: 30), staffNote: "Substituted beef", isOnTime: false),
            MockPrepLog(dishName: "Weetabix with Warm Milk",    preparedAt: prep(7, hour: 7, minute: 58),  staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Cheese and Vegetable Quesadilla", preparedAt: prep(8, hour: 12, minute: 0), staffNote: "", isOnTime: true),
            MockPrepLog(dishName: "Breadsticks with Hummus",    preparedAt: prep(9, hour: 10, minute: 20), staffNote: "",                 isOnTime: true),
            MockPrepLog(dishName: "Garden Peas",                preparedAt: prep(10, hour: 11, minute: 40), staffNote: "",                isOnTime: true),
            MockPrepLog(dishName: "Banana with Milk",           preparedAt: prep(11, hour: 15, minute: 5), staffNote: "Late delivery",   isOnTime: false),
        ]
    }()

    // MARK: Helpers
    static var todaysFirstMealService: MealService {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<9:  return .breakfast
        case 9..<11: return .morningSnack
        case 11..<15: return .lunch
        default:     return .afternoonSnack
        }
    }

    static var allergenAlertCount: Int { 8 }

    static var yesterdayCompliancePercentage: Int {
        let yesterdayLogs = nutritionalLogs.filter {
            Calendar.current.isDateInYesterday($0.date)
        }
        guard !yesterdayLogs.isEmpty else { return 72 }
        let met = yesterdayLogs.filter { $0.meetsGuidelines }.count
        return Int(Double(met) / Double(yesterdayLogs.count) * 100)
    }

    static var dishesToPrepCount: Int {
        dishes.filter { $0.preparationStatus != .completed }.count
    }

    static var oilyFishDaysThisWeek: Int {
        let cal = Calendar.current
        let startOfWeek = cal.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let oilyDays = Set(
            nutritionalLogs
                .filter { $0.oilyFishServed && $0.date >= startOfWeek }
                .map { cal.startOfDay(for: $0.date) }
        )
        return oilyDays.count
    }
}
