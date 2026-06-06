// MockNutritionalLogData.swift
// LittleStars Kitchen – Seeds NutritionalLog SwiftData records on first launch.
// 28 records across 7 days × 4 services with ≥3 oily-fish days.

import Foundation
import SwiftData

struct MockNutritionalLogData {

    static func seedIfNeeded(context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<NutritionalLog>())) ?? 0
        guard count == 0 else { return }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        func dayDate(_ daysAgo: Int) -> Date {
            calendar.date(byAdding: .day, value: -daysAgo, to: today) ?? today
        }

        // 7 days × 4 services = 28 entries.
        // Oily fish on days 0, 2, 4 (lunch service) → 3 distinct oily-fish days this week.
        let entries: [(daysAgo: Int, service: MealService, cal: Int, oily: Bool, fresh: Bool, dairy: Bool, red: Bool)] = [
            (0, .breakfast,       350, false, true,  true,  false),
            (0, .morningSnack,    120, false, true,  false, false),
            (0, .lunch,           480, true,  true,  false, false),
            (0, .afternoonSnack,  180, false, false, true,  false),

            (1, .breakfast,       320, false, false, true,  false),
            (1, .morningSnack,    110, false, true,  false, false),
            (1, .lunch,           510, false, true,  false, true),
            (1, .afternoonSnack,  190, false, true,  true,  false),

            (2, .breakfast,       340, false, true,  true,  false),
            (2, .morningSnack,    130, false, true,  false, false),
            (2, .lunch,           495, true,  true,  false, false),
            (2, .afternoonSnack,  175, false, false, true,  false),

            (3, .breakfast,       360, false, false, true,  false),
            (3, .morningSnack,    115, false, true,  false, false),
            (3, .lunch,           520, false, true,  false, true),
            (3, .afternoonSnack,  185, false, true,  true,  false),

            (4, .breakfast,       330, false, true,  true,  false),
            (4, .morningSnack,    125, false, true,  false, false),
            (4, .lunch,           505, true,  true,  false, false),
            (4, .afternoonSnack,  170, false, false, true,  false),

            (5, .breakfast,       310, false, false, true,  false),
            (5, .morningSnack,    100, false, true,  false, false),
            (5, .lunch,           475, false, true,  false, true),
            (5, .afternoonSnack,  195, false, true,  true,  false),

            (6, .breakfast,       345, false, true,  true,  false),
            (6, .morningSnack,    135, false, true,  false, false),
            (6, .lunch,           490, false, true,  false, false),
            (6, .afternoonSnack,  180, false, false, true,  false),
        ]

        for entry in entries {
            let log = NutritionalLog(
                date: dayDate(entry.daysAgo),
                mealService: entry.service,
                caloriesServed: entry.cal,
                oilyFishServed: entry.oily,
                redMeatServed: entry.red,
                freshFruitOrVegServed: entry.fresh,
                dairyServed: entry.dairy,
                staffNotes: "",
                loggedByStaff: entry.daysAgo > 0,
                loggedAt: entry.daysAgo > 0 ? dayDate(entry.daysAgo) : nil
            )
            context.insert(log)
        }

        do {
            try context.save()
            print("MockNutritionalLogData: Seeded \(entries.count) records.")
        } catch {
            print("MockNutritionalLogData seed error: \(error)")
        }
    }
}
