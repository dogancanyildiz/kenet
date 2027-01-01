import XCTest

/// Accessibility audits of the split shell's pages that ``AccessibilityAuditUITests`` does not open:
/// Kanban, the timeline, Goals, Summaries, Graph, Map and Search. iPad only (the shared list of
/// `ui-audit-suites.sh`): each page is a sidebar row there. The iPad runs on its side.
final class PadPagesAuditUITests: XCTestCase {
    private var vaultURL: URL!

    override func setUpWithError() throws {
        // Every finding of a page is reported in one run.
        continueAfterFailure = true
        UITestSupport.installSystemAlertMonitor(on: self)
        vaultURL = try UITestSupport.prepareSampleVault()
    }

    override func tearDownWithError() throws {
        if let vaultURL {
            try? FileManager.default.removeItem(at: vaultURL)
        }
        // A simulator left on its side would turn the iPad snapshot run that follows it.
        MainActor.assumeIsolated { XCUIDevice.shared.orientation = .portrait }
    }

    // One test per page: each audit gets the runner's whole per-test time allowance.

    @MainActor
    func testKanbanPassesAccessibilityAudit() throws {
        try audit(try open("kanban"), screen: "kanban")
    }

    @MainActor
    func testTimelinePassesAccessibilityAudit() throws {
        try audit(try open("timeline"), screen: "timeline")
    }

    @MainActor
    func testGoalsPassesAccessibilityAudit() throws {
        try audit(try open("goals"), screen: "goals")
    }

    @MainActor
    func testSummariesPassesAccessibilityAudit() throws {
        try audit(try open("summaries"), screen: "summaries")
    }

    /// The page's title starts where its canvas does: the title sat in a centered 680 pt column
    /// over a full-width canvas (Y34).
    @MainActor
    func testGraphPassesAccessibilityAudit() throws {
        let app = try open("graph")
        let titled = NSPredicate(format: "label == 'Graph' AND NOT identifier BEGINSWITH 'sidebar.'")
        let title = app.staticTexts.matching(titled).firstMatch
        let canvas = app.otherElements.matching(NSPredicate(format: "label == 'Graph'")).firstMatch
        UITestSupport.waitForExistence(title)
        UITestSupport.waitForExistence(canvas)
        XCTAssertEqual(title.frame.minX, canvas.frame.minX, accuracy: 1)
        try audit(app, screen: "graph")
    }

    @MainActor
    func testMapPassesAccessibilityAudit() throws {
        try audit(try open("map"), screen: "map")
    }

    @MainActor
    func testSearchPassesAccessibilityAudit() throws {
        let app = try open("today")
        // A column that is put away keeps its own search button in the tree, off screen.
        let buttons = app.buttons.matching(NSPredicate(format: "label IN %@", ["Ara", "Search"]))
        UITestSupport.waitForExistence(buttons.firstMatch)
        try XCTUnwrap(buttons.allElementsBoundByIndex.first { $0.isHittable }, "no search button on screen").tap()
        let field = UITestSupport.element(in: app, identifier: "field.search")
        UITestSupport.type("Deniz", into: field)
        UITestSupport.waitForExistence(app.staticTexts["Deniz Arıkan"].firstMatch)
        // The results, not the keyboard over them.
        UITestSupport.dismissKeyboard(in: app)
        try audit(app, screen: "search")
    }

    /// Launches on its side and selects a sidebar row.
    @MainActor
    private func open(_ section: String) throws -> XCUIApplication {
        let app = UITestSupport.launchApp(vaultURL: vaultURL, quickEntryText: nil)
        UITestSupport.waitForExistence(UITestSupport.element(in: app, identifier: "screen.today"), timeout: 30)
        try XCTSkipUnless(UITestSupport.isSplitShell(app), "These rows are the split shell's sidebar.")
        XCUIDevice.shared.orientation = .landscapeLeft
        let row = UITestSupport.sidebarRow(in: app, identifier: "sidebar.\(section)")
        UITestSupport.waitForExistence(row)
        row.tap()
        XCTAssertTrue(UITestSupport.waitUntilSelected(row, timeout: 5), "sidebar.\(section) was not selected")
        return app
    }

    /// A second -56 timeout skips the page here (logged); every real finding still fails the test.
    @MainActor
    private func audit(_ app: XCUIApplication, screen: String) throws {
        try AccessibilityAuditPolicy.audit(app, screen: screen, secondTimeout: .skip)
    }
}
