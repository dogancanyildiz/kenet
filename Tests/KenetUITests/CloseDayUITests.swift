import XCTest

/// "Günü kapat" opened from Today on a temporary copy of the sample vault: every step is
/// reachable by identifier and passes the accessibility audit. Nothing is applied.
final class CloseDayUITests: XCTestCase {
    private var vaultURL: URL!

    override func setUpWithError() throws {
        continueAfterFailure = false
        UITestSupport.installSystemAlertMonitor(on: self)
        vaultURL = try UITestSupport.prepareSampleVault()
    }

    override func tearDownWithError() throws {
        if let vaultURL {
            try? FileManager.default.removeItem(at: vaultURL)
        }
    }

    /// Opens the sheet from Today's row. The sample vault's open tasks are all behind the wall
    /// clock, so the row is offered.
    @MainActor
    private func openCloseDay(extraArguments: [String] = []) -> XCUIApplication {
        let app = UITestSupport.launchApp(
            vaultURL: vaultURL, quickEntryText: nil, extraArguments: extraArguments)
        UITestSupport.waitForExistence(UITestSupport.element(in: app, identifier: "screen.today"), timeout: 30)
        let entry = UITestSupport.element(in: app, identifier: "button.closeDay")
        UITestSupport.waitForExistence(entry)
        // The row is the page's last one. XCUITest's own scroll stops as soon as the row is inside
        // the scroll view, where the quick entry capsule still floats over it: the tap then lands
        // on the capsule and no sheet opens (iOS 27.2, hit point {201, 699}).
        UITestSupport.scrollClearOfQuickEntry(entry, in: app)
        entry.tap()
        return app
    }

    /// A sentence left in the field is asked about on "Kapat", and "Vazgeç" keeps the flow open.
    @MainActor
    func testAnUnwrittenSentenceIsAskedAboutBeforeClosing() throws {
        // The dialog's buttons are found by their Turkish titles.
        let app = openCloseDay(extraArguments: ["-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"])
        let next = UITestSupport.element(in: app, identifier: "button.closeDay.next")
        let back = UITestSupport.element(in: app, identifier: "button.closeDay.back")
        let field = UITestSupport.element(in: app, identifier: "field.closeDay.sentence")
        let write = UITestSupport.element(in: app, identifier: "button.closeDay.write")
        let finish = UITestSupport.element(in: app, identifier: "button.closeDay.finish")
        UITestSupport.waitForExistence(next)
        UITestSupport.tap(next, bringing: back)
        UITestSupport.tap(next, bringing: field)
        UITestSupport.type("Sakin bir gün", into: field)
        // The one button now writes; closing without it is what asks.
        UITestSupport.waitForExistence(write)

        let discard = app.buttons["At"].firstMatch
        UITestSupport.tap(
            UITestSupport.element(in: app, identifier: "button.closeDay.close"), bringing: discard)
        UITestSupport.waitForExistence(discard)
        // A dialog drawn as a popover has no cancel button: a tap outside is its "Vazgeç". At the left
        // edge: on iOS 26 the popover covers the middle of the sheet's top.
        let cancel = app.buttons["Vazgeç"].firstMatch
        if cancel.exists {
            cancel.tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.04, dy: 0.45)).tap()
        }
        XCTAssertTrue(discard.waitForNonExistence(timeout: 15))
        XCTAssertTrue(UITestSupport.waitForValue("Sakin bir gün", of: field), "Vazgeç closed the flow")

        UITestSupport.tap(write, bringing: finish)
        UITestSupport.waitForExistence(finish)
    }

    @MainActor
    func testEveryStepPassesAccessibilityAudit() throws {
        let app = openCloseDay()
        let apply = UITestSupport.element(in: app, identifier: "button.closeDay.apply")
        UITestSupport.waitForExistence(apply)
        // No choice yet: the only write action is not available.
        XCTAssertFalse(apply.isEnabled)
        try audit(app)
        // Chooses for every task; nothing is written before "Uygula", which this test leaves alone.
        UITestSupport.element(in: app, identifier: "button.closeDay.allTomorrow").tap()
        XCTAssertTrue(apply.isEnabled)

        let back = UITestSupport.element(in: app, identifier: "button.closeDay.back")
        UITestSupport.tap(UITestSupport.element(in: app, identifier: "button.closeDay.next"), bringing: back)
        try audit(app)

        let field = UITestSupport.element(in: app, identifier: "field.closeDay.sentence")
        UITestSupport.tap(UITestSupport.element(in: app, identifier: "button.closeDay.next"), bringing: field)
        // An empty field offers no write.
        XCTAssertFalse(UITestSupport.element(in: app, identifier: "button.closeDay.write").exists)
        try audit(app)

        // No sentence: the last step opens all the same, and its one button closes the flow.
        let finish = UITestSupport.element(in: app, identifier: "button.closeDay.finish")
        UITestSupport.tap(UITestSupport.element(in: app, identifier: "button.closeDay.next"), bringing: finish)
        try audit(app)

        finish.tap()
        XCTAssertTrue(back.waitForNonExistence(timeout: 15))
    }

    /// The shared audit (``AccessibilityAuditPolicy``).
    @MainActor
    private func audit(_ app: XCUIApplication) throws {
        try AccessibilityAuditPolicy.audit(app, screen: "closeDay")
    }
}
