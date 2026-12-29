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
        @Test(arguments: [ShellKind.split, .tabs])
        func widgetGoalOpensOverTodayWithTheFieldFocused(_ kind: ShellKind) async throws {
            let shell = try await Shell(kind)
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

        /// A goal's editor with a typed name, open over the page the widget's goal would replace: the
        /// page, the editor and the text stay, in the split shell and in the iPhone's tabs.
        @Test(arguments: [ShellKind.split, .tabs])
        func widgetGoalLeavesAnOpenEditorAlone(_ kind: ShellKind) async throws {
            let shell = try await Shell(kind)
            defer { shell.close() }
            shell.orderIn()
            let goals = try await shell.context.store.goalDefinitions()
            let water = try #require(goals.first { $0.key == "su" })
            let other = try #require(goals.first { $0.kind == .number && $0.key != "su" })
            if kind == .split {
                shell.navigation.section = .goals
                shell.navigation.selectedGoal = water.id
            } else {
                shell.intents.openToday()
                shell.intents.openGoal(water)
            }
            guard await shell.showsField() else { return }
            let edit = try #require(HostedControls.node("button.goal.edit", in: shell.mount))
            let before = Set(NSApp.windows.map(ObjectIdentifier.init))
            edit.press()
            var editor: (window: NSWindow, field: NSTextField)?
            for _ in 0..<60 where editor == nil {
                await shell.mount.settle(rounds: 1)
                for window in NSApp.windows where !before.contains(ObjectIdentifier(window)) {
                    if let field = Self.textField(in: window.contentView) { editor = (window, field) }
                }
            }
            let (window, field) = try #require(editor, "the goal editor did not open")
            defer { window.orderOut(nil) }
            #expect(PresentedSheet.depth == 1, "the app's own check sees the sheet")
            window.makeFirstResponder(field)
            (window.firstResponder as? NSTextView)?
                .insertText("Yarım ", replacementRange: NSRange(location: 0, length: 0))
            await shell.mount.settle(rounds: 4)
            try #require(field.stringValue.contains("Yarım"))

            shell.intents.openToday()
            shell.intents.openGoal(other)
            shell.notifications.open(.tasks)
            await shell.mount.settle(rounds: 30)
            #expect(window.isVisible && field.window === window, "the editor closed")
            #expect(field.stringValue.contains("Yarım"), "field: \(field.stringValue)")
            #expect(shell.fieldLabel.contains(shell.target(of: water)), "the page under it: \(shell.fieldLabel)")
            #expect(shell.intents.goalRequest == nil, "nothing left to open later")
        }

        /// Settings closes on the same tap; the goal opens once it is gone.
        @Test func widgetGoalOpensAfterSettingsCloses() async throws {
            let shell = try await Shell(.tabs)
            defer { shell.close() }
            let water = try #require(try await shell.context.store.goalDefinitions().first { $0.key == "su" })
            shell.orderIn()
            shell.navigation.showingSettings = true
            for _ in 0..<60 where PresentedSheet.depth == 0 { await shell.mount.settle(rounds: 1) }
            try #require(PresentedSheet.depth == 1 && shell.intents.shellSheets.count == 1, "Settings did not open")
            // A sheet of a window that is no shell (Mac Settings) holds nothing back.
            let other = NSWindow(
                contentRect: mount(offscreen: 300), styleMask: [.titled], backing: .buffered, defer: false)
            other.isReleasedWhenClosed = false
            let extra = NSWindow(
                contentRect: mount(offscreen: 200), styleMask: [.titled], backing: .buffered, defer: false)
            extra.isReleasedWhenClosed = false
            other.alphaValue = 0.01
            other.orderBack(nil)
            other.beginSheet(extra, completionHandler: { _ in })
            defer {
                other.endSheet(extra)
                other.close()
            }
            #expect(other.attachedSheet === extra && PresentedSheet.depth == 1)
            shell.intents.openToday()
            shell.intents.openGoal(water)
            #expect(shell.intents.goalRequest != nil, "waits for Settings")
            guard await shell.showsField() else { return }
            #expect(PresentedSheet.depth == 0 && !shell.navigation.showingSettings)
            #expect(await shell.focuses())
        }

        /// The Goals tab holds the same goal's page: the page over Today takes the focus.
        @Test func widgetGoalFocusesOverTodayWithTheSameGoalOpenInAnotherTab() async throws {
            let shell = try await Shell(.tabs)
            defer { shell.close() }
            let water = try #require(try await shell.context.store.goalDefinitions().first { $0.key == "su" })
            shell.navigation.selectedTab = .goals
            func card() -> HostedControls.Node? {
                HostedControls.nodes(in: shell.mount).first { $0.label.hasPrefix("Su, 0/8") }
            }
            guard await HostedControls.isAvailable(shell.mount, until: { card() != nil }) else { return }
            try #require(card()).press()
            guard await shell.showsField() else { return }
            await shell.mount.settle(rounds: 8)
            #expect(!shell.isFocused)

            shell.intents.openToday()
            shell.intents.openGoal(water)
            #expect(await shell.focuses())
            #expect(shell.navigation.selectedTab == .today)
            #expect(shell.navigation.goalAmountRequest == nil, "no request left for the other tab")
        }

        private func mount(offscreen side: CGFloat) -> NSRect {
            NSRect(x: -20_000, y: -20_000, width: side, height: side)
        }

        private static func textField(in view: NSView?) -> NSTextField? {
            guard let view else { return nil }
            if let field = view as? NSTextField, field.isEditable { return field }
            return view.subviews.lazy.compactMap(textField(in:)).first
        }

        @MainActor private struct Shell {
            let context: TaskTestContext
            let navigation = ShellNavigationState()
            let intents = IntentNavigation()
            let notifications: NotificationService
            let mount: HostedLayout.Mount
            private let release: @MainActor () -> Void

            init(_ kind: ShellKind = .split) async throws {
                let context = try TaskTestContext(sample: true)
                self.context = context
                await context.start()
                let navigation = navigation
                let intents = intents
                let notifications = NotificationService(
                    center: FakeNotificationCenter(), defaults: context.defaults.defaults)
                notifications.canLeavePage = { intents.canLeavePage() }
                self.notifications = notifications
                let mount = HostedLayout.Mount(
                    GoalScreenEnvironment.wrap(
                        Group {
                            if kind == .split {
                                MacNavigation(store: context.store, navigation: navigation)
                            } else {
                                PhoneNavigation(store: context.store, navigation: navigation)
                                    .environment(navigation)
                            }
                        }
                        .environment(intents)
                        .environment(notifications)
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
            /// AppKit attaches a sheet, and SwiftUI finishes closing it, only for an ordered window. It
            /// stays off the desktop and does not become key.
            func orderIn() {
                let origin = mount.window.frame.origin
                mount.window.alphaValue = 0.01
                mount.window.orderBack(nil)
                mount.window.setFrameOrigin(origin)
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
