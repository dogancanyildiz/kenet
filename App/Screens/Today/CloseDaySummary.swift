import GoalTracking
import SwiftUI
import VaultFormat

/// What the day holds, for the number card and the last step of the close-day flow. Tasks and
/// events are counted by ``TodayPresentation``, so the sheet and Today never disagree.
struct CloseDaySummary {
    struct Goal: Identifiable {
        let id: String
        let name: String
        /// Nil for a milestone, which has no chain.
        let streak: Int?
    }

    let events: Int
    let completedTasks: [TaskRow]
    let remainingTasks: Int
    let goals: [Goal]
    /// People linked from the day's events and diary, each once, in the order they are written.
    let people: [String]

    var hasFinishedWork: Bool { !completedTasks.isEmpty || !goals.isEmpty }

    @MainActor
    init(presentation: TodayPresentation, day: DaySummary?, goals model: GoalDayModel, entities: [EntitySummary]) {
        events = presentation.eventCount
        completedTasks = presentation.completedTasksOfDay
        remainingTasks = presentation.closeDayTaskCount
        goals = model.goals.filter { Self.isFinished($0, in: model) }.map {
            Goal(id: $0.id, name: $0.name, streak: $0.kind == .milestone ? nil : model.status(for: $0).streak)
        }
        let byID = InkLinkMapping.entityIndex(entities)
        let texts = (day?.events.map(\.text) ?? []) + (day?.diary.map(\.text) ?? [])
        var seen: Set<String> = []
        people = texts.flatMap(\.spans).compactMap { span in
            guard let path = span.destination, let entity = byID[path], entity.kind == "person",
                seen.insert(path).inserted
            else { return nil }
            return entity.name
        }
    }

    /// Finished by the day's own record: a weekly goal met earlier in the week, with nothing
    /// written on this day, is complete on the strip but is not something done today.
    @MainActor
    static func isFinished(_ goal: GoalDefinition, in model: GoalDayModel) -> Bool {
        let status = model.status(for: goal)
        if goal.kind == .milestone { return status.completionDate == model.day }
        guard goal.period != .year, status.progress.isComplete else { return false }
        return switch model.value(for: goal) {
        case .boolean(let done): done
        case .number(let amount): amount > 0
        case nil: false
        }
    }
}

/// The last step: what was done today, from the records alone. Nothing left open is named here.
struct CloseDaySummaryStep: View {
    static let visibleTaskCount = 5

    let summary: CloseDaySummary
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: InkSpacing.section) {
            if summary.hasFinishedWork {
                line("Bugün bunları yaptın.")
            } else if summary.events == 0 {
                line("İyi geceler.")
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
            if !summary.people.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    meta(string("Anılan kişiler"))
                    Text(verbatim: summary.people.formatted(.list(type: .and).locale(locale)))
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
