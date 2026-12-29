#if os(macOS)
    import AppKit
    import GoalTracking
    import SwiftUI
    import Testing
    import VaultFormat

    @testable import Kenet

    /// The split shell with a goal page asked for its amount: the field takes the focus each time it
    /// is asked, and only then.
    @MainActor @Suite(.serialized, .timeLimit(.minutes(1)))
    struct GoalAmountFocusHostedTests {
        private let watchdog = HostedTestWatchdog()

        /// "Miktar gir" in the list column: on a goal not selected yet and on the one already open.
        @Test func requestInTheListColumnFocusesTheFieldOnce() async throws {
            let shell = try await Shell()
            defer { shell.close() }
            let water = "goals/Su.md"
            shell.navigation.section = .goals
            shell.navigation.selectedGoal = water
            shell.navigation.goalAmountRequest = water
            guard await shell.showsField() else { return }
            #expect(await shell.focuses(), "a newly selected goal")
            #expect(shell.navigation.goalAmountRequest == nil, "taken once")

            shell.mount.window.makeFirstResponder(nil)
            await shell.mount.settle(rounds: 8)
            #expect(!shell.isFocused)
            shell.navigation.goalAmountRequest = water
            #expect(await shell.focuses(), "the goal already open")

            // Another goal and back by a plain selection: no focus.
            shell.mount.window.makeFirstResponder(nil)
            shell.navigation.selectedGoal = nil
            await shell.mount.settle(rounds: 8)
            shell.navigation.selectedGoal = water
            guard await shell.showsField() else { return }
            await shell.mount.settle(rounds: 20)
            #expect(!shell.isFocused, "a plain selection")
        }

        /// The chain widget's number goal: from another section to its page over Today, focused; asked
        /// again while open, focused again; another goal replaces the page.
        @Test func widgetGoalOpensOverTodayWithTheFieldFocused() async throws {
            let shell = try await Shell()
            defer { shell.close() }
            let goals = try await shell.context.store.goalDefinitions()
            let water = try #require(goals.first { $0.key == "su" })
            let other = try #require(goals.first { $0.kind == .number && $0.key != "su" })
            shell.navigation.section = .goals
            await shell.mount.settle(rounds: 8)

            shell.intents.openToday()
            shell.intents.openGoal(water)
            guard await shell.showsField() else { return }
            #expect(shell.navigation.section == .today)
            #expect(await shell.focuses())
            #expect(shell.intents.goalRequest == nil && shell.navigation.goalAmountRequest == nil)

            shell.mount.window.makeFirstResponder(nil)
            await shell.mount.settle(rounds: 8)
            shell.intents.openToday()
            shell.intents.openGoal(water)
            #expect(await shell.focuses(), "the same goal again")
            #expect(HostedControls.node("field.goal.amount", in: shell.mount) != nil)

            shell.intents.openToday()
            shell.intents.openGoal(other)
            for _ in 0..<60 where !shell.fieldLabel.contains(shell.target(of: other)) {
                await shell.mount.settle(rounds: 1)
            }
            #expect(shell.fieldLabel.contains(shell.target(of: other)), "field: \(shell.fieldLabel)")
        }

        @MainActor private struct Shell {
            let context: TaskTestContext
            let navigation = ShellNavigationState()
            let intents = IntentNavigation()
            let mount: HostedLayout.Mount
            private let release: @MainActor () -> Void

            init() async throws {
                let context = try TaskTestContext(sample: true)
                self.context = context
                await context.start()
                let mount = HostedLayout.Mount(
                    GoalScreenEnvironment.wrap(
                        MacNavigation(store: context.store, navigation: navigation)
                            .environment(intents)
                            .environment(\.locale, Locale(identifier: "tr_TR")),
                        context: context),
                    size: CGSize(width: 1280, height: 800), bridgesToolbar: true)
                self.mount = mount
                release = await HostedKenetWindow.claim(mount.window)
                await mount.settle(rounds: 12)
            }

            func close() {
                release()
                mount.close()
                context.clean()
            }
            var fieldLabel: String { HostedControls.node("field.goal.amount", in: mount)?.label ?? "" }
            /// The goal's target and unit, as the field's label says them.
            func target(of goal: GoalDefinition) -> String {
                goal.target.formatted(.number.locale(Locale(identifier: "tr_TR"))) + (goal.unit.map { " " + $0 } ?? "")
            }
            /// The field editor of a text field holds the window's focus.
            var isFocused: Bool { (mount.window.firstResponder as? NSTextView)?.isFieldEditor == true }
            func focuses() async -> Bool {
                for _ in 0..<60 where !isFocused { await mount.settle(rounds: 1) }
                return isFocused
            }
            func showsField() async -> Bool {
                await HostedControls.isAvailable(
                    mount, until: { HostedControls.node("field.goal.amount", in: mount) != nil })
            }
        }
    }
#endif
