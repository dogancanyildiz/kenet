import Foundation
import GoalTracking
import Observation
import VaultFormat
import VaultStore

/// What a finished goal or task can mean beyond itself (docs/screens.md, "Başarı bildirimi").
enum SuccessMoment: Hashable, Sendable {
    /// A daily goal's streak reached one of ``streakSteps``.
    case streak(goal: String, days: Int)
    /// The first day a daily goal's streak is longer than every earlier one.
    case record(goal: String, days: Int)
    case allGoals
    case lastTask

    static let streakSteps = [7, 30, 100, 365]
    /// An earlier longest streak shorter than this is no record to beat.
    static let minimumRecord = 7

    func text(locale: Locale) -> String {
        switch self {
        case .streak(let goal, let days):
            PresentationLocalization.string(localized: "\(goal): \(days) gün üst üste", locale: locale)
        case .record(let goal, let days):
            PresentationLocalization.string(localized: "\(goal): en uzun zincirin, \(days) gün", locale: locale)
        case .allGoals: PresentationLocalization.string(localized: "Bugünün hedefleri tamam", locale: locale)
        case .lastTask: PresentationLocalization.string(localized: "Bugünün görevleri bitti", locale: locale)
        }
    }
}

/// Haptics and the one-line success band. Only the app's own write paths report here
/// (``GoalDayModel/set(_:value:)``, ``IndexStore/completeTask(_:on:)``), after the write succeeded:
/// a load, a sync, a new day, Siri and geofences never do. Nothing is kept in the vault.
@MainActor @Observable
final class SuccessFeedback {
    /// One haptic: a new count each time, so equal ones in a row are both felt.
    struct Pulse: Equatable {
        var count = 0
        var completes = false
    }

    private struct Shown: Hashable {
        let moment: SuccessMoment
        let day: CalendarDate
    }

    private(set) var pulse = Pulse()
    private(set) var moment: SuccessMoment?
    /// Sheets that draw the band themselves; the page under them does not draw it too.
    var openSheets = 0
    /// The day whose moments count; tests set it.
    @ObservationIgnored var today: () -> CalendarDate = {
        LocalDay.today(at: AppLaunchPolicy.currentInstant(environment: ProcessInfo.processInfo.environment))
    }
    @ObservationIgnored private var shown: Set<Shown> = []
    @ObservationIgnored private var hiding: Task<Void, Never>?
    /// The check in flight; tests wait for it.
    @ObservationIgnored private(set) var checking: Task<Void, Never>?

    func vibrate(completes: Bool) { pulse = Pulse(count: pulse.count + 1, completes: completes) }

    /// Shows the first of `moments` (most valuable first). All of them count as shown for the day:
    /// marking, unmarking and marking again shows nothing the second time.
    func show(_ moments: [SuccessMoment], on day: CalendarDate) {
        guard day == today(), let best = moments.first else { return }
        let isNew = !shown.contains(Shown(moment: best, day: day))
        shown.formUnion(moments.map { Shown(moment: $0, day: day) })
        guard isNew else { return }
        moment = best
        hiding?.cancel()
        hiding = Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled { self?.moment = nil }
        }
    }

    /// Shows what `find` answers unless an undo or a newer check comes first.
    func check(_ find: @escaping @MainActor () async -> (SuccessMoment, CalendarDate)?) {
        checking?.cancel()
        checking = Task {
            guard let (moment, day) = await find(), !Task.isCancelled else { return }
            show([moment], on: day)
        }
    }

    /// An undo takes back what the band says.
    func hide() {
        checking?.cancel()
        hiding?.cancel()
        moment = nil
    }
}

extension GoalDayModel {
    /// After a successful write of `goal`, whose status was `before`.
    func reportSuccess(of goal: GoalDefinition, from before: GoalStatus) {
        let after = status(for: goal)
        guard after.progress.done > before.progress.done else { return store.success.hide() }
        let completes = after.progress.isComplete && !before.progress.isComplete
        store.success.vibrate(completes: completes)
        guard completes else { return }

        var moments: [SuccessMoment] = []
        if goal.period == .day {
            if SuccessMoment.streakSteps.contains(after.streak) {
                moments.append(.streak(goal: goal.name, days: after.streak))
            }
            if GoalStreakRecord.isBroken(goal: goal, logs: logs[goal.key] ?? [], status: after, today: day) {
                moments.append(.record(goal: goal.name, days: after.streak))
            }
        }
        // The goals Today counts ("Bugün 1/3 tamam").
        if goal.period != .year,
            goals.allSatisfy({ $0.period == .year || status(for: $0).progress.isComplete })
        {
            moments.append(.allGoals)
        }
        store.success.show(moments, on: day)
    }
}

enum GoalStreakRecord {
    /// Whether today is the first day the current streak is longer than every streak before it.
    static func isBroken(goal: GoalDefinition, logs: [GoalLog], status: GoalStatus, today: CalendarDate) -> Bool {
        guard status.streak > SuccessMoment.minimumRecord, status.streak == status.longestStreak,
            let first = logs.map(\.day).min()
        else { return false }
        // The streak counts done days only, so its first day is that many done days back.
        let done = GoalProgress.heatmap(definition: goal, logs: logs, from: first, to: today)
            .filter { $0.value == .full }.keys.sorted()
        guard let start = done.suffix(status.streak).first else { return false }
        let earlier = GoalProgress.compute(definition: goal, logs: logs.filter { $0.day < start }, today: today)
        return earlier.longestStreak >= SuccessMoment.minimumRecord && status.streak == earlier.longestStreak + 1
    }

    /// "30 güne 2 gün" or "Rekoruna 2 gün": the nearer one, when 3 days or fewer are left.
    static func upcomingText(status: GoalStatus, locale: Locale) -> String? {
        guard status.streak > 0 else { return nil }
        let step = SuccessMoment.streakSteps.first { $0 > status.streak }
        let toStep = step.map { $0 - status.streak } ?? .max
        let toRecord =
            status.longestStreak >= SuccessMoment.minimumRecord && status.longestStreak > status.streak
            ? status.longestStreak - status.streak : .max
        guard min(toStep, toRecord) <= 3 else { return nil }
        if let step, toStep <= toRecord {
            return PresentationLocalization.string(localized: "\(step) güne \(toStep) gün", locale: locale)
        }
        return PresentationLocalization.string(localized: "Rekoruna \(toRecord) gün", locale: locale)
    }
}
