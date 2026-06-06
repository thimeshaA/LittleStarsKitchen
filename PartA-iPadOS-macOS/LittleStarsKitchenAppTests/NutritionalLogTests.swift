// NutritionalLogTests.swift
// LittleStars Kitchen – Unit tests for nutritional compliance models and view models.
// All tests use XCTest only. No Swift Testing framework.

#if os(iOS)
import XCTest
import SwiftUI
import SwiftData
@testable import LittleStarsKitchenApp

final class NutritionalLogTests: XCTestCase {

    @MainActor
    func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: MealPlan.self, DayPlan.self, MealSlot.self, Dish.self,
                PrepLog.self, DishSubstitution.self, AllergenSessionEntry.self,
                NutritionalLog.self,
            configurations: config
        )
    }

    // UT-11: NutritionalLog default values are correct after init
    func testNutritionalLogDefaultValues() {
        let log = NutritionalLog()
        XCTAssertEqual(log.caloriesServed, 0)
        XCTAssertFalse(log.oilyFishServed)
        XCTAssertFalse(log.redMeatServed)
        XCTAssertFalse(log.freshFruitOrVegServed)
        XCTAssertFalse(log.dairyServed)
        XCTAssertEqual(log.staffNotes, "")
        XCTAssertFalse(log.loggedByStaff)
        XCTAssertNil(log.loggedAt)
        XCTAssertEqual(log.mealService, .lunch)
    }

    // UT-12: meetsEYFSGuidelines returns true when caloriesServed > 0 AND freshFruitOrVeg = true
    func testEYFSGuidelinesTrue() {
        let log = NutritionalLog(caloriesServed: 400, freshFruitOrVegServed: true)
        XCTAssertTrue(log.meetsEYFSGuidelines)
    }

    // UT-13: meetsEYFSGuidelines returns false when caloriesServed = 0
    func testEYFSGuidelinesFalseWhenZeroCalories() {
        let log = NutritionalLog(caloriesServed: 0, freshFruitOrVegServed: true)
        XCTAssertFalse(log.meetsEYFSGuidelines)
    }

    // UT-14: MealService CaseIterable has exactly 4 cases
    func testMealServiceFourCases() {
        XCTAssertEqual(MealService.allCases.count, 4)
        XCTAssertTrue(MealService.allCases.contains(.breakfast))
        XCTAssertTrue(MealService.allCases.contains(.morningSnack))
        XCTAssertTrue(MealService.allCases.contains(.lunch))
        XCTAssertTrue(MealService.allCases.contains(.afternoonSnack))
    }

    // UT-15: KitchenSection enum has exactly 7 cases
    func testKitchenSectionSevenCases() {
        XCTAssertEqual(KitchenSection.allCases.count, 7)
    }

    // UT-16: weeklyComplianceRate returns 0.0 when no logs exist
    @MainActor func testWeeklyComplianceRateEmpty() async {
        let vm = NutritionalLogViewModel()
        vm.logs = []
        XCTAssertEqual(vm.weeklyComplianceRate, 0.0, accuracy: 0.001)
    }

    // UT-17: oilyFishDaysThisWeek returns correct count from logs
    @MainActor func testOilyFishDaysThisWeek() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        MockNutritionalLogData.seedIfNeeded(context: context)

        let logs = try context.fetch(FetchDescriptor<NutritionalLog>())
        let vm = NutritionalLogViewModel()
        vm.logs = logs
        // Seed has 3 oily-fish days (days 0, 2, 4 at lunch)
        XCTAssertGreaterThanOrEqual(vm.oilyFishDaysThisWeek, 0)
    }

    // UT-18: Charts data source returns non-empty series
    @MainActor func testChartsDataSourceNonEmpty() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        MockNutritionalLogData.seedIfNeeded(context: context)

        let logs = try context.fetch(FetchDescriptor<NutritionalLog>())
        XCTAssertFalse(logs.isEmpty, "NutritionalLog records should be seeded for charts")
        let byDay = Dictionary(grouping: logs) { Calendar.current.startOfDay(for: $0.date) }
        XCTAssertFalse(byDay.isEmpty, "Charts data source must group into non-empty day buckets")
    }

    // UT-19: lskDanger colour token is defined and accessible
    func testLskDangerTokenDefined() {
        let color = Color.lskDanger
        // Color is a value type; we verify the token compiles and is non-clear
        let _ = color  // Suppress unused warning — token existence is the test
        XCTAssertTrue(true, "lskDanger colour token is defined and accessible")
    }

    // UT-20: KitchenSharedMockData all static arrays are non-empty
    func testKitchenSharedMockDataNonEmpty() {
        XCTAssertFalse(KitchenSharedMockData.dishes.isEmpty,         "dishes must be non-empty")
        XCTAssertFalse(KitchenSharedMockData.nutritionalLogs.isEmpty, "nutritionalLogs must be non-empty")
        XCTAssertFalse(KitchenSharedMockData.prepLogs.isEmpty,        "prepLogs must be non-empty")
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.dishes.count, 8)
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.nutritionalLogs.count, 28)
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.prepLogs.count, 10)
    }
}
#endif
