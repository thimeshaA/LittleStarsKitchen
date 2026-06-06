// MockData.swift
// LittleStars Kitchen – Seeds a full week's meal plan + allergen session entries.
// Mirrors the sample meal plan from NurseryConnect case study Section 10.2.

import Foundation
import SwiftData

struct MockData {

    static func seedMockData(context: ModelContext) {

        // Find the Monday of the current week
        let calendar = Calendar.current
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        components.weekday = 2
        let monday = calendar.date(from: components) ?? Date()

        func slotTime(_ day: Date, hour: Int) -> Date {
            calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
        }

        func dayDate(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: monday) ?? monday
        }

        // MARK: - Create Meal Plan
        let plan = MealPlan(weekStartDate: monday)
        context.insert(plan)

        // MARK: - Day definitions
        let dayConfigs: [(DayOfWeek, Int)] = [
            (.monday, 0), (.tuesday, 1), (.wednesday, 2), (.thursday, 3), (.friday, 4)
        ]

        // MARK: - All meal data
        // (mealType, [(dishName, allergens, nutritionalTags)])
        typealias DishData = (String, [String], [NutritionalTag])
        typealias SlotData = (MealType, [DishData])

        let weekMenu: [[SlotData]] = [
            // MONDAY
            [
                (.breakfast, [
                    ("Porridge with banana", ["Milk"], [.wholeGrain, .dairy, .fruit]),
                    ("Wholegrain toast", ["Cereals containing Gluten"], [.wholeGrain]),
                ]),
                (.morningSnack, [
                    ("Apple slices", [], [.fruit]),
                    ("Water", [], []),
                ]),
                (.lunch, [
                    ("Chicken with roast vegetables", [], [.vegetable]),
                    ("Mashed potato", ["Milk"], [.dairy, .vegetable]),
                    ("Steamed broccoli", [], [.vegetable]),
                ]),
                (.afternoonSnack, [
                    ("Yoghurt with mixed berries", ["Milk"], [.dairy, .fruit]),
                ]),
            ],
            // TUESDAY
            [
                (.breakfast, [
                    ("Wholegrain toast with baked beans", ["Cereals containing Gluten"], [.wholeGrain, .legume]),
                    ("Orange juice (diluted)", [], [.fruit]),
                ]),
                (.morningSnack, [
                    ("Breadsticks with hummus", ["Cereals containing Gluten", "Sesame"], [.wholeGrain, .legume]),
                ]),
                (.lunch, [
                    ("Pasta bolognese", ["Cereals containing Gluten"], [.redMeat, .wholeGrain]),
                    ("Garlic bread", ["Cereals containing Gluten", "Milk"], [.wholeGrain, .dairy]),
                    ("Cucumber sticks", [], [.vegetable]),
                ]),
                (.afternoonSnack, [
                    ("Cucumber and cream cheese on crackers", ["Milk", "Cereals containing Gluten"], [.dairy, .vegetable]),
                ]),
            ],
            // WEDNESDAY
            [
                (.breakfast, [
                    ("Weetabix with warm milk", ["Milk", "Cereals containing Gluten"], [.wholeGrain, .dairy]),
                    ("Banana", [], [.fruit]),
                ]),
                (.morningSnack, [
                    ("Pear slices", [], [.fruit]),
                    ("Rice cakes", [], [.wholeGrain]),
                ]),
                (.lunch, [
                    ("Salmon fishcakes", ["Fish", "Cereals containing Gluten", "Eggs"], [.oilyFish, .egg]),
                    ("Garden peas", [], [.vegetable, .legume]),
                    ("Sweet potato mash", [], [.vegetable]),
                ]),
                (.afternoonSnack, [
                    ("Melon chunks", [], [.fruit]),
                    ("Milk", ["Milk"], [.dairy]),
                ]),
            ],
            // THURSDAY
            [
                (.breakfast, [
                    ("Scrambled eggs on toast", ["Eggs", "Cereals containing Gluten", "Milk"], [.egg, .wholeGrain, .dairy]),
                ]),
                (.morningSnack, [
                    ("Carrot sticks with houmous", ["Sesame"], [.vegetable, .legume]),
                ]),
                (.lunch, [
                    ("Beef stew with mashed potato", ["Milk"], [.redMeat, .vegetable, .dairy]),
                    ("Crusty bread", ["Cereals containing Gluten"], [.wholeGrain]),
                    ("Steamed green beans", [], [.vegetable]),
                ]),
                (.afternoonSnack, [
                    ("Cheese and crackers", ["Milk", "Cereals containing Gluten"], [.dairy, .wholeGrain]),
                ]),
            ],
            // FRIDAY
            [
                (.breakfast, [
                    ("Muesli with milk", ["Milk", "Cereals containing Gluten", "Tree Nuts"], [.wholeGrain, .dairy]),
                    ("Strawberries", [], [.fruit]),
                ]),
                (.morningSnack, [
                    ("Banana", [], [.fruit]),
                    ("Water", [], []),
                ]),
                (.lunch, [
                    ("Cheese and vegetable quesadilla", ["Milk", "Cereals containing Gluten"], [.dairy, .vegetable, .wholeGrain]),
                    ("Tomato salsa", [], [.vegetable]),
                    ("Mixed salad leaves", [], [.vegetable]),
                ]),
                (.afternoonSnack, [
                    ("Banana with milk", ["Milk"], [.fruit, .dairy]),
                ]),
            ],
        ]

