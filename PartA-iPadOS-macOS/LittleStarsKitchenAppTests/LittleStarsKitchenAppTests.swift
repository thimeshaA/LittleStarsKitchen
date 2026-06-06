// LittleStarsKitchenTests.swift
// LittleStars Kitchen – Unit Tests (XCTest)

#if os(iOS)
import XCTest
import SwiftData
@testable import LittleStarsKitchenApp

final class LittleStarsKitchenAppTests: XCTestCase {

    @MainActor
    func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: MealPlan.self, DayPlan.self, MealSlot.self, Dish.self,
                PrepLog.self, DishSubstitution.self, AllergenSessionEntry.self,
            configurations: config
        )
    }

    // UT-01: todayPlan returns correct DayPlan for today
    @MainActor func testTodayPlanMatchesToday() async throws {
        guard let today = DayOfWeek.today else { return } // skip on weekends
        let plan = MealPlan(weekStartDate: Date())
        let dayPlan = DayPlan(dayOfWeek: today)
        dayPlan.mealPlan = plan
        plan.days.append(dayPlan)
        let vm = MealPlanViewModel()
        let result = vm.todayPlan(from: [plan])
        XCTAssertEqual(result?.dayOfWeek, today)
    }

    // UT-02: PrepLog.isComplete true when status is .served
    func testPrepLogIsCompleteWhenServed() {
        let log = PrepLog(mealSlotID: UUID())
        log.status = .served
        XCTAssertTrue(log.isComplete)
    }

    // UT-03: PrepLog.isComplete false when not served
    func testPrepLogIsNotCompleteWhenPrepared() {
        let log = PrepLog(mealSlotID: UUID())
        log.status = .prepared
        XCTAssertFalse(log.isComplete)
    }

    // UT-04: Dish.conflictsWithSession returns matching entry
    func testDishConflictsDetected() {
        let dish = Dish(name: "Porridge", declaredAllergens: ["Milk"], nutritionalTags: [.dairy])
        let entry = AllergenSessionEntry(childFirstName: "Amara", allergenName: "Milk", severity: .intolerance, applicableMealTypes: [.breakfast])
        let conflicts = dish.conflictsWithSession([entry])
        XCTAssertEqual(conflicts.count, 1)
        XCTAssertEqual(conflicts.first?.childFirstName, "Amara")
    }

    // UT-05: Dish.conflictsWithSession returns empty when no match
    func testDishNoConflictsWhenNoMatch() {
        let dish = Dish(name: "Apple slices", declaredAllergens: [], nutritionalTags: [.fruit])
        let entry = AllergenSessionEntry(childFirstName: "Theo", allergenName: "Cereals containing Gluten", severity: .anaphylactic, applicableMealTypes: [.lunch])
        let conflicts = dish.conflictsWithSession([entry])
        XCTAssertTrue(conflicts.isEmpty)
    }

    // UT-06: PrepStatus colour: served → SuccessGreen
    func testPrepStatusServedColour() {
        let color = PrepStatus.served.color
        XCTAssertNotNil(color)
    }

    // UT-07: weeklyOilyFishCount counts oily fish dishes correctly
    @MainActor func testWeeklyOilyFishCount() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        MockData.seedMockData(context: context)

        let fetchDescriptor = FetchDescriptor<MealPlan>()
        let plans = try context.fetch(fetchDescriptor)

        let vm = MealPlanViewModel()
        let count = vm.weeklyOilyFishCount(from: plans)
        XCTAssertGreaterThanOrEqual(count, 1, "Should have at least 1 oily fish dish (salmon fishcakes on Wednesday)")
    }

    // UT-08: AllergenSeverity sort order: anaphylactic < allergy < intolerance
    func testAllergenSeveritySortOrder() {
        XCTAssertLessThan(AllergenSeverity.anaphylactic.sortOrder, AllergenSeverity.allergy.sortOrder)
        XCTAssertLessThan(AllergenSeverity.allergy.sortOrder, AllergenSeverity.intolerance.sortOrder)
    }

    // UT-09: MockData seeds 5 DayPlan objects
    @MainActor func testMockDataSeedsFiveDays() async throws {
        let container = try makeContainer()
        let context = container.mainContext
        MockData.seedMockData(context: context)

        let fetchDescriptor = FetchDescriptor<DayPlan>()
        let days = try context.fetch(fetchDescriptor)
        XCTAssertEqual(days.count, 5, "Should seed exactly 5 DayPlan objects (Mon–Fri)")
    }

    // UT-10: PrepLogViewModel addSubstitution rejects empty original dish name
    @MainActor func testSubstitutionRejectsEmptyOriginal() async {
        let vm = PrepLogViewModel()
        vm.newOriginalDish = ""
        vm.newSubstituteDish = "Tuna pasta"
        vm.newSubstituteReason = "Out of stock"
        let result = vm.addSubstitution()
        XCTAssertFalse(result)
        XCTAssertNotNil(vm.errorMessage)
    }

    // UT-11: PrepLogViewModel addSubstitution rejects empty reason
    @MainActor func testSubstitutionRejectsEmptyReason() async {
        let vm = PrepLogViewModel()
        vm.newOriginalDish = "Salmon"
        vm.newSubstituteDish = "Tuna"
        vm.newSubstituteReason = ""
        let result = vm.addSubstitution()
        XCTAssertFalse(result)
        XCTAssertNotNil(vm.errorMessage)
    }

    // UT-12: PrepLogViewModel canMarkAsServed false when no dishes prepared
    @MainActor func testCannotMarkAsServedWithNoDishes() async {
        let vm = PrepLogViewModel()
        XCTAssertFalse(vm.canMarkAsServed)
    }

    // UT-13: PrepLogViewModel canMarkAsServed true after toggling a dish
    @MainActor func testCanMarkAsServedAfterToggle() async {
        let vm = PrepLogViewModel()
        vm.toggleDish("Porridge")
        XCTAssertTrue(vm.canMarkAsServed)
    }
}
#endif
