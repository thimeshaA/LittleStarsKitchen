// KitchenMacTests.swift
// LittleStars Kitchen – macOS unit tests (mirrors the iOS test suite).
// Tests the same shared models and view models, compiled against KitchenMac.

import XCTest
import SwiftUI
import SwiftData
@testable import KitchenMac

final class KitchenMacTests: XCTestCase {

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

    // MARK: - Shared model tests (identical logic to iOS suite)

    @MainActor func testPrepLogIsCompleteWhenServed() {
        let log = PrepLog(mealSlotID: UUID())
        log.status = .served
        XCTAssertTrue(log.isComplete)
    }

    @MainActor func testPrepLogIsNotCompleteWhenPrepared() {
        let log = PrepLog(mealSlotID: UUID())
        log.status = .prepared
        XCTAssertFalse(log.isComplete)
    }

    @MainActor func testDishConflictsDetected() {
        let dish = Dish(name: "Porridge", declaredAllergens: ["Milk"], nutritionalTags: [.dairy])
        let entry = AllergenSessionEntry(childFirstName: "Amara", allergenName: "Milk",
                                         severity: .intolerance, applicableMealTypes: [.breakfast])
        XCTAssertEqual(dish.conflictsWithSession([entry]).count, 1)
    }

    func testAllergenSeveritySortOrder() {
        XCTAssertLessThan(AllergenSeverity.anaphylactic.sortOrder, AllergenSeverity.allergy.sortOrder)
        XCTAssertLessThan(AllergenSeverity.allergy.sortOrder, AllergenSeverity.intolerance.sortOrder)
    }

    // MARK: - NutritionalLog tests

    @MainActor func testNutritionalLogDefaultValues() {
        let log = NutritionalLog()
        XCTAssertEqual(log.caloriesServed, 0)
        XCTAssertFalse(log.oilyFishServed)
        XCTAssertFalse(log.freshFruitOrVegServed)
        XCTAssertEqual(log.mealService, .lunch)
        XCTAssertNil(log.loggedAt)
    }

    @MainActor func testEYFSGuidelinesTrue() {
        let log = NutritionalLog(caloriesServed: 400, freshFruitOrVegServed: true)
        XCTAssertTrue(log.meetsEYFSGuidelines)
    }

    @MainActor func testEYFSGuidelinesFalseWhenZeroCalories() {
        let log = NutritionalLog(caloriesServed: 0, freshFruitOrVegServed: true)
        XCTAssertFalse(log.meetsEYFSGuidelines)
    }

    @MainActor func testMealServiceFourCases() {
        XCTAssertEqual(MealService.allCases.count, 4)
    }

    @MainActor func testKitchenSectionSevenCases() {
        XCTAssertEqual(KitchenSection.allCases.count, 7)
    }

    @MainActor func testWeeklyComplianceRateEmpty() async {
        let vm = NutritionalLogViewModel()
        vm.logs = []
        XCTAssertEqual(vm.weeklyComplianceRate, 0.0, accuracy: 0.001)
    }

    @MainActor func testLskDangerTokenDefined() {
        let _ = Color.lskDanger
        XCTAssertTrue(true, "lskDanger colour token is defined")
    }

    @MainActor func testKitchenSharedMockDataNonEmpty() {
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.dishes.count, 8)
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.nutritionalLogs.count, 28)
        XCTAssertGreaterThanOrEqual(KitchenSharedMockData.prepLogs.count, 10)
    }

    @MainActor func testMockDataSeedsFiveDays() async throws {
        let container = try makeContainer()
        MockData.seedMockData(context: container.mainContext)
        let days = try container.mainContext.fetch(FetchDescriptor<DayPlan>())
        XCTAssertEqual(days.count, 5)
    }
}
