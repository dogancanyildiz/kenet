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

    @MainActor
    func testEveryStepPassesAccessibilityAudit() throws {
        // The sample vault's open tasks are all behind the wall clock, so the entry row is offered.
        let app = UITestSupport.launchApp(vaultURL: vaultURL, quickEntryText: nil)
        UITestSupport.waitForExistence(UITestSupport.element(in: app, identifier: "screen.today"), timeout: 30)
        let entry = UITestSupport.element(in: app, identifier: "button.closeDay")
        UITestSupport.waitForExistence(entry)
        // The row is the page's last one. XCUITest's own scroll stops as soon as the row is inside
        // the scroll view, where the quick entry capsule still floats over it: the tap then lands
        // on the capsule and no sheet opens (iOS 27.2, hit point {201, 699}).
        UITestSupport.scrollClearOfQuickEntry(entry, in: app)
        entry.tap()

        let apply = UITestSupport.element(in: app, identifier: "button.closeDay.apply")
        UITestSupport.waitForExistence(apply)
        // No choice yet: the only write action is not available.
        XCTAssertFalse(apply.isEnabled)
        try audit(app)

        let back = UITestSupport.element(in: app, identifier: "button.closeDay.back")
        UITestSupport.tap(UITestSupport.element(in: app, identifier: "button.closeDay.next"), bringing: back)
        try audit(app)

        let write = UITestSupport.element(in: app, identifier: "button.closeDay.write")
        UITestSupport.tap(UITestSupport.element(in: app, identifier: "button.closeDay.next"), bringing: write)
        XCTAssertFalse(write.isEnabled)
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
