#if os(macOS)
    import AppKit
    import SwiftUI
    import Testing
    import VaultFormat

    @testable import Kenet

    /// Today's task card folded as on the iPhone: the "N devreden daha" row carries the header's
    /// "Hepsini bugüne", which also moves the tasks behind the fold.
    @MainActor @Suite(.serialized, .timeLimit(.minutes(1)))
    struct CarriedOverFoldHostedTests {
        private let watchdog = HostedTestWatchdog()

        @Test func foldedCarriedOverRowMovesAllToToday() async throws {
            let context = try TaskTestContext()
            defer { context.clean() }
            let url = context.root.appendingPathComponent("diary/2026-10-01.md")
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let tasks = (1...6).map { "- [ ] Devreden \($0) 📅 2026-10-01\n" }.joined()
            try Data(("## Tasks\n" + tasks).utf8).write(to: url)
            await context.start()
            let day = context.today
            let model = DayTasksModel(store: context.store, day: day, isToday: true)
            await model.load()
            let presentation = TodayPresentation(
                day: DaySummary(empty: day), groups: model.groups, goals: [], goalStatuses: [:],
                goalStatusesDay: nil, today: day, locale: Locale(identifier: "tr_TR"), calendar: .current,
                foldsOpenTasks: true, foldViewportHeight: 300)
            try #require(presentation.openTasksDisclosure == "3 devreden daha")

            let mount = HostedLayout.Mount(
                GoalScreenEnvironment.wrap(
                    DayTasksView(
                        store: context.store, date: day, isToday: true, model: model, presentation: presentation,
                        onExpandCarriedOver: {}, onExpandCompleted: {}),
                    context: context),
                size: CGSize(width: 400, height: 700))
            defer { mount.close() }
            func fold() -> HostedControls.Node? {
                HostedControls.nodes(in: mount).first { $0.label == "3 devreden daha" }
            }
            guard await HostedControls.isAvailable(mount, until: { fold() != nil }) else { return }
            let actions =
                try #require(fold()).object
                .perform(NSSelectorFromString("accessibilityCustomActions"))?.takeUnretainedValue()
                as? [NSAccessibilityCustomAction]
            let move = try #require(
                actions?.first { $0.name == HostedControls.word("Hepsini bugüne") },
                "actions: \(actions?.map(\.name) ?? [])")
            _ = move.handler?()
            var written = ""
            for _ in 0..<60 {
                await mount.settle(rounds: 1)
                written = try String(contentsOf: url, encoding: .utf8)
                if !written.contains("📅 2026-10-01") { break }
            }
            #expect(written.components(separatedBy: "📅 \(day)").count == 7, "file:\n\(written)")
        }

        /// The fold opened: every carried-over row says where it comes from, not only the first three.
        @Test func openedFoldLabelsEveryCarriedOverTask() async throws {
            let context = try TaskTestContext()
            defer { context.clean() }
            let url = context.root.appendingPathComponent("diary/2026-10-01.md")
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            let tasks = (1...6).map { "- [ ] Devreden \($0) 📅 2026-10-01\n" }.joined()
            try Data(("## Tasks\n" + tasks).utf8).write(to: url)
            await context.start()
            let day = context.today
            let model = DayTasksModel(store: context.store, day: day, isToday: true)
            await model.load()
            let presentation = TodayPresentation(
                day: DaySummary(empty: day), groups: model.groups, goals: [], goalStatuses: [:],
                goalStatusesDay: nil, today: day, locale: Locale(identifier: "tr_TR"), calendar: .current,
                isTasksExpanded: true, foldsOpenTasks: true, foldViewportHeight: 300)
            try #require(presentation.visibleOpenTasks.count == 6)

            let mount = HostedLayout.Mount(
                GoalScreenEnvironment.wrap(
                    DayTasksView(
                        store: context.store, date: day, isToday: true, model: model, presentation: presentation,
                        onExpandCarriedOver: {}, onExpandCompleted: {}),
                    context: context),
                size: CGSize(width: 400, height: 900))
            defer { mount.close() }
            func rows(_ words: String) -> Int {
                HostedControls.texts(in: mount).filter { $0.contains(words) }.count
            }
            guard await HostedControls.isAvailable(mount, until: { rows("Devreden 6") > 0 }) else { return }
            #expect(rows("devretti") == 6)
        }
    }
#endif
