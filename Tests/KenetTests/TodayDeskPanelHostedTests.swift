#if os(macOS)
    import SwiftUI
    import Testing
    import VaultFormat

    @testable import Kenet

    /// The Mac Today right panel over a real vault: its goal count follows the day file, its plus and
    /// its carried-over task's box write through the page's own models, once per click.
    @MainActor @Suite(.serialized, .timeLimit(.minutes(1)))
    struct TodayDeskPanelHostedTests {
        private let watchdog = HostedTestWatchdog()

        @Test func panelCountsTheGoalsMarkedInTheFile() async throws {
            let page = try await Page(day: "goals:\n  esneme: true\n")
            defer { page.close() }
            guard await page.isUp() else { return }
            for _ in 0..<40 where page.counters("1/3") < 2 { await page.mount.settle(rounds: 1) }
            // The strip's header and the panel's say the same.
            #expect(page.counters("1/3") == 2, "texts: \(HostedControls.texts(in: page.mount))")
            #expect(page.counters("0/3") == 0)
        }

        @Test func plusOnThePanelMarksOnceOnADoubleClick() async throws {
            let page = try await Page(day: "")
            defer { page.close() }
            guard await page.isUp() else { return }
            let label = "Esneme, artır"
            let plus = try #require(await page.enabled("today.desk.goalPlus", label: label))
            plus.press()
            plus.press()
            for _ in 0..<60 where !page.file().contains("esneme: true") { await page.mount.settle(rounds: 1) }
            await page.mount.settle(rounds: 12)
            #expect(page.file().contains("esneme: true"), "file:\n\(page.file())")
            #expect(page.counters("1/3") == 2)
            #expect(page.node("today.desk.goalPlus", label: label) == nil, "a marked goal has no plus to undo it")
        }

        @Test func numberGoalsAddOneOrOpenTheAmount() async throws {
            let page = try await Page(day: "goals:\n  su: 2\n")
            defer { page.close() }
            guard await page.isUp() else { return }
            #expect(page.node("today.desk.goalPlus", label: "Adım, artır") == nil)
            let plus = try #require(
                await page.enabled("today.desk.goalPlus", label: "Su, artır"))
            plus.press()
            plus.press()
            for _ in 0..<60 where !page.file().contains("su: 3") { await page.mount.settle(rounds: 1) }
            await page.mount.settle(rounds: 12)
            #expect(page.file().contains("su: 3\n"), "file:\n\(page.file())")

            let pencil = try #require(
                await page.enabled("today.desk.goalAmount", label: "Adım, miktar gir"))
            pencil.press()
            for _ in 0..<60 where HostedControls.node("field.goal.amount", in: page.mount) == nil {
                await page.mount.settle(rounds: 1)
            }
            #expect(HostedControls.node("field.goal.amount", in: page.mount) != nil)
        }

        @Test func boxOnThePanelCompletesTheCarriedOverTaskOnce() async throws {
            let page = try await Page(day: "", carried: "- [ ] Rapor taslağı 📅 \(Page.yesterday) 🔁 every day\n")
            defer { page.close() }
            guard await page.isUp() else { return }
            let box = try #require(await page.enabled("today.desk.carriedBox", label: "Tamamla, Rapor taslağı"))
            box.press()
            box.press()
            for _ in 0..<60 where !page.carriedFile().contains("- [x]") { await page.mount.settle(rounds: 1) }
            await page.mount.settle(rounds: 12)
            let lines = page.carriedFile().split(separator: "\n")
            #expect(lines.filter { $0.hasPrefix("- [x] Rapor taslağı") }.count == 1, "file:\n\(page.carriedFile())")
            #expect(lines.filter { $0.contains("Rapor taslağı") }.count == 2, "one next instance only")
        }

        @MainActor private struct Page {
            static var yesterday: CalendarDate { LocalDay.today().addingDays(-1)! }
            let context: TaskTestContext
            let mount: HostedLayout.Mount
            private let release: @MainActor () -> Void

            init(day: String, carried: String = "") async throws {
                let context = try TaskTestContext()
                self.context = context
                try context.writeGoal("Esneme", "key: esneme\nperiod: day\nkind: boolean\ntarget: 1\n")
                try context.writeGoal("Su", "key: su\nperiod: day\nkind: number\ntarget: 8\n")
                try context.writeGoal("Adım", "key: adim\nperiod: day\nkind: number\ntarget: 7500\n")
                let today = LocalDay.today()
                try context.writeDay(today, "---\ntype: diary\n\(day)---\n")
                try context.writeDay(Self.yesterday, "## Tasks\n\(carried)")
                await context.start()
                let mount = HostedLayout.Mount(
                    GoalScreenEnvironment.wrap(
                        NavigationStack { DayView(store: context.store, date: today, isToday: true) }
                            .environment(\.todayDeskChrome, TodayDeskChrome(showsPanel: true, onThisDay: nil))
                            .environment(\.locale, Locale(identifier: "tr_TR")),
                        context: context),
                    size: CGSize(width: 1100, height: 1600))
                self.mount = mount
                release = await HostedKenetWindow.claim(mount.window)
            }

            func close() {
                release()
                mount.close()
                context.clean()
            }
            func file() -> String { read(LocalDay.today()) }
            func carriedFile() -> String { read(Self.yesterday) }
            private func read(_ day: CalendarDate) -> String {
                (try? String(contentsOf: context.root.appendingPathComponent("diary/\(day).md"), encoding: .utf8)) ?? ""
            }
            /// How many section headers show this count.
            func counters(_ text: String) -> Int {
                HostedControls.texts(in: mount).filter { $0.hasSuffix(", " + text) }.count
            }
            func isUp() async -> Bool {
                await HostedControls.isAvailable(mount, until: { counters("0/3") + counters("1/3") > 0 })
            }
            func node(_ identifier: String, label: String) -> HostedControls.Node? {
                HostedControls.nodes(in: mount).first { $0.identifier == identifier && $0.label == label }
            }
            func enabled(_ identifier: String, label: String) async -> HostedControls.Node? {
                for _ in 0..<60 {
                    if let node = node(identifier, label: label), node.isEnabled { return node }
                    await mount.settle(rounds: 1)
                }
                Issue.record("no \(identifier) \(label): \(HostedControls.texts(in: mount))")
                return nil
            }
        }
    }

    extension TaskTestContext {
        fileprivate func writeGoal(_ name: String, _ fields: String) throws {
            try write("goals/\(name).md", "---\ntype: goal\nname: \(name)\n\(fields)---\n")
        }
        fileprivate func writeDay(_ day: CalendarDate, _ text: String) throws { try write("diary/\(day).md", text) }
        private func write(_ path: String, _ text: String) throws {
            let url = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(text.utf8).write(to: url)
        }
    }
#endif
