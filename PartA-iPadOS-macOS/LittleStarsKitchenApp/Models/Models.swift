// Models.swift
// LittleStars Kitchen – SwiftData @Model classes

import Foundation
import SwiftData

// MARK: - MealPlan
@Model
final class MealPlan {
    var id: UUID
    var weekStartDate: Date  // Monday of the represented week

    @Relationship(deleteRule: .cascade)
    var days: [DayPlan]

    init(id: UUID = UUID(), weekStartDate: Date) {
        self.id = id
        self.weekStartDate = weekStartDate
        self.days = []
    }

    var weekLabel: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        let end = Calendar.current.date(byAdding: .day, value: 4, to: weekStartDate) ?? weekStartDate
        return "\(f.string(from: weekStartDate)) – \(f.string(from: end))"
    }
}

// MARK: - DayPlan
@Model
final class DayPlan {
    var id: UUID
    var dayOfWeekRaw: String

    @Relationship(deleteRule: .cascade)
    var mealSlots: [MealSlot]

    var mealPlan: MealPlan?

    init(id: UUID = UUID(), dayOfWeek: DayOfWeek) {
        self.id = id
        self.dayOfWeekRaw = dayOfWeek.rawValue
        self.mealSlots = []
    }

    var dayOfWeek: DayOfWeek {
        DayOfWeek(rawValue: dayOfWeekRaw) ?? .monday
    }

    var sortedSlots: [MealSlot] {
        mealSlots.sorted { $0.mealType.sortOrder < $1.mealType.sortOrder }
    }
}

// MARK: - MealSlot
@Model
final class MealSlot {
    var id: UUID
    var mealTypeRaw: String
    var scheduledTime: Date

    @Relationship(deleteRule: .cascade)
    var dishes: [Dish]

    var dayPlan: DayPlan?

    init(id: UUID = UUID(), mealType: MealType, scheduledTime: Date) {
        self.id = id
        self.mealTypeRaw = mealType.rawValue
        self.scheduledTime = scheduledTime
        self.dishes = []
    }

    var mealType: MealType {
        MealType(rawValue: mealTypeRaw) ?? .lunch
    }

    var allDeclaredAllergens: [String] {
        dishes.flatMap { $0.declaredAllergens }.removingDuplicates()
    }

    var hasAllergens: Bool { !allDeclaredAllergens.isEmpty }
}

// MARK: - Dish
@Model
final class Dish {
    var id: UUID
    var name: String
    var declaredAllergens: [String]
    var nutritionalTagRaws: [String]
    var substituteNote: String?

    var mealSlot: MealSlot?

    init(
        id: UUID = UUID(),
        name: String,
        declaredAllergens: [String] = [],
        nutritionalTags: [NutritionalTag] = [],
        substituteNote: String? = nil
    ) {
        self.id = id
        self.name = name
        self.declaredAllergens = declaredAllergens
        self.nutritionalTagRaws = nutritionalTags.map { $0.rawValue }
        self.substituteNote = substituteNote
    }

    var nutritionalTags: [NutritionalTag] {
        nutritionalTagRaws.compactMap { NutritionalTag(rawValue: $0) }
    }

    func conflictsWithSession(_ entries: [AllergenSessionEntry]) -> [AllergenSessionEntry] {
        let dishAllergens = declaredAllergens.map { $0.lowercased() }
        return entries.filter { entry in
            dishAllergens.contains(entry.allergenName.lowercased())
        }
    }
}

// MARK: - PrepLog
@Model
final class PrepLog {
    var id: UUID
    var mealSlotID: UUID
    var date: Date
    var statusRaw: String
    var preparedDishNames: [String]
    var notes: String?
    var servedAt: Date?

    @Relationship(deleteRule: .cascade)
    var substitutions: [DishSubstitution]

    init(
        id: UUID = UUID(),
        mealSlotID: UUID,
        date: Date = Date(),
        status: PrepStatus = .notStarted,
        preparedDishNames: [String] = [],
        notes: String? = nil
    ) {
        self.id = id
        self.mealSlotID = mealSlotID
        self.date = date
        self.statusRaw = status.rawValue
        self.preparedDishNames = preparedDishNames
        self.notes = notes
        self.substitutions = []
    }

    var status: PrepStatus {
        get { PrepStatus(rawValue: statusRaw) ?? .notStarted }
        set { statusRaw = newValue.rawValue }
    }

    var isComplete: Bool { status == .served }

    var hasDishPrepared: Bool { !preparedDishNames.isEmpty }
}

// MARK: - DishSubstitution
@Model
final class DishSubstitution {
    var id: UUID
    var originalDishName: String
    var substituteDishName: String
    var reason: String

    var prepLog: PrepLog?

    init(
        id: UUID = UUID(),
        originalDishName: String,
        substituteDishName: String,
        reason: String
    ) {
        self.id = id
        self.originalDishName = originalDishName
        self.substituteDishName = substituteDishName
        self.reason = reason
    }
}

// MARK: - AllergenSessionEntry
@Model
final class AllergenSessionEntry {
    var id: UUID
    var childFirstName: String   // First name ONLY — GDPR data minimisation
    var allergenName: String
    var severityRaw: String
    var applicableMealTypeRaws: [String]

    init(
        id: UUID = UUID(),
        childFirstName: String,
        allergenName: String,
        severity: AllergenSeverity,
        applicableMealTypes: [MealType]
    ) {
        self.id = id
        self.childFirstName = childFirstName
        self.allergenName = allergenName
        self.severityRaw = severity.rawValue
        self.applicableMealTypeRaws = applicableMealTypes.map { $0.rawValue }
    }

    var severity: AllergenSeverity {
        AllergenSeverity(rawValue: severityRaw) ?? .intolerance
    }

    var applicableMealTypes: [MealType] {
        applicableMealTypeRaws.compactMap { MealType(rawValue: $0) }
    }

    func applies(to mealType: MealType) -> Bool {
        applicableMealTypes.contains(mealType)
    }
}

// MARK: - Array helpers
extension Array where Element: Hashable {
    nonisolated func removingDuplicates() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
