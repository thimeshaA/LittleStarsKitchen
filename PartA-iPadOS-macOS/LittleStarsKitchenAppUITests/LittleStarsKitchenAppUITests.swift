// LittleStarsKitchenUITests.swift
// LittleStars Kitchen – UI Tests (XCUITest)

#if os(iOS)
import XCTest

final class LittleStarsKitchenAppUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-resetSeedFlag", "-UITestWeekday"]
        app.launch()
    }

    override func tearDownWithError() throws { app = nil }

    // UI-01: Dashboard loads with greeting
    func testDashboardLoads() throws {
        let navBar = app.navigationBars["LittleStars Kitchen"]
        XCTAssertTrue(navBar.waitForExistence(timeout: 5))
    }

    // UI-02: Navigate to Meal Plan tab
    func testNavigateToMealPlanTab() throws {
        app.tabBars.buttons["Meal Plan"].tap()
        let navBar = app.navigationBars["Weekly Meal Plan"]
        XCTAssertTrue(navBar.waitForExistence(timeout: 3))
    }

    // UI-03: Day selector is interactable
    func testDaySelectorInteractable() throws {
        app.tabBars.buttons["Meal Plan"].tap()
        let tuesdayButton = app.buttons["Tue"]
        XCTAssertTrue(tuesdayButton.waitForExistence(timeout: 3))
        tuesdayButton.tap()
    }

    // UI-04: Meal slot card navigates to detail
    func testMealSlotNavigatesToDetail() throws {
        app.tabBars.buttons["Meal Plan"].tap()
        let firstCell = app.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
        firstCell.tap()
        let backButton = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(backButton.waitForExistence(timeout: 3))
    }

    // UI-05: Navigate to Prep Logger tab
    func testNavigateToPrepLoggerTab() throws {
        app.tabBars.buttons["Prep Log"].tap()
        let navBar = app.navigationBars["Prep Logger"]
        XCTAssertTrue(navBar.waitForExistence(timeout: 3))
    }

    // UI-06: Tap a prep log row opens form sheet
    func testPrepLogRowOpensSheet() throws {
        app.tabBars.buttons["Prep Log"].tap()
        // Tap the row button directly via its accessibility identifier
        let rowButton = app.buttons.matching(NSPredicate(format: "identifier == 'prepLogRow'")).firstMatch
        XCTAssertTrue(rowButton.waitForExistence(timeout: 5))
        rowButton.tap()
        // Cancel button is always present in the sheet toolbar — confirms sheet opened
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 5))
        // Mark as Served button present in sheet (disabled until dishes checked)
        let servedButton = app.buttons.matching(NSPredicate(format: "identifier == 'markAsServedButton'")).firstMatch
        XCTAssertTrue(servedButton.waitForExistence(timeout: 3))
    }

    // UI-07: Navigate to Allergen Report tab
    func testNavigateToAllergenReportTab() throws {
        app.tabBars.buttons["Allergens"].tap()
        let navBar = app.navigationBars["Allergen Report"]
        XCTAssertTrue(navBar.waitForExistence(timeout: 3))
    }

    // UI-08: Allergen report shows entries
    func testAllergenReportShowsEntries() throws {
        app.tabBars.buttons["Allergens"].tap()
        let firstCell = app.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 5))
    }

    // UI-09: Allergen filter chip filters results
    func testAllergenFilterChip() throws {
        app.tabBars.buttons["Allergens"].tap()
        let lunchChip = app.buttons["Lunch"]
        XCTAssertTrue(lunchChip.waitForExistence(timeout: 3))
        lunchChip.tap()
    }

    // UI-10: Dashboard next meal card visible
    func testNextMealCardVisible() throws {
        let nextUpText = app.staticTexts["Next Up"]
        XCTAssertTrue(nextUpText.waitForExistence(timeout: 5))
    }
}
#endif
