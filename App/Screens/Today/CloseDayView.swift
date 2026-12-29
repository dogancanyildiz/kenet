import GoalTracking
import SwiftUI
import VaultFormat

/// The short evening pass over what is still open today: tasks, then daily goals, then one sentence,
/// then what was done.
///
/// Nothing here is a draft to save, and each step writes on its own (a marked goal at once,
/// tasks on "Uygula"), so the bar holds "Kapat" alone: "Vazgeç" would promise to take those
/// writes back. Closing without a choice writes nothing; the flow leaves no mark of its own.
/// The flow closes the day it was opened on, also when midnight passes while it is open.
/// Use inside the sheet's `NavigationStack`.
struct CloseDayView: View {
    @State private var model: CloseDayModel
    /// The number goal whose amount panel is open under its row (no separate sheet: the flow
    /// is already a sheet, and leaving it for the goal page would break the evening pass).
    @State private var amountGoalID: String?
    @FocusState private var sentenceFocused: Bool
    @Environment(GeofenceService.self) private var geofences: GeofenceService?
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var leavePrompt = false

    /// - Parameters:
    ///   - tasks: the day's rows as Today drew them (``DayTasksModel/rows``).
    ///   - goals: the Today strip's loaded model.
    ///   - day: the day as Today drew it, so the numbers are right in the first frame.
    init(
        store: IndexStore, today: CalendarDate, tasks: [TaskRow], goals: GoalDayModel,
        day: DaySummary? = nil, step: CloseDayStep = .tasks
    ) {
        _model = State(
            initialValue: CloseDayModel(
                store: store, today: today, tasks: tasks, goals: goals, day: day, step: step))
    }

    private var bundle: Bundle { PresentationLocalization.bundle(locale) }

    private var stepText: String {
        String(
            localized: "Adım \(model.stepNumber)/\(model.stepCount)", bundle: bundle, locale: locale)
    }

