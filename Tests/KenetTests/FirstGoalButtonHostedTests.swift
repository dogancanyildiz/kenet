#if os(macOS)
    import AppKit
    import SwiftUI
    import Testing
    import VaultFormat

    @testable import Kenet

    /// "İlk hedefini ekle" on Today: only once a published index says the vault has no goal.
    @MainActor @Suite(.serialized, .timeLimit(.minutes(1)))
    struct FirstGoalButtonHostedTests {
        private let watchdog = HostedTestWatchdog()

        @Test func modelSaysNoGoalsOnlyAfterAPublishedAnswer() async throws {
            let context = try TaskTestContext()
            defer { context.clean() }
            let early = GoalDayModel(store: context.store, day: context.today)
            #expect(!early.hasNoGoals)
            await early.load()
            #expect(!early.hasNoGoals, "an answer from before the vault opened")
            await context.start()
            let model = GoalDayModel(store: context.store, day: context.today)
            #expect(!model.hasNoGoals, "not loaded")
            await model.load()
            #expect(model.hasNoGoals)
            try await context.store.createGoal(name: "Koşu", period: .day, kind: .boolean, target: 1, unit: nil)
            await model.load()
            #expect(!model.hasNoGoals)
        }

        @Test func buttonOpensTheCreationSheetAndGoesWithTheFirstGoal() async throws {
            let context = try TaskTestContext()
            defer { context.clean() }
            await context.start()
            let mount = HostedLayout.Mount(
                GoalScreenEnvironment.wrap(
                    NavigationStack { DayView(store: context.store, date: context.today, isToday: true) },
                    context: context),
                size: CGSize(width: 720, height: 1200))
            let release = await HostedKenetWindow.claim(mount.window)
            defer {
                release()
                mount.close()
            }
            func button() -> HostedControls.Node? { HostedControls.node("button.firstGoal", in: mount) }
            guard await HostedControls.isAvailable(mount, until: { button() != nil }) else { return }
            let windows = Set(NSApp.windows.map(ObjectIdentifier.init))
            func sheets() -> [NSWindow] {
                NSApp.windows.filter {
                    !windows.contains(ObjectIdentifier($0)) && String(describing: type(of: $0)).contains("Sheet")
                }
            }
            try #require(button()).press()
            for _ in 0..<60 where sheets().isEmpty { await mount.settle(rounds: 1) }
            #expect(!sheets().isEmpty, "the creation sheet did not open")
            for sheet in sheets() { sheet.orderOut(nil) }

            try await context.store.createGoal(name: "Koşu", period: .day, kind: .boolean, target: 1, unit: nil)
            for _ in 0..<60 where button() != nil { await mount.settle(rounds: 1) }
            #expect(button() == nil)
        }

        @Test func pastDayAndAVaultWithGoalsHaveNoButton() async throws {
            for (sample, isToday) in [(true, true), (false, false)] {
                let context = try TaskTestContext(sample: sample)
                defer { context.clean() }
                await context.start()
                let mount = HostedLayout.Mount(
                    GoalScreenEnvironment.wrap(
                        NavigationStack { DayView(store: context.store, date: context.today, isToday: isToday) },
                        context: context),
                    size: CGSize(width: 720, height: 1200))
                defer { mount.close() }
                // The page has drawn its loaded day: the strip's goal, or the past day itself.
                let drawn = {
                    sample
                        ? HostedControls.texts(in: mount).contains { $0.contains("Su") }
                        : HostedControls.node("screen.day", in: mount) != nil
                }
                guard await HostedControls.isAvailable(mount, until: drawn) else { return }
                for _ in 0..<30 {
                    await mount.settle(rounds: 1)
                    #expect(HostedControls.node("button.firstGoal", in: mount) == nil)
                }
            }
        }
    }
#endif
