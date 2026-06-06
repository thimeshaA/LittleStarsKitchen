// ViewModels.swift
// LittleStars Kitchen – ViewModels (MVVM)

import Foundation
import SwiftData
import SwiftUI

// MARK: - MealPlanViewModel
@MainActor
@Observable
class MealPlanViewModel {

    var selectedDay: DayOfWeek = DayOfWeek.today ?? .monday

    // Returns the DayPlan for the selected day from all plans
    func dayPlan(from plans: [MealPlan]) -> DayPlan? {
        plans.first?.days.first { $0.dayOfWeek == selectedDay }
    }

    // Returns today's DayPlan
    func todayPlan(from plans: [MealPlan]) -> DayPlan? {
        guard let today = DayOfWeek.today else { return nil }
        return plans.first?.days.first { $0.dayOfWeek == today }
    }

    // Next upcoming meal slot based on current time
    func nextMealSlot(from plans: [MealPlan]) -> MealSlot? {
        guard let today = todayPlan(from: plans) else { return nil }
        let now = Date()
        return today.sortedSlots.first { $0.scheduledTime > now }
            ?? today.sortedSlots.last
    }

    // Weekly nutritional summary
    func weeklyOilyFishCount(from plans: [MealPlan]) -> Int {
        allDishes(from: plans).filter { $0.nutritionalTags.contains(.oilyFish) }.count
    }

    func weeklyRedMeatCount(from plans: [MealPlan]) -> Int {
        allDishes(from: plans).filter { $0.nutritionalTags.contains(.redMeat) }.count
    }

    func weeklyFruitVegCount(from plans: [MealPlan]) -> Int {
        allDishes(from: plans).filter {
            $0.nutritionalTags.contains(.fruit) || $0.nutritionalTags.contains(.vegetable)
        }.count
    }

    private func allDishes(from plans: [MealPlan]) -> [Dish] {
        plans.flatMap { $0.days }.flatMap { $0.mealSlots }.flatMap { $0.dishes }
    }

    var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning, Chef!"
        case 12..<14: return "Lunch service time!"
        case 14..<17: return "Afternoon prep time"
        default: return "Good evening"
        }
    }

    var formattedSelectedDay: String {
        guard let today = DayOfWeek.today else { return selectedDay.rawValue }
        return selectedDay == today ? "Today (\(selectedDay.rawValue))" : selectedDay.rawValue
    }
}

// MARK: - PrepLogViewModel
@MainActor
@Observable
class PrepLogViewModel {

    var showPrepForm: Bool = false
    var selectedSlotID: UUID? = nil
    var preparedDishNames: Set<String> = []
    var notes: String = ""
    var substitutions: [SubstitutionDraft] = []
    var showAddSubstitution: Bool = false
    var newOriginalDish: String = ""
    var newSubstituteDish: String = ""
    var newSubstituteReason: String = ""
    var errorMessage: String? = nil

    struct SubstitutionDraft: Identifiable {
        let id = UUID()
        var originalDishName: String
        var substituteDishName: String
        var reason: String
    }

    func openForm(for slot: MealSlot, existingLog: PrepLog?) {
        selectedSlotID = slot.id
        preparedDishNames = Set(existingLog?.preparedDishNames ?? [])
        notes = existingLog?.notes ?? ""
        substitutions = existingLog?.substitutions.map {
            SubstitutionDraft(originalDishName: $0.originalDishName,
                             substituteDishName: $0.substituteDishName,
                             reason: $0.reason)
        } ?? []
        errorMessage = nil
        showPrepForm = true
    }

    func toggleDish(_ dishName: String) {
        if preparedDishNames.contains(dishName) {
            preparedDishNames.remove(dishName)
        } else {
            preparedDishNames.insert(dishName)
        }
    }

    var canMarkAsServed: Bool { !preparedDishNames.isEmpty }

    func addSubstitution() -> Bool {
        let orig = newOriginalDish.trimmingCharacters(in: .whitespaces)
        let sub  = newSubstituteDish.trimmingCharacters(in: .whitespaces)
        let reas = newSubstituteReason.trimmingCharacters(in: .whitespaces)
        guard !orig.isEmpty, !sub.isEmpty else {
            errorMessage = "Both dish names are required."
            return false
        }
        guard !reas.isEmpty else {
            errorMessage = "Please provide a reason for the substitution."
            return false
        }
        substitutions.append(SubstitutionDraft(originalDishName: orig, substituteDishName: sub, reason: reas))
        newOriginalDish = ""; newSubstituteDish = ""; newSubstituteReason = ""
        errorMessage = nil
        showAddSubstitution = false
        return true
    }

    func saveLog(for slot: MealSlot, existingLog: PrepLog?, context: ModelContext, markServed: Bool = false) {
        let log = existingLog ?? PrepLog(mealSlotID: slot.id)
        log.mealSlotID = slot.id
        log.preparedDishNames = Array(preparedDishNames)
        log.notes = notes.isEmpty ? nil : notes
        log.status = markServed ? .served : (preparedDishNames.isEmpty ? .notStarted : .prepared)
        if markServed { log.servedAt = Date() }

        // Remove old substitutions and insert new ones
        for old in log.substitutions { context.delete(old) }
        log.substitutions = []
        for draft in substitutions {
            let sub = DishSubstitution(
                originalDishName: draft.originalDishName,
                substituteDishName: draft.substituteDishName,
                reason: draft.reason
            )
            sub.prepLog = log
            log.substitutions.append(sub)
            context.insert(sub)
        }

        context.insert(log)
        do { try context.save() } catch { print("PrepLog save error: \(error)") }
        showPrepForm = false
    }

    // Finds existing PrepLog for a slot today
    func existingLog(for slotID: UUID, from logs: [PrepLog]) -> PrepLog? {
        logs.first {
            $0.mealSlotID == slotID &&
            Calendar.current.isDateInToday($0.date)
        }
    }

    func todayCompletedCount(from logs: [PrepLog]) -> Int {
        logs.filter { Calendar.current.isDateInToday($0.date) && $0.isComplete }.count
    }
}

// MARK: - AllergenViewModel
@MainActor
@Observable
class AllergenViewModel {

    var selectedMealFilter: MealType? = nil  // nil = all services

    func filtered(_ entries: [AllergenSessionEntry]) -> [AllergenSessionEntry] {
        let base: [AllergenSessionEntry]
        if let filter = selectedMealFilter {
            base = entries.filter { $0.applies(to: filter) }
        } else {
            base = entries
        }
        return base.sorted { $0.severity.sortOrder < $1.severity.sortOrder }
    }

    func anaphylacticCount(_ entries: [AllergenSessionEntry]) -> Int {
        entries.filter { $0.severity == .anaphylactic }.count
    }

    // Returns entries that conflict with a specific dish
    func conflicts(for dish: Dish, in entries: [AllergenSessionEntry], mealType: MealType) -> [AllergenSessionEntry] {
        dish.conflictsWithSession(entries.filter { $0.applies(to: mealType) })
    }
}
