import XCTest

#if os(iOS)
    /// Fresh-install tour smoke: three pages, then onboarding; Skip jumps straight to onboarding.
    final class TourUITests: XCTestCase {
        override func setUpWithError() throws {
            continueAfterFailure = false
            UITestSupport.installSystemAlertMonitor(on: self)
        }

        @MainActor
        func testTourPagesThenOnboarding() throws {
            let app = launchTourApp()
            let tour = UITestSupport.element(in: app, identifier: "screen.tour")
            UITestSupport.waitForExistence(tour, timeout: 30)
            XCTAssertTrue(tour.exists)

            tapTourControl(in: app, identifier: "button.tour.next", labels: ["İleri", "Next"])
            UITestSupport.waitForExistence(
                UITestSupport.element(in: app, identifier: "screen.tour.tasks"), timeout: 10)
            tapTourControl(in: app, identifier: "button.tour.next", labels: ["İleri", "Next"])
            UITestSupport.waitForExistence(
                UITestSupport.element(in: app, identifier: "screen.tour.people"), timeout: 10)

            tapTourControl(in: app, identifier: "button.tour.start", labels: ["Başla", "Get started"])

            let onboarding = UITestSupport.element(in: app, identifier: "screen.onboarding")
            UITestSupport.waitForExistence(onboarding, timeout: 15)
            XCTAssertTrue(onboarding.exists)
            XCTAssertFalse(tour.exists)
        }

        /// Report PNGs when `KENET_TOUR_SHOTS` is set.
        /// - `KENET_TOUR_SHOTS_PREFIX=se-light` → walk 3 TR-light pages as `{prefix}-write|tasks|people`
        /// - `KENET_TOUR_SHOTS_FIRST=1` → only first page as `{prefix}-write`
        /// - `KENET_TOUR_SHOTS_AX=1` → walk 3 AX XXXL pages as `{prefix|-se-ax}-write|tasks|people`
        /// - `KENET_TOUR_SHOTS_LANG=en` → English (`ScreenTourDriver.english`)
        /// - default → TR light 3 pages (used when no prefix)
        @MainActor
        func testCaptureTourShotsForReport() throws {
            let env = ProcessInfo.processInfo.environment
            guard
                let directory = env["KENET_TOUR_SHOTS"] ?? env["TEST_RUNNER_KENET_TOUR_SHOTS"],
                !directory.isEmpty
            else {
                throw XCTSkip("Set KENET_TOUR_SHOTS to a directory to capture report screenshots")
            }
            let root = URL(fileURLWithPath: directory, isDirectory: true)
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            let prefix = env["KENET_TOUR_SHOTS_PREFIX"] ?? env["TEST_RUNNER_KENET_TOUR_SHOTS_PREFIX"]
            let axWalk = (env["KENET_TOUR_SHOTS_AX"] ?? env["TEST_RUNNER_KENET_TOUR_SHOTS_AX"]) == "1"
            let firstOnly =
                (env["KENET_TOUR_SHOTS_FIRST"] ?? env["TEST_RUNNER_KENET_TOUR_SHOTS_FIRST"]) == "1"
            let english =
                (env["KENET_TOUR_SHOTS_LANG"] ?? env["TEST_RUNNER_KENET_TOUR_SHOTS_LANG"]) == "en"
            let languages = english ? ScreenTourDriver.english : ScreenTourDriver.turkish

            func capture(_ name: String) {
                let image = XCUIScreen.main.screenshot().image
                guard let data = image.pngData() else { return }
                try? data.write(to: root.appendingPathComponent("\(name).png"))
            }

            func walkPages(prefix: String, app: XCUIApplication) {
                UITestSupport.waitForExistence(
                    UITestSupport.element(in: app, identifier: "screen.tour"), timeout: 30)
                capture("\(prefix)-write")
                if firstOnly { return }
                tapTourControl(in: app, identifier: "button.tour.next", labels: ["İleri", "Next"])
                UITestSupport.waitForExistence(
                    UITestSupport.element(in: app, identifier: "screen.tour.tasks"), timeout: 10)
                capture("\(prefix)-tasks")
                tapTourControl(in: app, identifier: "button.tour.next", labels: ["İleri", "Next"])
                UITestSupport.waitForExistence(
                    UITestSupport.element(in: app, identifier: "screen.tour.people"), timeout: 10)
                capture("\(prefix)-people")
            }

            XCUIDevice.shared.appearance = .light

            if axWalk {
                let name = (prefix?.isEmpty == false) ? prefix! : "se-ax"
                let app = launchTourApp(
                    languages: languages,
                    contentSize: "UICTContentSizeCategoryAccessibilityXXXL")
                walkPages(prefix: name, app: app)
                app.terminate()
                return
            }

            if let prefix, !prefix.isEmpty {
                let app = launchTourApp(languages: languages)
                walkPages(prefix: prefix, app: app)
                app.terminate()
                return
            }

            let light = launchTourApp(languages: languages)
            walkPages(prefix: english ? "en-light" : "tr-light", app: light)
            light.terminate()
        }

        @MainActor
        func testSkipJumpsToOnboarding() throws {
            let app = launchTourApp()
            let tour = UITestSupport.element(in: app, identifier: "screen.tour")
            UITestSupport.waitForExistence(tour, timeout: 30)

            tapTourControl(in: app, identifier: "button.tour.skip", labels: ["Geç", "Skip"])

            let onboarding = UITestSupport.element(in: app, identifier: "screen.onboarding")
            UITestSupport.waitForExistence(onboarding, timeout: 15)
            XCTAssertTrue(onboarding.exists)
            XCTAssertFalse(tour.exists)
        }

        /// Prefers the accessibility identifier; falls back to the visible localized label.
        @MainActor
        private func tapTourControl(in app: XCUIApplication, identifier: String, labels: [String]) {
            let byId = UITestSupport.element(in: app, identifier: identifier)
            if byId.waitForExistence(timeout: 3) {
                byId.tap()
                return
            }
            for label in labels {
                let button = app.buttons[label]
                if button.waitForExistence(timeout: 2) {
                    button.tap()
                    return
                }
            }
            XCTFail("Tour control missing: \(identifier) / \(labels)")
        }

        @MainActor
        private func launchTourApp(
            languages: [String] = ScreenTourDriver.turkish,
            contentSize: String = "UICTContentSizeCategoryL"
        ) -> XCUIApplication {
            let app = XCUIApplication()
            app.launchEnvironment["KENET_UITEST_TOUR"] = "1"
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize]
            app.launchArguments += languages
            app.launch()
            // No Today tab yet — do not call `activateSystemAlertMonitor` (it taps `tab.today`).
            UITestSupport.relaunchIfNotDrawn(app)
            return app
        }
    }
#endif
