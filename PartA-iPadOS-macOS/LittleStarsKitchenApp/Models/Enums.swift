// Enums.swift
// LittleStars Kitchen – All enumerations

import SwiftUI

// MARK: - Day of Week
enum DayOfWeek: String, Codable, CaseIterable {
    case monday    = "Monday"
    case tuesday   = "Tuesday"
    case wednesday = "Wednesday"
    case thursday  = "Thursday"
    case friday    = "Friday"

    var short: String { String(rawValue.prefix(3)) }

    /// Set to a specific day to override the real date (demo/mock use only). Set to nil to use real date.
    static var mockDay: DayOfWeek? = .friday

    /// Returns the DayOfWeek matching today, or nil if weekend.
    /// When launched with -UITestWeekday, always returns .monday so UI tests
    /// have a deterministic weekday regardless of when they run.
    static var today: DayOfWeek? {
        if let mock = mockDay { return mock }
        if CommandLine.arguments.contains("-UITestWeekday") { return .monday }
        let weekday = Calendar.current.component(.weekday, from: Date())
        switch weekday {
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        default: return nil
        }
    }

    nonisolated var sortOrder: Int {
        switch self {
        case .monday: return 0; case .tuesday: return 1; case .wednesday: return 2
        case .thursday: return 3; case .friday: return 4
        }
    }
}

// MARK: - Meal Type
enum MealType: String, Codable, CaseIterable {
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

    var color: Color {
        switch self {
        case .breakfast:      return Color("AccentOrange")
        case .morningSnack:   return Color.green
        case .lunch:          return Color("AccentBlue")
        case .afternoonSnack: return Color.purple
        }
    }

    var scheduledHour: Int {
        switch self {
        case .breakfast: return 8
        case .morningSnack: return 10
        case .lunch: return 12
        case .afternoonSnack: return 15
        }
    }

    nonisolated var sortOrder: Int {
        switch self {
        case .breakfast: return 0; case .morningSnack: return 1
        case .lunch: return 2; case .afternoonSnack: return 3
        }
    }
}

// MARK: - Prep Status
enum PrepStatus: String, Codable, CaseIterable {
    case notStarted     = "Not Started"
    case inPreparation  = "In Preparation"
    case prepared       = "Prepared"
    case served         = "Served"

    var color: Color {
        switch self {
        case .notStarted:    return Color("TextSecondary")
        case .inPreparation: return Color("WarningOrange")
        case .prepared:      return Color.teal
        case .served:        return Color("SuccessGreen")
        }
    }

    var icon: String {
        switch self {
        case .notStarted:    return "circle"
        case .inPreparation: return "flame.fill"
        case .prepared:      return "checkmark.circle.fill"
        case .served:        return "checkmark.seal.fill"
        }
    }
}

// MARK: - Allergen Severity
enum AllergenSeverity: String, Codable, CaseIterable {
    case intolerance  = "Intolerance"
    case allergy      = "Allergy"
    case anaphylactic = "Anaphylactic"

    var color: Color {
        switch self {
        case .intolerance:  return Color("WarningOrange")
        case .allergy:      return Color.orange
        case .anaphylactic: return Color("DangerRed")
        }
    }

    nonisolated var sortOrder: Int {
        switch self {
        case .anaphylactic: return 0; case .allergy: return 1; case .intolerance: return 2
        }
    }
}

// MARK: - Nutritional Tag
enum NutritionalTag: String, Codable, CaseIterable {
    case oilyFish   = "Oily Fish"
    case redMeat    = "Red Meat"
    case dairy      = "Dairy"
    case fruit      = "Fruit"
    case vegetable  = "Vegetable"
    case glutenFree = "Gluten Free"
    case wholeGrain = "Whole Grain"
    case legume     = "Legume"
    case egg        = "Egg"

    var color: Color {
        switch self {
        case .oilyFish:   return Color.teal
        case .redMeat:    return Color.red
        case .dairy:      return Color.blue
        case .fruit:      return Color.orange
        case .vegetable:  return Color.green
        case .glutenFree: return Color.purple
        case .wholeGrain: return Color("AccentOrange")
        case .legume:     return Color.brown
        case .egg:        return Color.yellow
        }
    }

    var icon: String {
        switch self {
        case .oilyFish:   return "fish.fill"
        case .redMeat:    return "fork.knife"
        case .dairy:      return "cup.and.saucer.fill"
        case .fruit:      return "apple.logo"
        case .vegetable:  return "leaf.fill"
        case .glutenFree: return "xmark.circle.fill"
        case .wholeGrain: return "circle.hexagongrid.fill"
        case .legume:     return "circle.fill"
        case .egg:        return "oval.fill"
        }
    }
}

// MARK: - UK 14 Major Allergens
enum MajorAllergen: String, CaseIterable {
    case celery      = "Celery"
    case gluten      = "Cereals containing Gluten"
    case crustaceans = "Crustaceans"
    case eggs        = "Eggs"
    case fish        = "Fish"
    case lupin       = "Lupin"
    case milk        = "Milk"
    case molluscs    = "Molluscs"
    case mustard     = "Mustard"
    case nuts        = "Tree Nuts"
    case peanuts     = "Peanuts"
    case sesame      = "Sesame"
    case soya        = "Soya"
    case sulphites   = "Sulphur Dioxide / Sulphites"
}
