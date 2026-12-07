import XCTest

/// Walks the sample vault for an App Store preview recording.
///
/// Skipped unless `KENET_APP_PREVIEW=1`, so the ordinary `KenetUITests` run (and CI) does not
/// pay for it. `KENET_SCREEN_TOUR_LANG=en` launches the English UI and
/// `KENET_SCREEN_TOUR_VAULT=sample-en` the English content. The test writes scene timestamps to `KENET_APP_PREVIEW_CUES` (JSON: scene id to unix seconds)
/// so the recording script can place the voiceover. Run it through `.ajan/video/make-preview.sh`.
final class AppPreviewUITests: XCTestCase {
    private var vaultURL: URL?
    private var tour: ScreenTourDriver!
    private var cues: [(id: String, t: Double)] = []

    private let content = ScreenTourDriver.content
    private var isEnglish: Bool { ScreenTourDriver.vaultName == "sample-en" }
    private var lunch: String { isEnglish ? "Lunch" : "öğle yemeği" }
    private var entry: String {
        isEnglish
            ? "Lunch with \(content.firstName) at \(content.place)"
            : "\(content.firstName) ile \(content.place)'te \(lunch)"
    }

    override func setUpWithError() throws {
        guard ProcessInfo.processInfo.environment["KENET_APP_PREVIEW"] == "1" else {
            throw XCTSkip("App önizlemesi yalnız KENET_APP_PREVIEW=1 ile koşar (.ajan/video/make-preview.sh).")
        }
        continueAfterFailure = false
        vaultURL = try UITestSupport.prepareFixtureVault(named: ScreenTourDriver.vaultName)
    }

    override func tearDownWithError() throws {
        writeCues()
        if let vaultURL { try? FileManager.default.removeItem(at: vaultURL) }
    }

    @MainActor
    func testPreview() throws {
        let directory = cuesDirectory()
        let vault = try XCTUnwrap(vaultURL)
        XCUIDevice.shared.orientation = .portrait
        tour = ScreenTourDriver(
            directory: directory, vaultURL: vault, test: self, dumpsTree: false,
            launchArguments: ScreenTourDriver.defaultLanguage)
        defer { tour.app.terminate() }

        guard tour.id("screen.today").waitForExistence(timeout: 40) else { throw ScreenTourError("Bugün açılmadı") }
        tour.pause(2)
        mark("show")
        tour.pause(2)

        try typeEntry()
        try waitForChips()
        mark("typed")
        tour.pause(3.5)
        // Return submits the line: the day scene then shows it with both names linked.
        tour.app.typeText("\n")
        tour.pause(1)
        UITestSupport.dismissKeyboard(in: tour.app)
        try matchStatusBarTime()

        try tour.home("tab.days", marker: "screen.days", title: "Günlük")
        try scene("day", tour.row("27 Eyl").tap)

        try tour.home("tab.entities", marker: "screen.entities", title: "Kişiler ve Konumlar")
        try scene("person", tour.row(content.person).tap)

        try tour.home("tab.tasks", marker: "screen.tasks", title: "Görevler")
        try scene("kanban", tour.require(labels: ["Kanban"]).tap)

        try tour.home("tab.goals", marker: nil, title: "Hedefler")
        // The first goal row (reading, with its streak). A label query hits a container and opens another goal.
        try scene("goal", tour.app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.41)).tap, hold: 2.5)
        mark("scroll")
        swipeUpGently()
        tour.pause(3.5)

        // Leaving the goal page is not part of the video; the Today tab tap is.
        // The scroll took the back button off screen.
        tour.scrollToTop()
        try tour.goBack()
        try tour.home("tab.days", marker: "screen.days", title: nil)
        try scene("today", UITestSupport.tab(in: tour.app, identifier: "tab.today").tap)
    }

    // MARK: Scenes

    /// Cue, tap, then no queries: the recording from the cue on is the transition and a still page.
    @MainActor
    private func scene(_ id: String, _ tap: () -> Void, hold: TimeInterval = 6) throws {
        tour.pause(1)
        mark(id)
        tap()
        tour.pause(hold)
    }

    /// `KENET_UITEST_CLOCK` does not reach the time written on submit, so the new line would carry
    /// the recording's wall clock. Rewrite it in the app's throwaway vault copy to the 9:41 on screen.
    @MainActor
    private func matchStatusBarTime() throws {
        let vault = try XCTUnwrap(vaultURL.flatMap { UITestSupport.appVault(for: $0) })
        let files = FileManager.default.enumerator(at: vault, includingPropertiesForKeys: nil)
        let day = try XCTUnwrap(
            files?.compactMap { $0 as? URL }.first {
                $0.lastPathComponent == "\(ScreenTourDriver.tourDay).md"
            })
        var lines = try String(contentsOf: day, encoding: .utf8).components(separatedBy: "\n")
        let index = try XCTUnwrap(lines.lastIndex { $0.contains(lunch) })
        let time = try XCTUnwrap(lines[index].range(of: "[0-9]{2}:[0-9]{2}", options: .regularExpression))
        lines[index].replaceSubrange(time, with: "09:41")
        try lines.joined(separator: "\n").write(to: day, atomically: true, encoding: .utf8)
        tour.pause(2)
    }

    @MainActor
    private func typeEntry() throws {
        let field = UITestSupport.quickEntryField(in: tour.app)
        guard field.waitForExistence(timeout: 10) else { throw ScreenTourError("hızlı giriş alanı yok") }
        mark("type")
        UITestSupport.focus(field)
        // Slow on screen (one XCUITest event per letter); the edit speeds this stretch up.
        for character in entry {
            tour.app.typeText(String(character))
        }
        let typed = UITestSupport.typedText(in: field)
        if typed != entry { throw ScreenTourError("alan metni eksik: \(typed)") }
    }

    @MainActor
    private func waitForChips() throws {
        for name in [content.firstName, content.place] {
            let labels = ["Tanındı: \(name)", "Recognized: \(name)"]
            let chip = tour.app.buttons.matching(NSPredicate(format: "label IN %@", labels)).firstMatch
            guard chip.waitForExistence(timeout: 8) else { throw ScreenTourError("çip yok: \(name)") }
        }
    }

    @MainActor
    private func swipeUpGently() {
        let start = tour.app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72))
        let end = tour.app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.44))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.2)
    }

    // MARK: Cues

    private func cuesDirectory() -> URL {
        let path = ProcessInfo.processInfo.environment["KENET_APP_PREVIEW_DIR"] ?? NSTemporaryDirectory()
        let url = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @MainActor
    private func mark(_ id: String) {
        cues.append((id, Date().timeIntervalSince1970))
        tour.log("sahne \(id)")
        writeCues()
    }

    private func writeCues() {
        let path = ProcessInfo.processInfo.environment["KENET_APP_PREVIEW_CUES"] ?? ""
        guard !path.isEmpty else { return }
        let payload = Dictionary(cues.map { ($0.id, $0.t) }) { _, new in new }
        guard let data = try? JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        else { return }
        try? data.write(to: URL(fileURLWithPath: path), options: .atomic)
    }
}
