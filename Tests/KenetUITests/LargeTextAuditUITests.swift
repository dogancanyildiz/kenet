import XCTest

/// Clipped text on the main phone and iPad screens at an accessibility text size (AX3), where the other audits
/// run at the default size. Only `.textClipped` runs: the other types do not depend on the size.
final class LargeTextAuditUITests: XCTestCase {
    private var vaultURL: URL!

    override func setUpWithError() throws {
        // Every clipped element is named in one run.
        continueAfterFailure = true
        UITestSupport.installSystemAlertMonitor(on: self)
        vaultURL = try UITestSupport.prepareSampleVault()
    }

    override func tearDownWithError() throws {
        if let vaultURL {
            try? FileManager.default.removeItem(at: vaultURL)
        }
    }

    @MainActor
    func testMainScreensClipNoTextAtLargeSize() throws {
        let app = launchLarge()
        try audit(app, screen: "today")
        for name in ["days", "tasks", "entities"] {
            UITestSupport.openTab(app, identifier: "tab.\(name)", screen: "screen.\(name)")
            try audit(app, screen: name)
        }
    }

    @MainActor
    func testKanbanClipsNoTextAtLargeSize() throws {
        let app = launchLarge()
        UITestSupport.openTab(app, identifier: "tab.tasks", screen: "screen.tasks")
        let kanban = UITestSupport.element(in: app, identifier: "tasks.tab.kanban")
        UITestSupport.waitForExistence(kanban)
        kanban.tap()
        try audit(app, screen: "kanban")
    }

    @MainActor
    func testPersonPageClipsNoTextAtLargeSize() throws {
        let app = launchLarge()
        UITestSupport.openTab(app, identifier: "tab.entities", screen: "screen.entities")
        let person = app.staticTexts["Deniz Arıkan"].firstMatch
        for _ in 0..<8 where !person.isHittable { app.swipeUp() }
        UITestSupport.waitForExistence(person)
        person.tourTap()
        UITestSupport.waitForExistence(UITestSupport.element(in: app, identifier: "entity.importantDate"))
        try audit(app, screen: "person")
    }

    @MainActor
    private func launchLarge() -> XCUIApplication {
        let app = UITestSupport.launchApp(
            vaultURL: vaultURL, quickEntryText: nil,
            extraArguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"])
        UITestSupport.activateSystemAlertMonitor(in: app)
        UITestSupport.waitForExistence(UITestSupport.element(in: app, identifier: "screen.today"))
        return app
    }

    @MainActor
    private func audit(_ app: XCUIApplication, screen: String) throws {
        // The iPad's own name: an exemption for the split shell does not loosen the phone's run.
        let device = UIDevice.current.userInterfaceIdiom == .pad ? "Pad" : ""
        try AccessibilityAuditPolicy.auditClippedText(app, screen: "\(screen)\(device)AX3")
    }
}
