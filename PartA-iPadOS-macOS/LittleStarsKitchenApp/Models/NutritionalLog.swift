// NutritionalLog.swift
// LittleStars Kitchen – SwiftData model for FSA/EYFS nutritional compliance logging

import Foundation
import SwiftData

// MARK: - NutritionalLog
@Model
final class NutritionalLog {
    var id: UUID
    var date: Date
    var mealServiceRaw: String
    var caloriesServed: Int
    var oilyFishServed: Bool
    var redMeatServed: Bool
    var freshFruitOrVegServed: Bool
    var dairyServed: Bool
    var staffNotes: String
    var loggedByStaff: Bool
    var loggedAt: Date?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        mealService: MealService = .lunch,
        caloriesServed: Int = 0,
        oilyFishServed: Bool = false,
        redMeatServed: Bool = false,
        freshFruitOrVegServed: Bool = false,
        dairyServed: Bool = false,
        staffNotes: String = "",
        loggedByStaff: Bool = false,
        loggedAt: Date? = nil
    ) {
        self.id = id
        self.date = date
        self.mealServiceRaw = mealService.rawValue
        self.caloriesServed = caloriesServed
        self.oilyFishServed = oilyFishServed
        self.redMeatServed = redMeatServed
        self.freshFruitOrVegServed = freshFruitOrVegServed
        self.dairyServed = dairyServed
        self.staffNotes = staffNotes
        self.loggedByStaff = loggedByStaff
        self.loggedAt = loggedAt
    }

    var mealService: MealService {
        get { MealService(rawValue: mealServiceRaw) ?? .lunch }
        set { mealServiceRaw = newValue.rawValue }
    }

    // Computed — not stored in SwiftData. True when calories > 0 AND fresh fruit/veg served.
    var meetsEYFSGuidelines: Bool {
        caloriesServed > 0 && freshFruitOrVegServed
    }
}
