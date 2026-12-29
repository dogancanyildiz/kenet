#if os(macOS)
    import AppKit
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