        for (dayOffset, (dayOfWeek, offset)) in zip(weekMenu, dayConfigs) {
            let dayDate = dayDate(offset)
            let dayPlan = DayPlan(dayOfWeek: dayOfWeek)
            dayPlan.mealPlan = plan
            plan.days.append(dayPlan)
            context.insert(dayPlan)

            for (mealType, dishDataList) in dayOffset {
                let slot = MealSlot(
                    mealType: mealType,
                    scheduledTime: slotTime(dayDate, hour: mealType.scheduledHour)
                )
                slot.dayPlan = dayPlan
                dayPlan.mealSlots.append(slot)
                context.insert(slot)

                for (name, allergens, tags) in dishDataList {
                    let dish = Dish(name: name, declaredAllergens: allergens, nutritionalTags: tags)
                    dish.mealSlot = slot
                    slot.dishes.append(dish)
                    context.insert(dish)
                }
            }
        }

        // MARK: - Allergen Session Entries (today's children — first name + allergen only)
        let allergenEntries: [(String, String, AllergenSeverity, [MealType])] = [
            ("Amara",   "Milk",                    .intolerance,  [.breakfast, .morningSnack, .lunch, .afternoonSnack]),
            ("Amara",   "Eggs",                    .allergy,      [.breakfast, .lunch]),
            ("Theo",    "Cereals containing Gluten", .anaphylactic, [.breakfast, .morningSnack, .lunch, .afternoonSnack]),
            ("Isla",    "Tree Nuts",               .anaphylactic, [.breakfast, .morningSnack, .lunch, .afternoonSnack]),
            ("Ravi",    "Fish",                    .allergy,      [.lunch]),
            ("Ravi",    "Cereals containing Gluten", .intolerance, [.breakfast, .morningSnack, .lunch, .afternoonSnack]),
            ("Sophie",  "Eggs",                    .intolerance,  [.breakfast, .lunch]),
            ("Marcus",  "Sesame",                  .allergy,      [.morningSnack, .lunch]),
        ]

        for (firstName, allergen, severity, mealTypes) in allergenEntries {
            let entry = AllergenSessionEntry(
                childFirstName: firstName,
                allergenName: allergen,
                severity: severity,
                applicableMealTypes: mealTypes
            )
            context.insert(entry)
        }

        do {
            try context.save()
            print("MockData: Seeded successfully.")
        } catch {
            print("MockData seed error: \(error)")
        }
    }
}
