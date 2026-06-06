// NutritionalLogViewModel.swift
// LittleStars Kitchen – ViewModel for FSA/EYFS nutritional compliance logging

import Foundation
import SwiftData

@MainActor
@Observable
class NutritionalLogViewModel {

    // MARK: - Filter state
    var selectedService: MealService? = nil
    var selectedDate: Date? = nil
    var daysToShow: Int = 7

    // MARK: - Entry form state
    var selectedMealService: MealService = .lunch
    var caloriesInput: Int = 400
    var oilyFishServed: Bool = false
    var redMeatServed: Bool = false
    var freshFruitOrVegServed: Bool = false
    var dairyServed: Bool = false
    var staffNotes: String = ""

    // Slider uses Double; mapped to Int
    var caloriesInputDouble: Double {
        get { Double(caloriesInput) }
        set { caloriesInput = Int(newValue) }
    }

    // MARK: - Data (populated from @Query in the view)
    var logs: [NutritionalLog] = []

    // MARK: - Derived
    var filteredLogs: [NutritionalLog] {
        var result = logs
        if let service = selectedService {
            result = result.filter { $0.mealService == service }
        }
        if let date = selectedDate {
            result = result.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
        }
        let cutoff = Calendar.current.date(byAdding: .day, value: -daysToShow, to: Date()) ?? Date()
        result = result.filter { $0.date >= cutoff }
        return result.sorted { $0.date > $1.date }
    }

    var weeklyComplianceRate: Double {
        guard !logs.isEmpty else { return 0.0 }
        let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let weekLogs = logs.filter { $0.date >= startOfWeek }
        guard !weekLogs.isEmpty else { return 0.0 }
        let compliant = weekLogs.filter { $0.meetsEYFSGuidelines }.count
        return Double(compliant) / Double(weekLogs.count)
    }

    var oilyFishDaysThisWeek: Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let oilyLogs = logs.filter { $0.oilyFishServed && $0.date >= startOfWeek }
        let uniqueDays = Set(oilyLogs.map { calendar.startOfDay(for: $0.date) })
        return uniqueDays.count
    }

    // True when it is Wednesday or later in the current week
    var isWednesdayOrLater: Bool {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return weekday >= 4  // 1=Sun, 4=Wed in Gregorian
    }

    // MARK: - Actions
    func addLog(context: ModelContext) {
        let log = NutritionalLog(
            date: selectedDate ?? Date(),
            mealService: selectedMealService,
            caloriesServed: caloriesInput,
            oilyFishServed: oilyFishServed,
            redMeatServed: redMeatServed,
            freshFruitOrVegServed: freshFruitOrVegServed,
            dairyServed: dairyServed,
            staffNotes: staffNotes,
            loggedByStaff: true,
            loggedAt: Date()
        )
        context.insert(log)
        try? context.save()
        resetForm()
    }

    func deleteLog(_ log: NutritionalLog, context: ModelContext) {
        context.delete(log)
        try? context.save()
    }

    func markAllLogged(context: ModelContext) {
        let now = Date()
        for log in logs where !log.loggedByStaff {
            log.loggedByStaff = true
            log.loggedAt = now
        }
        try? context.save()
    }

    private func resetForm() {
        caloriesInput = 400
        oilyFishServed = false
        redMeatServed = false
        freshFruitOrVegServed = false
        dairyServed = false
        staffNotes = ""
    }
}