    var body: some View {
        InkSheetScaffold(
            model.opensOnSummary ? "Gün tamam" : "Günü kapat",
            byline: model.opensOnSummary ? nil : stepText, closeIdentifier: "button.closeDay.close",
            // The report of a write in flight is still to come: the sheet stays until it shows.
            onClose: requestClose
        ) {
            VStack(alignment: .leading, spacing: InkSpacing.section) {
                let summary = model.summary(locale: locale)
                // The last step names what was done; what is left open is not counted there.
                if model.step != .summary { summaryCards(summary) }
                if model.showsReport { reportBands }
                if model.step == .summary, let notice = model.diaryNotice {
                    InfoBand(kind: .info, verbatim: notice)
                }
                switch model.step {
                case .tasks: tasksStep
                case .goals: goalsStep
                case .diary: diaryStep
                case .summary:
                    CloseDaySummaryStep(
                        summary: summary, people: model.people(), writtenDays: model.writtenDaysAhead
                    )
                    .task(id: model.store.lastUpdated) { await model.loadWeek() }
                }
            }
        }
        // Before the bottom bar: an identifier set outside `safeAreaInset` also lands on the bar's
        // buttons and hides their own ("button.closeDay.apply", CloseDayUITests).
        .accessibilityIdentifier("screen.closeDay")
        .background(Color.ink.elevated.ignoresSafeArea())
        .presentationBackground(Color.ink.elevated)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if model.step == .tasks, !model.tasks.isEmpty {
                bottomBar { applyButtons }
            } else if model.step == .summary {
                // A long day scrolls: the one button that ends the flow stays in sight.
                bottomBar { finishButtons }
            }
        }
        .disabled(!model.canClose)
        .interactiveDismissDisabled(!model.canClose || model.hasUnwrittenSentence)
        .confirmationDialog("Kaydedilmemiş değişiklikler", isPresented: $leavePrompt) {
            Button("Yaz") { Task { if await model.writeSentenceToClose() { dismiss() } } }
                .disabled(!model.canWriteSentence)
            Button("At", role: .destructive) { dismiss() }
            Button("Vazgeç", role: .cancel) {}
        } message: {
            Text("Yazdığın cümle günlüğe eklenmedi.")
        }
        .sensoryFeedback(.success, trigger: model.hasReachedSummary) { _, _ in
            model.summary(locale: locale).hasFinishedWork
        }
        .preference(
            key: GoalsStripReadyKey.self,
            value: model.goals.hasLoaded && !model.goals.isLoading && model.day != nil
                && (model.step != .summary || model.week != nil)
        )
        .task(id: model.store.lastUpdated) { await model.goals.load() }
        .task(id: model.store.lastUpdated) { await model.loadDay() }
        // The page changes under the same title: VoiceOver starts over and reads the new step.
        .onChange(of: model.step) { AccessibilityNotification.ScreenChanged().post() }
        // Both writes can move to the next step: their outcome is read out over the new page.
        .onChange(of: model.diaryNotice ?? model.diaryError) { _, text in announce(text) }
        .onChange(of: model.report) { _, report in
            announce([report?.text(locale: locale), report?.failureText].compactMap(\.self).joined(separator: ". "))
        }
    }

    /// High priority: the step change's own announcement would cut a normal one short.
    private func announce(_ text: String?) {
        guard let text, !text.isEmpty else { return }
        var announcement = AttributedString(text)
        announcement.accessibilitySpeechAnnouncementPriority = .high
        AccessibilityNotification.Announcement(announcement).post()
    }

    private func requestClose() {
        guard model.canClose else { return }
        if model.hasUnwrittenSentence { leavePrompt = true } else { dismiss() }
    }

    /// The day's three numbers in one card: three cards side by side left a third of the width
    /// minus two paddings per label, and "Biten görev" broke inside its word (accessibility audit:
    /// text clipped). Accessibility sizes stack the numbers.
    private func summaryCards(_ summary: CloseDaySummary) -> some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return InkCard(padded: true) {
            layout {
                summaryStat(
                    value: summary.events,
                    label: String(localized: "Olay", bundle: bundle, locale: locale))
                summaryStat(
                    value: summary.completedTasks.count,
                    label: String(localized: "Biten görev", bundle: bundle, locale: locale))
                summaryStat(
                    value: summary.remainingTasks,
                    label: String(localized: "Kalan görev", bundle: bundle, locale: locale))
            }
        }
    }

    private func summaryStat(value: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: value.formatted(.number.locale(locale)))
                .font(.ink.largeNumber)
                .foregroundStyle(Color.ink.text)
                .monospacedDigit()
            Text(verbatim: label)
                .font(.ink.meta)
                .foregroundStyle(Color.ink.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var applyButtons: some View {
        Button("Uygula") { Task { await model.apply() } }
            .buttonStyle(InkPrimaryButtonStyle())
            .disabled(!model.canApply)
            .accessibilityIdentifier("button.closeDay.apply")
        Button(model.report != nil ? "İleri" : "Atla") { model.advance() }
            .buttonStyle(InkTextButtonStyle())
            .accessibilityIdentifier("button.closeDay.next")
    }

    @ViewBuilder private var finishButtons: some View {
        backButton
        Button("Bitir", action: requestClose)
            .buttonStyle(InkPrimaryButtonStyle())
            .accessibilityIdentifier("button.closeDay.finish")
    }

    private func bottomBar(@ViewBuilder _ buttons: () -> some View) -> some View {
        buttonRow(buttons)
            .padding(.horizontal, InkSpacing.margin)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.ink.elevated)
            // The audit tells a row scrolled under the bar from the bar's own buttons by this container.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("bar.closeDay")
    }

    /// One line; one button per line at accessibility sizes. Not `ViewThatFits`: the same content in
    /// two branches fails the XCUI Dynamic Type audit.
    private func buttonRow(@ViewBuilder _ buttons: () -> some View) -> some View {
        let layout =
            dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: InkSpacing.row))
            : AnyLayout(HStackLayout(spacing: InkSpacing.section))
        return layout { buttons() }
    }

    // MARK: - Tasks

    @ViewBuilder private var reportBands: some View {
        if let report = model.report, let text = report.text(locale: locale) {
            InfoBand(kind: report.isPartial ? .warning : .info, verbatim: text)
        }
        if let failure = model.report?.failureText {
            InfoBand(kind: .error, verbatim: failure)
        }
    }

    @ViewBuilder private var tasksStep: some View {
        let tasks = model.tasks
        SectionHeader(title: String(localized: "Görevler", bundle: bundle, locale: locale), count: tasks.count)
        if tasks.isEmpty {
            EmptyState("Bugün için açık görev yok.")
        } else {
            InkCard(padded: true) {
                hint("Seçim yapmadığın görev olduğu gibi kalır.")
                if tasks.count > 1 {
                    Button("Hepsini yarına") { model.chooseTomorrowForUndecided() }
                        .buttonStyle(InkTextButtonStyle())
                        .disabled(!model.hasUndecidedTasks)
                        .accessibilityIdentifier("button.closeDay.allTomorrow")
                }
                ForEach(tasks) { row in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: row.text.plainText)
                            .font(.ink.content)
                            .foregroundStyle(Color.ink.text)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityHidden(true)
                        InkLabeledMenu(
                            "Karar",
                            selection: Binding(
                                get: { model.choice(for: row) }, set: { model.choose($0, for: row) }),
                            options: [
                                InkMenuOption("Kalsın", value: CloseDayChoice.keep),
                                InkMenuOption("Bitti", value: CloseDayChoice.done),
                                InkMenuOption("Yarına", value: CloseDayChoice.tomorrow),
                                InkMenuOption("Haftaya", value: CloseDayChoice.nextWeek),
                            ]
                        )
                        // One element per task: its text is the menu's name, the choice its value.
                        // The shared label ("Karar") alone would read the same on every row.
                        .accessibilityLabel(Text(verbatim: row.text.plainText))
                    }
                }
            }
        }
        if tasks.isEmpty {
            nextButton
        }
    }

    // MARK: - Goals

    @ViewBuilder private var goalsStep: some View {
        let pending = model.pendingGoals
        SectionHeader(
            title: String(localized: "Hedefler", bundle: bundle, locale: locale),
            counter: "\(pending.filter { model.goals.isComplete(for: $0) }.count)/\(pending.count)",
            isLoading: model.goals.isLoading)
        if pending.isEmpty {
            EmptyState("Bugün için işaretlenmemiş hedef yok.")
        } else {
            InkCard(padded: true) {
                hint("İşaretlediğin hedef hemen kaydedilir.")
                ForEach(pending, id: \.id) { goal in
                    goalRow(goal)
                }
                if let error = model.goals.errorText {
                    InfoBand(kind: .error, verbatim: error)
                }
            }
        }
        stepButtons
    }

    // MARK: - Diary

    @ViewBuilder private var diaryStep: some View {
        @Bindable var model = model
        SectionHeader(title: String(localized: "Günlük", bundle: bundle, locale: locale))
        InkCard(padded: true) {
            hint("Bugünden tek bir cümle yeter.")
            TextField(
                "Bugünden bir cümle", text: $model.sentence,
                prompt: Text("Bugünden bir cümle").font(.ink.placeholder), axis: .vertical
            )
            .textFieldStyle(.plain)
            .font(.ink.content)
            .foregroundStyle(Color.ink.text)
            .lineLimit(1...6)
            .focused($sentenceFocused)
            .accessibilityIdentifier("field.closeDay.sentence")
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                Color.ink.well,
                in: RoundedRectangle(cornerRadius: InkSize.kanbanCorner, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: InkSize.kanbanCorner, style: .continuous)
                    .strokeBorder(
                        InkButtonChrome.color(
                            for: InkFilterFieldChrome.borderToken(isFocused: sentenceFocused)),
                        lineWidth: InkStroke.control)
            )
            if let notice = model.diaryNotice {
                InfoBand(kind: .info, verbatim: notice)
            }
            if let error = model.diaryError {
                InfoBand(kind: .error, verbatim: error)
            }
        }
        buttonRow { diaryButtons }
    }

    @ViewBuilder private var diaryButtons: some View {
        if model.canGoBack { backButton }
        // A sentence that cannot be written (another vault) does not close the way to the summary.
        if model.hasUnwrittenSentence, model.canWriteSentence || model.isApplying {
            Button("Yaz") { Task { await model.writeSentenceAndAdvance() } }
                .buttonStyle(InkPrimaryButtonStyle())
                .accessibilityIdentifier("button.closeDay.write")
        } else {
            Button("İleri") { model.advance() }
                .buttonStyle(InkPrimaryButtonStyle())
                .accessibilityIdentifier("button.closeDay.next")
        }
    }

    @ViewBuilder private var stepButtons: some View {
        HStack(spacing: InkSpacing.section) {
            if model.canGoBack { backButton }
            nextButton
        }
    }

    private var nextButton: some View {
        Button("İleri") { model.advance() }
            .buttonStyle(InkTextButtonStyle())
            .accessibilityIdentifier("button.closeDay.next")
    }

    private var backButton: some View {
        Button("Geri") { model.back() }
            .buttonStyle(InkTextButtonStyle())
            .accessibilityIdentifier("button.closeDay.back")
    }

    /// The Today strip's row with the same actions and the same write path (``GoalDayModel``).
    @ViewBuilder private func goalRow(_ goal: GoalDefinition) -> some View {
        let goals = model.goals
        let marked = goals.isComplete(for: goal)
        let isBooleanMark = goal.kind == .boolean || goal.kind == .milestone
        let addsOne = GoalAmountPresentation.usesQuickIncrement(goal)
        InkGoalRow(
            name: goal.name,
            progress: GoalStripPresentation.progressValue(status: goals.status(for: goal)),
            isBoolean: GoalStripPresentation.isBooleanRing(goal: goal),
            valueText: valueText(for: goal),
            onIncrement: goals.canEdit && !(isBooleanMark && marked) && addsOne
                ? {
                    Task {
                        if isBooleanMark { await toggle(goal) } else { await increment(goal) }
                    }
                } : nil,
            onValueTap: goals.canEdit && goal.kind == .number
                ? { amountGoalID = amountGoalID == goal.id ? nil : goal.id } : nil,
            onMarkTap: goals.canEdit && isBooleanMark && marked
                ? { Task { await toggle(goal) } } : nil,
            showsPlus: !(isBooleanMark && marked),
            incrementLabel: LocalizedStringKey(isBooleanMark && marked ? "İşareti kaldır" : "Artır")
        )
        .disabled(!goals.canEdit)
        if amountGoalID == goal.id, goal.kind == .number {
            GoalAmountPanel(
                model: goals, goal: goal, isCompact: true, focusToken: 1,
                onWrite: { geofences?.clearLockedMarkNotice() }
            )
            .padding(.leading, InkSpacing.gutter + 10)
        }
    }

    private func valueText(for goal: GoalDefinition) -> String? {
        guard goal.kind == .number else { return nil }
        let amount: Double = if case .number(let number) = model.goals.value(for: goal) { number } else { 0 }
        let unit = goal.unit.map { " \($0)" } ?? ""
        return "\(amount.formatted(.number.locale(locale))) / \(goal.target.formatted(.number.locale(locale)))\(unit)"
    }

    // As on Today: a mark made by hand answers the geofence notice about a locked mark.
    private func toggle(_ goal: GoalDefinition) async {
        if await model.goals.toggle(goal) { geofences?.clearLockedMarkNotice() }
    }

    private func increment(_ goal: GoalDefinition) async {
        let current: Double = if case .number(let number) = model.goals.value(for: goal) { number } else { 0 }
        if await model.goals.set(goal, value: .number(current + 1)) { geofences?.clearLockedMarkNotice() }
    }

    private func hint(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.ink.meta)
            .foregroundStyle(Color.ink.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, InkSpacing.row)
    }
}
