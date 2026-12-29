import Foundation
import GoalTracking
import Testing
import VaultFormat
import VaultStore

@testable import Kenet

/// Haptics and the success band come only from the person's own successful write, for today, once.
@MainActor struct SuccessFeedbackTests {
    private let tr = Locale(identifier: "tr_TR")

    /// An empty vault whose "today" is the test context's day.
    private func opened() async throws -> TaskTestContext {
        let context = try TaskTestContext()
        await context.start()
        let today = context.today
        context.store.success.today = { today }
        // Each haptic is counted; ``completionsInARowAreOneHaptic()`` keeps the window.
        context.store.success.mergeWindow = .zero
        return context
    }

    private func goal(
        _ context: TaskTestContext, _ name: String = "Okuma", period: GoalPeriod = .day, target: Double = 1
    ) async throws {
        try await context.store.createGoal(
            name: name, period: period, kind: target == 1 ? .boolean : .number, target: target, unit: nil)
    }

    private func mark(_ context: TaskTestContext, _ key: String = "okuma", daysAgo: some Sequence<Int>) async throws {
        for back in daysAgo {
            try await context.store.setGoal(
                on: context.today.addingDays(-back)!, key: key, value: .boolean(true))
        }
    }

    private func model(_ context: TaskTestContext, day: CalendarDate? = nil) async -> GoalDayModel {
        let model = GoalDayModel(store: context.store, day: day ?? context.today)
        await model.load()
        return model
    }

    @Test func aStreakStepIsShownOnceADayAndUndoTakesItBack() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        try await mark(context, daysAgo: 1...6)
        let success = context.store.success
        let model = await model(context)
        // Loading, other writers (Siri, geofences, a sync's refresh) and drawing report nothing.
        #expect(success.pulse.count == 0 && success.moment == nil)

        let goal = try #require(model.goals.first)
        #expect(await model.toggle(goal))
        #expect(success.pulse == .init(count: 1, completes: true))
        #expect(success.moment == .streak(goal: "Okuma", days: 7))
        #expect(model.status(for: goal).streak == 7, "the band says the streak the page shows")

