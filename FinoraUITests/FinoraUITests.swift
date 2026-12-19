import XCTest

final class FinoraUITests: XCTestCase {
    func testEmptyLedgerAddTransaction() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "-arabic", "NO"]
        app.launch()
        XCTAssertTrue(app.buttons["startEmpty"].waitForExistence(timeout: 10))
        app.buttons["startEmpty"].tap()
        XCTAssertTrue(app.buttons["dashboardAdd"].waitForExistence(timeout: 10))
        app.buttons["dashboardAdd"].tap()
        let amount = app.textFields["entryAmount"]
        XCTAssertTrue(amount.waitForExistence(timeout: 5))
        amount.tap(); amount.typeText("25.50")
        let title = app.textFields["entryTitle"]
        title.tap(); title.typeText("Test groceries")
        let save = app.buttons["saveEntry"]
        if !save.isHittable { app.swipeUp() }
        save.tap()
        XCTAssertTrue(app.tabBars.buttons["Activity"].waitForExistence(timeout: 10))
        app.tabBars.buttons["Activity"].tap()
        XCTAssertTrue(app.staticTexts["Test groceries"].waitForExistence(timeout: 10))
    }
    func testDemoDashboardAndBudgetTabs() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "-arabic", "NO"]
        app.launch()
        XCTAssertTrue(app.buttons["startDemo"].waitForExistence(timeout: 10))
        app.buttons["startDemo"].tap()
        XCTAssertTrue(app.tabBars.buttons["Budgets"].waitForExistence(timeout: 10))
        app.tabBars.buttons["Budgets"].tap()
        XCTAssertTrue(app.staticTexts["Monthly budget"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Insights"].tap()
        XCTAssertTrue(app.staticTexts["Spending breakdown"].waitForExistence(timeout: 5))
    }
}
