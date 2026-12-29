import GoalTracking
import SwiftUI
import VaultFormat

/// What the day holds, for the number card and the last step of the close-day flow. Tasks and
/// events are counted by ``TodayPresentation``, so the sheet and Today never disagree.
struct CloseDaySummary {
    struct Goal: Identifiable {
        let id: String
        let name: String
        /// Nil for a milestone and a yearly goal: a chain of years says nothing about today.
        let streak: Int?
    }

    let events: Int
    let completedTasks: [TaskRow]
    let remainingTasks: Int
    let goals: [Goal]

    var hasFinishedWork: Bool { !completedTasks.isEmpty || !goals.isEmpty }

    @MainActor
    init(presentation: TodayPresentation, goals model: GoalDayModel) {
        events = presentation.eventCount
        completedTasks = presentation.completedTasksOfDay
        remainingTasks = presentation.closeDayTaskCount
        goals = model.goals.filter { Self.isFinished($0, in: model) }.map {
            Goal(
                id: $0.id, name: $0.name,
                streak: $0.kind == .milestone || $0.period == .year ? nil : model.status(for: $0).streak)
        }
    }

    /// Finished by the day's own record: a weekly goal met earlier in the week, with nothing
    /// written on this day, is complete on the strip but is not something done today. A yearly goal
    /// counts only on the day whose record takes it to its target.
    @MainActor
    static func isFinished(_ goal: GoalDefinition, in model: GoalDayModel) -> Bool {
        let status = model.status(for: goal)
        if goal.kind == .milestone { return status.completionDate == model.day }
        guard status.progress.isComplete else { return false }
        let hasRecord =
            switch model.value(for: goal) {
            case .boolean(let done): done
            case .number(let amount): amount > 0
            case nil: false
            }
        guard hasRecord, goal.period == .year else { return hasRecord }
        let earlier = (model.logs[goal.key] ?? []).filter { $0.day != model.day }
        return !GoalProgress.compute(definition: goal, logs: earlier, today: model.day).progress.isComplete
    }
}

/// The last step: what was done today, from the records alone. Nothing left open is named here.
struct CloseDaySummaryStep: View {
    static let visibleTaskCount = 5

    let summary: CloseDaySummary
    let people: [String]
    let writtenDays: (now: Int, before: Int)?
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: InkSpacing.section) {
            if summary.hasFinishedWork {
                line("Bugün bunları yaptın.")
            } else if summary.events == 0 {
                line("Bugün için bu kadar.")
            }
            if !summary.completedTasks.isEmpty {
                section(string("Görevler"), count: summary.completedTasks.count) {
                    ForEach(summary.completedTasks.prefix(Self.visibleTaskCount)) { row in
                        doneRow(row.text.plainText)
                    }
                    let hidden = summary.completedTasks.count - Self.visibleTaskCount
                    if hidden > 0 {
                        meta(TodayCopy.moreTasks(hidden, locale: locale))
                    }
                }
            }
            if !summary.goals.isEmpty {
                section(string("Hedefler")) {
                    ForEach(summary.goals) { goal in
                        doneRow(
                            goal.name,
                            detail: goal.streak.flatMap {
                                $0 > 0 ? GoalListPresentation.columnStreakLabel($0, locale: locale) : nil
                            })
                    }
                }
            }
            if summary.events > 0 {
                line("Bugün \(summary.events) olay yazdın.")
            }
            if let writtenDays {
                line("Bu hafta \(writtenDays.now) gün yazdın, geçen hafta aynı güne kadar \(writtenDays.before).")
            }
            if !people.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    meta(string("Anılan kişiler"))
                    Text(verbatim: people.formatted(.list(type: .and).locale(locale)))
                        .font(.ink.content)
                        .foregroundStyle(Color.ink.text)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func string(_ key: String.LocalizationValue) -> String {
        PresentationLocalization.string(localized: key, locale: locale)
    }

    private func line(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.ink.content)
            .foregroundStyle(Color.ink.text)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func meta(_ text: String) -> some View {
        Text(verbatim: text)
            .font(.ink.meta)
            .foregroundStyle(Color.ink.secondaryText)
    }

    private func section(
        _ title: String, count: Int? = nil, @ViewBuilder rows: () -> some View
    ) -> some View {
        let content = rows()
        return VStack(alignment: .leading, spacing: InkSpacing.row) {
            SectionHeader(title: title, count: count)
            InkCard(padded: true) {
                VStack(alignment: .leading, spacing: 12) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func doneRow(_ name: String, detail: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.ink.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: name)
                    .foregroundStyle(Color.ink.text)
                if let detail { meta(detail) }
            }
        }
        .font(.ink.content)
        .accessibilityElement(children: .combine)
    }
}