        #expect(await model.toggle(goal))
        #expect(success.pulse.count == 1 && success.moment == nil, "no haptic for an undo")
        #expect(await model.toggle(goal))
        #expect(success.pulse.count == 2 && success.moment == nil, "the same moment is not shown again")
    }

    @Test func aForgivenDayKeepsTheShownStreak() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        // The third day back was missed and forgiven: 7 done days over 8.
        try await mark(context, daysAgo: [1, 2, 4, 5, 6, 7])
        let model = await model(context)
        let goal = try #require(model.goals.first)
        #expect(await model.toggle(goal))
        #expect(context.store.success.moment == .streak(goal: "Okuma", days: model.status(for: goal).streak))
    }

    @Test func aRecordIsShownOnItsFirstDayOnly() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        try await goal(context, "Spor")
        // An earlier 8-day streak, a long gap, then 8 days up to yesterday.
        try await mark(context, daysAgo: Array(41...48) + Array(1...8))
        let model = await model(context)
        let goal = try #require(model.goals.first { $0.key == "okuma" })
        #expect(await model.toggle(goal))
        #expect(context.store.success.moment == .record(goal: "Okuma", days: 9))

        let tomorrow = context.today.addingDays(1)!
        context.store.success.hide()
        context.store.success.today = { tomorrow }
        let next = await self.model(context, day: tomorrow)
        #expect(await next.toggle(goal))
        #expect(next.status(for: goal).streak == 10)
        #expect(context.store.success.moment == nil, "the record is already broken")
    }

    @Test func aFirstStreakIsNoRecord() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        try await goal(context, "Spor")
        try await mark(context, daysAgo: Array(41...46) + Array(1...8))
        let model = await model(context)
        #expect(await model.toggle(try #require(model.goals.first { $0.key == "okuma" })))
        #expect(context.store.success.moment == nil, "6 days are too few for a record")
    }

    @Test func allGoalsNeedsEveryCountedGoalAndAnAmountOnTheWayIsLight() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        try await goal(context, "Su", target: 8)
        try await goal(context, "Kitap", period: .year, target: 20)
        let success = context.store.success
        let model = await model(context)
        let water = try #require(model.goals.first { $0.key == "su" })
        #expect(await model.toggle(try #require(model.goals.first { $0.key == "okuma" })))
        #expect(success.moment == nil)
        #expect(await model.set(water, value: .number(5)))
        #expect(success.pulse == .init(count: 2, completes: false))
        #expect(await model.set(water, value: .number(3)))
        #expect(success.pulse.count == 2, "a lowered amount is an undo")
        #expect(await model.set(water, value: .number(8)))
        #expect(success.pulse == .init(count: 3, completes: true))
        #expect(success.moment == .allGoals, "the yearly goal is not counted")
    }

    @Test func aPastDayShowsNoMomentOfToday() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        try await mark(context, daysAgo: 2...7)
        let model = await model(context, day: context.today.addingDays(-1)!)
        let goal = try #require(model.goals.first)
        #expect(await model.toggle(goal))
        #expect(model.status(for: goal).streak == 7)
        #expect(context.store.success.pulse.count == 1 && context.store.success.moment == nil)
    }

    @Test func aFailedWriteIsSilent() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context)
        #expect(await context.store.addTask(on: context.today, text: "Son", due: nil))
        let row = try await context.row("Son")
        let model = await model(context)
        let diary = context.root.appendingPathComponent("diary")
        let manager = FileManager.default
        try manager.setAttributes([.posixPermissions: 0o500], ofItemAtPath: diary.path)
        defer { try? manager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: diary.path) }
        #expect(await !model.toggle(try #require(model.goals.first)))
        #expect(await !TasksModel(store: context.store, today: { context.today }).toggle(row))
        #expect(context.store.success.pulse.count == 0 && context.store.success.moment == nil)
    }

    @Test func theLastTaskOfTheDay() async throws {
        let context = try await opened()
        defer { context.clean() }
        let store = context.store
        let today = context.today
        let tasks = TasksModel(store: store, today: { today })
        #expect(await store.addTask(on: today, text: "Yarın", due: today.addingDays(1)))
        #expect(await store.addTask(on: today, text: "Bir", due: today))
        #expect(await store.addTask(on: today, text: "İki", due: nil))

        #expect(await tasks.toggle(try await context.row("Bir")))
        await store.success.checking?.value
        #expect(store.success.pulse == .init(count: 1, completes: true) && store.success.moment == nil)
        #expect(await tasks.toggle(try await context.row("İki")))
        await store.success.checking?.value
        #expect(store.success.moment == .lastTask, "a task due tomorrow is not today's")

        #expect(await tasks.toggle(try await context.row("İki")))
        #expect(store.success.moment == nil && store.success.pulse.count == 2, "reopened")
        #expect(await tasks.toggle(try await context.row("İki")))
        await store.success.checking?.value
        #expect(store.success.moment == nil, "once a day")
    }

    @Test func aTaskOfAnotherDayIsNotTodaysLast() async throws {
        let context = try await opened()
        defer { context.clean() }
        let today = context.today
        #expect(await context.store.addTask(on: today, text: "Yarın", due: today.addingDays(1)))
        #expect(await TasksModel(store: context.store, today: { today }).toggle(try await context.row("Yarın")))
        await context.store.success.checking?.value
        #expect(context.store.success.pulse.count == 1 && context.store.success.moment == nil)
    }

    /// Carried over from yesterday and repeating daily: its next one is due today.
    @Test func aRecurringTaskThatComesBackTodayIsNotTheLast() async throws {
        let context = try await opened()
        defer { context.clean() }
        let store = context.store
        let today = context.today
        let daily = try #require(TaskRecurrence("every day"))
        #expect(
            await store.addTask(on: today, text: "Çiçek", due: today.addingDays(-1), recurrence: daily))
        let row = try await context.row("Çiçek")
        try await store.completeTask(row, on: today)
        await store.success.checking?.value
        let open = try await store.computeDayTasks(on: today).filter { !$0.isClosed }
        #expect(store.success.moment == nil)
        #expect(open.contains { $0.due == today }, "the next one is today's")
    }

    /// Dropping a card on Done or To do is the same completion and undo as the row's box.
    @Test func aBoardMoveReportsLikeTheBox() async throws {
        let context = try await opened()
        defer { context.clean() }
        let store = context.store
        #expect(await store.addTask(on: context.today, text: "Pano", due: context.today))
        try await store.moveTask(try await context.row("Pano"), to: .inProgress, on: context.today)
        #expect(store.success.pulse.count == 0)
        try await store.moveTask(try await context.row("Pano"), to: .done, on: context.today)
        await store.success.checking?.value
        #expect(store.success.pulse == .init(count: 1, completes: true) && store.success.moment == .lastTask)
        #expect(try await context.row("Pano").done == context.today)
        try await store.moveTask(try await context.row("Pano"), to: .todo, on: context.today)
        #expect(store.success.pulse.count == 1 && store.success.moment == nil)
    }

    /// The vault changes while the day's rows are asked for: the new vault has no open task either.
    @Test func anotherVaultsEmptyDayIsNotTheLastTask() async throws {
        let context = try await opened()
        defer { context.clean() }
        let store = context.store
        #expect(await store.addTask(on: context.today, text: "Son", due: context.today))
        let row = try await context.row("Son")
        let other = context.directory.appendingPathComponent("Other")
        try FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
        // The check is a task of its own: it starts only once this test waits, after the change began.
        try await store.completeTask(row, on: context.today)
        let checking = store.success.checking
        await store.select(other)
        await checking?.value
        #expect(store.vaultURL?.lastPathComponent == "Other")
        #expect(store.success.moment == nil)
    }

    @Test func completionsInARowAreOneHaptic() async throws {
        let success = SuccessFeedback()
        success.mergeWindow = .seconds(60)
        for _ in 0..<5 { success.vibrate(completes: true) }
        #expect(success.pulse.count == 1)
        success.vibrate(completes: false)
        #expect(success.pulse == .init(count: 2, completes: false), "an amount on the way is its own")
    }

    /// The ring moves only as it fills.
    @Test func onlyACompletingEditMovesTheRing() async throws {
        let context = try await opened()
        defer { context.clean() }
        try await goal(context, "Su", target: 8)
        let model = await model(context)
        let water = try #require(model.goals.first)
        func moves(_ amount: Double) -> Bool {
            model.completes(water, with: [GoalLog(day: context.today, value: .number(amount))])
        }
        #expect(moves(8) && !moves(5))
        #expect(await model.set(water, value: .number(8)))
        #expect(!moves(5) && !moves(9), "it is full already")
    }

    @Test func theUpcomingLineNamesTheNearerStep() async throws {
        let today = CalendarDate("2026-10-03")!
        let goal = try #require(GoalDefinition(id: "g", key: "g", name: "Okuma", period: .day, kind: .boolean))
        /// A streak of `streak` days up to yesterday, and an earlier one of `earlier` days.
        func line(_ streak: Int, earlier: Int = 0, locale: Locale) -> String? {
            let days = (streak > 0 ? Array(1...streak) : []) + (earlier > 0 ? Array(600..<600 + earlier) : [])
            let logs = days.map { GoalLog(day: today.addingDays(-$0)!, value: .boolean(true)) }
            let status = GoalProgress.compute(definition: goal, logs: logs, today: today)
            #expect(status.streak == streak)
            return GoalStreakRecord.upcomingText(goal: goal, logs: logs, status: status, today: today, locale: locale)
        }
        func text(_ streak: Int, _ earlier: Int = 0) -> String? { line(streak, earlier: earlier, locale: tr) }
        #expect(text(28) == "30 güne 2 gün")
        #expect(text(10, 12) == "Rekoruna 3 gün")
        #expect(text(12, 12) == "Rekoruna 1 gün", "the day that passes it, as the band says")
        #expect(text(13, 12) == nil && text(14, 12) == nil, "a running record has nothing ahead")
        #expect(text(27, 28) == "Rekoruna 2 gün")
        #expect(text(3, 5) == nil && text(4, 6) == "7 güne 3 gün", "6 days are no record")
        #expect(text(0, 7) == nil && text(20, 24) == nil && text(400) == nil)
        let en = Locale(identifier: "en_US")
        #expect(line(12, earlier: 12, locale: en) == "1 day to your record")
        #expect(line(11, earlier: 12, locale: en) == "2 days to your record")
    }

    @Test func onlyTheDayCountIsSemibold() {
        let text = SuccessMoment.streak(goal: "Set 7", days: 7).styledText(locale: tr)
        let strong = text.runs.filter { $0.inlinePresentationIntent == .stronglyEmphasized }
        #expect(strong.count == 1)
        #expect(strong.first.map { text.characters.distance(from: text.startIndex, to: $0.range.lowerBound) } == 7)
        #expect(SuccessMoment.streak(goal: "Set", days: 7).systemImage == "flame.fill")
        #expect(SuccessMoment.lastTask.systemImage == "checkmark.circle.fill")
    }

    @Test func theBandReadsInBothLanguages() {
        let en = Locale(identifier: "en_US")
        #expect(SuccessMoment.streak(goal: "Okuma", days: 30).text(locale: tr) == "Okuma: 30 gün üst üste")
        #expect(SuccessMoment.streak(goal: "Okuma", days: 30).text(locale: en) == "Okuma: 30 days in a row")
        #expect(SuccessMoment.record(goal: "Okuma", days: 9).text(locale: en) == "Okuma: your longest streak, 9 days")
        #expect(SuccessMoment.allGoals.text(locale: tr) == "Bugünün hedefleri tamam")
        #expect(SuccessMoment.lastTask.text(locale: en) == "Today's tasks are done")
    }
}
