import GoalTracking
import Summaries
import SwiftUI
import VaultFormat

#if os(macOS)
    /// Sections shared by the Mac Today right panel and the folded-under-grid layout.
    struct TodayDeskPanelSections: View {
        let store: IndexStore
        let plan: TodayDeskPlan
        let day: CalendarDate
        let goals: [GoalDefinition]
        /// By goal key (``TodayPresentation/goalStatuses(_:)``), not by file.
        let statuses: [String: GoalStatus]
        /// The page's own editing models: the panel writes through them, like the page's rows.
        let goalModel: GoalDayModel
        let tasksModel: DayTasksModel
        let onThisDay: OnThisDay?
        let closeDayLabel: String?
        let closeDaySymbol: String
        let onCloseDay: () -> Void
        let onOpenGoal: (GoalDefinition) -> Void
        let onEnterAmount: (GoalDefinition) -> Void
        /// Blocks to draw, in order (``TodayDeskPlan/panelSections(isFolded:)``); each still hides
        /// when it has nothing to show.
        var sections: [TodayDeskPlan.PanelSection] = TodayDeskPlan.PanelSection.allCases
        /// When true, draws the "Bugün" header (right panel only).
        var showsHeader = true

        @Environment(\.locale) private var locale
        @Environment(\.calendar) private var calendar
        @Environment(GeofenceService.self) private var geofences: GeofenceService?
        /// The strip's "+" size.
        @ScaledMetric(relativeTo: .body) private var markSide: CGFloat = 30

        var body: some View {
            VStack(alignment: .leading, spacing: InkSpacing.section) {
                if showsHeader { header }
                ForEach(sections, id: \.self) { section in
                    self.section(section)
                }
            }
        }

        @ViewBuilder
        private func section(_ section: TodayDeskPlan.PanelSection) -> some View {
            switch section {
            case .nextEvent:
                if let event = plan.nextEvent {
                    nextEventCard(event)
                }
            case .nextTask:
                if let next = plan.nextTimedTask {
                    nextTaskCard(next.task, time: next.time)
                }
            case .goals:
                if !goals.isEmpty {
                    goalsSection
                }
            case .carriedOver:
                if !plan.carriedPreview.isEmpty {
                    carriedSection
                }
            case .onThisDay:
                if let onThisDay {
                    onThisDayCard(onThisDay)
                }
            case .closeDay:
                if let closeDayLabel {
                    closeDayButton(closeDayLabel)
                }
            }
        }

        private var header: some View {
            HStack(alignment: .firstTextBaseline) {
                Text("Bugün")
                    .font(.ink.dayName.weight(.semibold))
                    .foregroundStyle(Color.ink.text)
                Spacer(minLength: 8)
                Text(verbatim: weekdayCaption)
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
            }
        }

        private var weekdayCaption: String {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = locale
            formatter.setLocalizedDateFormatFromTemplate("EEEE d MMMM")
            return formatter.string(from: LocalDay.instant(for: day))
        }

        private func nextEventCard(_ event: EventRow) -> some View {
            let time = event.time
            let timeText = time.map { EventTimeFormat.string(for: $0, locale: locale) }
            return DeskNextItemCard(
                time: timeText,
                timeFont: .system(.largeTitle, design: .default, weight: .bold).monospacedDigit(),
                bar: TimelineEventColor.color(for: event, store: store),
                meta: "Sıradaki olay",
                title: event.text.plainText,
                titleLineLimit: 3,
                padding: EdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14),
                accessibilityLabel: [
                    PresentationLocalization.string(localized: "Sıradaki olay", locale: locale),
                    timeText,
                    event.text.plainText,
                ].compactMap { $0 }.joined(separator: ", "))
        }

        private func nextTaskCard(_ task: TaskRow, time: EventTime) -> some View {
            let timeText = EventTimeFormat.string(for: time, locale: locale)
            let title = DaySchedulePresentation.strippingLeadingTime(from: task.text.plainText)
            return DeskNextItemCard(
                time: timeText,
                timeFont: .system(.title2, design: .default, weight: .bold).monospacedDigit(),
                bar: ProjectColor.color(for: task.project),
                meta: "Sonraki görev",
                title: title,
                titleLineLimit: 2,
                padding: EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14),
                accessibilityLabel: [
                    PresentationLocalization.string(localized: "Sonraki görev", locale: locale),
                    timeText,
                    title,
                ].joined(separator: ", "))
        }

        private var goalsSection: some View {
            let done = goals.filter { statuses[$0.key]?.progress.isComplete == true }.count
            return VStack(alignment: .leading, spacing: InkSpacing.row) {
                SectionHeader(
                    title: PresentationLocalization.string(localized: "Hedefler", locale: locale),
                    counter: "\(done)/\(goals.count)")
                InkCard(padded: false) {
                    ForEach(Array(goals.enumerated()), id: \.element.id) { index, goal in
                        if index > 0 { InkCardDivider() }
                        // Side by side: a second click on the mark never lands on the open button.
                        HStack(spacing: 10) {
                            Button {
                                onOpenGoal(goal)
                            } label: {
                                HStack(spacing: 10) {
                                    GoalRing(
                                        progress: statuses[goal.key]?.progress.fraction ?? 0,
                                        diameter: 24)
                                    Text(verbatim: goal.name)
                                        .font(.ink.content)
                                        .foregroundStyle(Color.ink.text)
                                        .lineLimit(1)
                                    Spacer(minLength: 0)
                                    if let status = statuses[goal.key],
                                        let value = GoalRowPresentation.valueText(
                                            goal: goal, status: status, locale: locale)
                                    {
                                        Text(verbatim: value)
                                            .font(.ink.meta)
                                            .foregroundStyle(Color.ink.secondaryText)
                                    }
                                }
                                .padding(.vertical, 10)
                                .frame(minHeight: TapTarget.minimumLength)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            goalAction(goal)
                        }
                        .padding(.horizontal, InkSpacing.cardPadding)
                    }
                }
            }
        }

        /// The strip card's trailing slot: "+" marks or adds one, a large number goal's pencil opens
        /// its amount, a marked goal shows a check (the strip's ring takes the mark back).
        @ViewBuilder private func goalAction(_ goal: GoalDefinition) -> some View {
            if goal.kind != .number && goalModel.isComplete(for: goal) {
                Image(systemName: "checkmark")
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
                    .frame(width: markSide, height: markSide)
                    .accessibilityLabel(Text("Tamamlandı"))
            } else {
                let adds = GoalAmountPresentation.usesQuickIncrement(goal)
                Button {
                    if adds { Task { await addToGoal(goal) } } else { onEnterAmount(goal) }
                } label: {
                    Image(systemName: adds ? "plus" : "pencil")
                        .font(.ink.meta.weight(.semibold))
                        .foregroundStyle(Color.ink.accent)
                        .frame(width: markSide, height: markSide)
                        .background(Circle().fill(Color.ink.accentSoft))
                        .opacity(goalModel.canEdit ? 1 : InkGoalRowTrailing.busyPlusOpacity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(adds && !goalModel.canEdit)
                .accessibilityLabel(adds ? Text("\(goal.name), artır") : Text("\(goal.name), miktar gir"))
                .accessibilityIdentifier(adds ? Self.goalPlusIdentifier : Self.goalAmountIdentifier)
            }
        }

        /// Through the page's model, which refuses an edit while another is being written.
        private func addToGoal(_ goal: GoalDefinition) async {
            let saved: Bool
            if goal.kind == .number {
                let current: Double =
                    if case .number(let number) = goalModel.value(for: goal) { number } else { 0 }
                saved = await goalModel.set(goal, value: .number(current + 1))
            } else {
                // A queued second click must not take the mark back.
                guard !goalModel.isComplete(for: goal) else { return }
                saved = await goalModel.toggle(goal)
            }
            if saved { geofences?.clearLockedMarkNotice() }
        }

        /// Hosted tests find the panel's controls by these: the page has the same goals and tasks.
        static let goalPlusIdentifier = "today.desk.goalPlus"
        static let goalAmountIdentifier = "today.desk.goalAmount"
        static let carriedBoxIdentifier = "today.desk.carriedBox"

        private var carriedSection: some View {
            VStack(alignment: .leading, spacing: InkSpacing.row) {
                SectionHeader(
                    title: PresentationLocalization.string(
                        localized: "Devreden görevler", locale: locale),
                    count: plan.carriedPreview.count + plan.hiddenCarriedCount)
                InkCard(padded: false) {
                    ForEach(Array(plan.carriedPreview.enumerated()), id: \.element.id) {
                        index, task in
                        if index > 0 { InkCardDivider() }
                        HStack(alignment: .top, spacing: 10) {
                            let isBusy =
                                tasksModel.completing.contains(task.id) || !store.canAddEvent
                            TaskBox(
                                state: TaskBoxPresentation(
                                    row: task, isCompleted: tasksModel.completed.contains(task.id)
                                ).state,
                                action: isBusy ? nil : { Task { await tasksModel.complete(task) } },
                                accessibilityLabel: "Tamamla, \(task.text.plainText)"
                            )
                            .accessibilityIdentifier(Self.carriedBoxIdentifier)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: task.text.plainText)
                                    .font(.ink.content)
                                    .foregroundStyle(Color.ink.text)
                                    .lineLimit(2)
                                if let due = task.due {
                                    Label {
                                        Text(
                                            verbatim: TodayPresentation.carriedOverDate(
                                                due, today: day, locale: locale, calendar: calendar))
                                    } icon: {
                                        Image(systemName: "arrow.uturn.backward")
                                    }
                                    .font(.ink.meta)
                                    .foregroundStyle(Color.ink.warning)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, InkSpacing.cardPadding)
                        .padding(.vertical, 10)
                    }
                }
                if plan.hiddenCarriedCount > 0 {
                    Text(
                        verbatim: String(
                            localized: "\(plan.hiddenCarriedCount) devreden daha",
                            bundle: PresentationLocalization.bundle(locale), locale: locale)
                    )
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
                    .padding(.horizontal, 4)
                }
            }
        }

        private func onThisDayCard(_ entry: OnThisDay) -> some View {
            let presentation = OnThisDayPresentation(entry: entry, today: day, locale: locale)
            return HStack(alignment: .center, spacing: 12) {
                Text(verbatim: presentation.year)
                    .font(.ink.dayName.weight(.semibold))
                    .foregroundStyle(Color.ink.secondaryText)
                    .frame(width: 48, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Bu gün geçmişte")
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                    Text(verbatim: presentation.names)
                        .font(.ink.content)
                        .foregroundStyle(Color.ink.text)
                        .lineLimit(2)
                    Text(verbatim: presentation.caption)
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                    .fill(Color.ink.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                            .stroke(Color.ink.rule, lineWidth: 1))
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text(verbatim: presentation.spoken))
        }

        private func closeDayButton(_ label: String) -> some View {
            Button(action: onCloseDay) {
                Label {
                    Text(verbatim: label)
                } icon: {
                    Image(systemName: closeDaySymbol)
                }
                .font(.ink.byline.weight(.semibold))
                .foregroundStyle(Color.ink.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color.ink.accent))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("button.closeDay")
            .padding(.top, 8)
        }
    }

    /// Shared skeleton for the desk's next-event and next-task cards.
    struct DeskNextItemCard: View {
        var time: String?
        var timeFont: Font
        var bar: Color
        var meta: LocalizedStringKey
        var title: String
        var titleLineLimit: Int
        var padding: EdgeInsets
        var accessibilityLabel: String

        var body: some View {
            HStack(alignment: .top, spacing: 10) {
                if let time {
                    Text(verbatim: time)
                        .font(timeFont)
                        .foregroundStyle(Color.ink.text)
                        .frame(minWidth: 72, alignment: .leading)
                }
                Rectangle()
                    .fill(bar)
                    .frame(width: InkSize.timelineBar)
                    .clipShape(Capsule())
                VStack(alignment: .leading, spacing: 4) {
                    Text(meta)
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                    Text(verbatim: title)
                        .font(.ink.content)
                        .foregroundStyle(Color.ink.text)
                        .lineLimit(titleLineLimit)
                }
                Spacer(minLength: 0)
            }
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                    .fill(Color.ink.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                            .stroke(Color.ink.rule, lineWidth: 1))
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text(verbatim: accessibilityLabel))
        }
    }

    /// Mac Today right panel (300 pt).
    struct TodayDeskPanel: View {
        let sections: TodayDeskPanelSections

        var body: some View {
            ScrollView {
                sections
                    .padding(InkSpacing.margin)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: ShellStyle.todayPanelWidth)
            .background(Color.ink.paper)
            .overlay(alignment: .leading) {
                Rectangle().fill(Color.ink.rule).frame(width: 1)
            }
            .accessibilityIdentifier("panel.todayDesk")
        }
    }
#endif
