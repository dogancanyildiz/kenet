import GoalTracking
import SwiftUI
import VaultFormat

/// Preference for snapshot hosts waiting until the strip's model finished loading: the day page
/// and the close-day flow set it, also when the vault has no goal.
struct GoalsStripReadyKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

/// Presentation helpers for the Today goal strip (unit-tested).
enum GoalStripPresentation {
    /// Ring fill from period progress (2/3 → partial arc, 3/3 → full).
    static func progressValue(status: GoalStatus) -> Double {
        status.progress.fraction
    }

    /// Daily boolean/milestone marks stay binary; multi-target periods draw an arc.
    static func isBooleanRing(goal: GoalDefinition) -> Bool {
        goal.kind != .number && goal.target <= 1
    }

    static func isPeriodComplete(status: GoalStatus) -> Bool {
        status.progress.isComplete
    }

    /// Goals still open for their period first, then complete ones; each group by name. `status`
    /// is asked once per goal, not per comparison.
    static func ordered(_ goals: [GoalDefinition], status: (GoalDefinition) -> GoalStatus) -> [GoalDefinition] {
        goals.map { (goal: $0, isDone: isPeriodComplete(status: status($0))) }
            .sorted {
                if $0.isDone != $1.isDone { return !$0.isDone }
                return $0.goal.name.localizedStandardCompare($1.goal.name) == .orderedAscending
            }
            .map(\.goal)
    }

    /// The order a strip keeps while its day is on screen: the ids of `previous` that are still
    /// listed, in their order, then the new ones in `current`'s order. A goal marked done keeps its
    /// place; a goal added goes last.
    static func stableOrder(previous: [String], current: [String]) -> [String] {
        let listed = Set(current)
        let kept = previous.filter { listed.contains($0) }
        let known = Set(kept)
        return kept + current.filter { !known.contains($0) }
    }
}

/// A goal page pushed from the Today strip; the page reads the goal's newest definition by id.
/// `focusesAmount` opens a number goal with its amount field focused (the card's pencil);
/// `amountDay` is the strip's day, edited on the page when it is not today.
struct GoalDetailRoute: Hashable {
    let goal: GoalDefinition
    var focusesAmount = false
    var amountDay: CalendarDate?

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.goal.id == rhs.goal.id }
    func hash(into hasher: inout Hasher) { hasher.combine(goal.id) }
}

struct GoalStripView: View {
    @Environment(GeofenceService.self) private var geofences: GeofenceService?
    @Environment(\.locale) private var locale
    /// The order taken once the day's history first loaded (open goals first); later loads keep
    /// it. The strip is a new view per day and vault (``GoalStripIdentity``), with a new order.
    @State private var keptOrder: [String]?
    @ScaledMetric(relativeTo: .body) private var scrollColumnWidth: CGFloat = 118
    /// The drawing's 30 pt ring and "+" in the card's top row.
    @ScaledMetric(relativeTo: .body) private var markSide: CGFloat = 30
    /// The page's editing model for the day: its count draws an edit made here before the answer.
    /// The page loads it on every publish; with no goals loaded the strip draws nothing.
    private let model: GoalDayModel
    private let countedGoalIDs: [String]
    private let counter: String?
    private let onOpen: ((GoalDefinition) -> Void)?
    /// A large number goal's pencil and "Miktar gir": the goal page with the amount focused.
    private let onEnterAmount: ((GoalDefinition) -> Void)?

    init(
        model: GoalDayModel, countedGoalIDs: [String] = [], counter: String? = nil,
        onOpen: ((GoalDefinition) -> Void)? = nil,
        onEnterAmount: ((GoalDefinition) -> Void)? = nil
    ) {
        self.model = model
        self.countedGoalIDs = countedGoalIDs
        self.counter = counter
        self.onOpen = onOpen
        self.onEnterAmount = onEnterAmount
    }

    var body: some View {
        let order = goalOrder
        let daily = ordered(dailySource, by: order)
        // The counted goals (daily and weekly) first, then the rest (yearly), each once.
        let countedIDs = Set(daily.map(\.id))
        let period = ordered(model.goals.filter { !countedIDs.contains($0.id) }, by: order)
        let columns = daily + period
        if !columns.isEmpty {
            VStack(alignment: .leading, spacing: InkSpacing.row) {
                SectionHeader(
                    title: String(
                        localized: "Hedefler",
                        bundle: PresentationLocalization.bundle(locale), locale: locale),
                    counter: counter
                        ?? "\(daily.filter { GoalStripPresentation.isPeriodComplete(status: model.status(for: $0)) }.count)/\(daily.count)"
                )
                // One small card per goal (the drawing's three cards), equal heights in a row.
                cardStrip(columns)
                if let error = model.errorText {
                    InfoBand(kind: .error, verbatim: error)
                }
                // An amount typed on a goal page that went away and could not be saved.
                if let message = GoalAmountNotice.shared.message {
                    InfoBand(
                        kind: .error, verbatim: message,
                        onDismiss: { GoalAmountNotice.shared.message = nil })
                }
                if let notice = geofences?.lockedMarkNotice {
                    InfoBand(kind: .info, verbatim: notice)
                }
            }
            .onChange(of: model.hasLoaded, initial: true) { keepOrder() }
            .onChange(of: model.goals.map(\.id)) { keepOrder() }
        }
    }

    /// Up to three cards share the row's width. More than three, or three whose rings and plus
    /// buttons need more than the row has (large text on a narrow screen), scroll sideways in
    /// columns. Both arrangements are one layout over the same cards: a card keeps its identity
    /// when the text size changes the arrangement, so its text is seen to grow (the accessibility
    /// audit's Dynamic Type check follows each text through the size change).
    private func cardStrip(_ columns: [GoalDefinition]) -> some View {
        let sharesRow = columns.count <= GoalCardStripLayout.mostCardsInARow
        // Cards that may share the row keep their whole outline: it is drawn half outside the
        // card, where the scroll view would cut it, so the scroll view is this much larger than
        // the strip on every side. A strip that always scrolls clips at its edge as before.
        let room = sharesRow ? GoalCardStripLayout.outlineRoom : 0
        return ScrollView(.horizontal, showsIndicators: false) {
            GoalCardStripLayout(columnWidth: scrollColumnWidth, sharesRow: sharesRow) {
                // The ruler: as wide as the strip's visible width (``GoalCardStripLayout``).
                Color.clear
                    .frame(height: 0)
                    .containerRelativeFrame(.horizontal) { length, _ in length - 2 * room }
                    .accessibilityHidden(true)
                ForEach(columns, id: \.id) { goal in
                    goalCard(goal)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
            }
            .padding(room)
        }
        // Cards that share the row do not scroll or bounce.
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .padding(-room)
    }

    private var dailySource: [GoalDefinition] {
        let counted = Set(countedGoalIDs)
        return counted.isEmpty
            ? model.goals.filter { $0.period != .year }
            : model.goals.filter { counted.contains($0.id) }
    }

    /// Every goal's id by the open-first rule, as the history now stands.
    private var currentOrder: [String] {
        GoalStripPresentation.ordered(model.goals, status: model.status(for:)).map(\.id)
    }

    /// Before the first load the order follows the history; from then on it is the kept one.
    private var goalOrder: [String] {
        let current = currentOrder
        guard let keptOrder else { return current }
        return GoalStripPresentation.stableOrder(previous: keptOrder, current: current)
    }

    private func keepOrder() {
        guard model.hasLoaded else { return }
        keptOrder = goalOrder
    }

    private func ordered(_ goals: [GoalDefinition], by order: [String]) -> [GoalDefinition] {
        let rank = Dictionary(order.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
        return goals.sorted { (rank[$0.id] ?? .max) < (rank[$1.id] ?? .max) }
    }

    private func periodMeta(for goal: GoalDefinition) -> String {
        let status = model.status(for: goal)
        let periodKey: String.LocalizationValue =
            switch goal.period {
            case .day: "Bu gün"
            case .week: "Bu hafta"
            case .year: "Bu yıl"
            }
        let period = String(
            localized: periodKey, bundle: PresentationLocalization.bundle(locale), locale: locale)
        let amount =
            status.progress.done.formatted(.number.locale(locale)) + "/"
            + goal.target.formatted(.number.locale(locale))
        if let unit = goal.unit { return "\(period) \(amount) \(unit)" }
        return "\(period) \(amount)"
    }

    /// A goal's own card: filled while open; a finished goal keeps only the outline and recedes.
    private func goalCard(_ goal: GoalDefinition) -> some View {
        let complete = GoalStripPresentation.isPeriodComplete(status: model.status(for: goal))
        let status = model.status(for: goal)
        let metaText = goal.period == .day ? nil : periodMeta(for: goal)
        return goalColumn(goal, metaText: metaText)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            // The whole card opens the goal page; ring and plus on top keep their own taps
            // (screens.md, Dokunma). Behind the content, so VoiceOver meets it by sort priority.
            .background {
                Button {
                    onOpen?(goal)
                } label: {
                    Color.clear.contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(onOpen == nil)
                // Label is the name alone; value and chain ride on the value (screens.md: name,
                // value and the "Ayrıntıları göster" hint).
                .accessibilityLabel(Text(verbatim: goal.name))
                .accessibilityValue(
                    Text(
                        verbatim: openAccessibilityValue(
                            value: valueText(for: goal), meta: metaText, streak: status.streak,
                            locale: locale))
                )
                .accessibilityHint(Text("Ayrıntıları göster"))
                // VoiceOver meets the goal by name first, then its ring and plus.
                .accessibilitySortPriority(2)
            }
            .background {
                if !complete {
                    RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                        .fill(Color.ink.surface)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
                    .stroke(Color.ink.rule, lineWidth: 1)
                    .allowsHitTesting(false)
            }
            // One container per goal: columns sit side by side, so without it VoiceOver would
            // read every ring and plus across the strip before the first name.
            .accessibilityElement(children: .contain)
            .contextMenu {
                if goal.kind == .number, let onEnterAmount {
                    Button("Miktar gir") { onEnterAmount(goal) }
                }
                if model.canEdit, goal.kind == .boolean || goal.kind == .milestone,
                    model.isComplete(for: goal)
                {
                    Button("İşareti kaldır") {
                        Task {
                            if await model.toggle(goal) { geofences?.clearLockedMarkNotice() }
                        }
                    }
                }
            }
    }

    @ViewBuilder private func goalColumn(_ goal: GoalDefinition, metaText: String?) -> some View {
        let status = model.status(for: goal)
        let progress = GoalStripPresentation.progressValue(status: status)
        let isBooleanMark = goal.kind == .boolean || goal.kind == .milestone
        let marked = isBooleanMark && model.isComplete(for: goal)
        let complete = GoalStripPresentation.isPeriodComplete(status: status)
        let value = valueText(for: goal)
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center) {
                ringControl(goal: goal, progress: progress, marked: marked, isBooleanMark: isBooleanMark)
                Spacer(minLength: 0)
                trailingSlot(
                    goal: goal, marked: marked, isBooleanMark: isBooleanMark, complete: complete)
            }
            .frame(height: markSide)
            // Name, value and meta take no touches: they reach the card's open button behind.
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: goal.name)
                    .font(.subheadline.weight(complete ? .medium : .semibold))
                    .foregroundStyle(complete ? Color.ink.secondaryText : Color.ink.text)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)

                if let value {
                    // Plain text: a touch on the value opens the goal page like the rest of the
                    // card (the amount is typed there, ``GoalAmountPanel``).
                    Text(valueAttributed(value, complete: complete))
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                        .monospacedDigit()
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                } else if let metaText {
                    // No line limit: at large Dynamic Type sizes the period line wraps in its
                    // narrow column instead of being cut (accessibility audit: text clipped).
                    Text(verbatim: metaText)
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
                if let badge = GraceDayPresentation.badge(status: status, locale: locale) {
                    badge.allowsHitTesting(false)
                }
            }
        }
    }

    /// The ring is one picture marked or not, so it is seen to fill; the undo button lies over it.
    private func ringControl(
        goal: GoalDefinition, progress: Double, marked: Bool, isBooleanMark: Bool
    ) -> some View {
        let isBoolean = GoalStripPresentation.isBooleanRing(goal: goal)
        return GoalRing(progress: progress, isBoolean: isBoolean, diameter: markSide)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            .overlay {
                if marked {
                    Button {
                        Task {
                            if await model.toggle(goal) { geofences?.clearLockedMarkNotice() }
                        }
                    } label: {
                        Color.clear.contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!model.canEdit)
                    .accessibilityLabel(
                        Text(
                            verbatim: String(
                                localized: "\(goal.name), işareti kaldır",
                                bundle: PresentationLocalization.bundle(locale), locale: locale))
                    )
                    .accessibilityValue(
                        Text(
                            verbatim: GoalRing.accessibilityValue(
                                isComplete: GoalRingProgress.isComplete(progress), isBoolean: isBoolean,
                                progress: GoalRingProgress.clamped(progress), locale: locale)))
                }
            }
    }

    @ViewBuilder private func trailingSlot(
        goal: GoalDefinition, marked: Bool, isBooleanMark: Bool, complete: Bool
    ) -> some View {
        // The slot keeps its place; a marked yes/no goal shows "✓ Tamam" in it (the drawing). A
        // number goal keeps its plus when its period is done: the amount may go past the target,
        // and the plus stays put while a write runs (screens.md, Hedefler).
        if isBooleanMark && marked {
            Label {
                Text("Tamam")
            } icon: {
                Image(systemName: "checkmark")
            }
            .labelStyle(GoalStripDoneLabelStyle())
            .font(.ink.meta)
            .foregroundStyle(Color.ink.secondaryText)
            .lineLimit(1)
            .fixedSize()
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                Text(
                    verbatim: String(
                        localized: "Tamamlandı",
                        bundle: PresentationLocalization.bundle(locale), locale: locale)))
        } else if !GoalAmountPresentation.usesQuickIncrement(goal) {
            // 7500 steps: one more is no use; the pencil opens the page with the amount focused.
            Button {
                onEnterAmount?(goal)
            } label: {
                trailingGlyph("pencil")
                    .opacity(model.canEdit ? 1 : InkGoalRowTrailing.busyPlusOpacity)
            }
            .buttonStyle(.plain)
            .disabled(onEnterAmount == nil)
            .accessibilityHint(Text("Hedef sayfasını açar"))
            .accessibilityLabel(
                Text(
                    verbatim: String(
                        localized: "\(goal.name), miktar gir",
                        bundle: PresentationLocalization.bundle(locale), locale: locale)))
        } else {
            Button {
                if isBooleanMark {
                    Task {
                        if await model.toggle(goal) { geofences?.clearLockedMarkNotice() }
                    }
                } else {
                    Task { await increment(goal) }
                }
            } label: {
                trailingGlyph("plus")
                    .opacity(model.canEdit ? 1 : InkGoalRowTrailing.busyPlusOpacity)
            }
            .buttonStyle(.plain)
            .disabled(!model.canEdit)
            .accessibilityLabel(
                Text(
                    verbatim: String(
                        localized: "\(goal.name), artır",
                        bundle: PresentationLocalization.bundle(locale), locale: locale)))
        }
    }

    /// The 30 pt "+" or pencil in its soft circle, 44 pt to the touch without growing the row.
    private func trailingGlyph(_ systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.ink.meta.weight(.semibold))
            .foregroundStyle(Color.ink.accent)
            .frame(width: markSide, height: markSide)
            .background(Circle().fill(Color.ink.accentSoft))
            .frame(width: TapTarget.minimumLength, height: TapTarget.minimumLength)
            .contentShape(Rectangle())
            .padding(-(TapTarget.minimumLength - markSide) / 2)
    }

    /// "**12**/20 sayfa": the amount done stands out.
    private func valueAttributed(_ value: String, complete: Bool) -> AttributedString {
        var text = AttributedString(value)
        if !complete, let slash = value.firstIndex(of: "/"),
            let range = Range(NSRange(value.startIndex..<slash, in: value), in: text)
        {
            text[range].inlinePresentationIntent = .stronglyEmphasized
            text[range].foregroundColor = Color.ink.text
        }
        return text
    }

    private func openAccessibilityValue(
        value: String?, meta: String?, streak: Int, locale: Locale
    ) -> String {
        var pieces: [String] = []
        if let value, !value.isEmpty { pieces.append(value) } else if let meta, !meta.isEmpty { pieces.append(meta) }
        if streak > 0 {
            pieces.append(
                String(
                    localized: "\(streak) gün zincir",
                    bundle: PresentationLocalization.bundle(locale), locale: locale))
        }
        return pieces.joined(separator: ", ")
    }

    private func valueText(for goal: GoalDefinition) -> String? {
        guard goal.kind == .number else { return nil }
        let amount: Double =
            if case .number(let number) = model.value(for: goal) { number } else { 0 }
        let unit = goal.unit.map { " \($0)" } ?? ""
        let done = amount.formatted(.number.locale(locale))
        let target = goal.target.formatted(.number.locale(locale))
        return "\(done)/\(target)\(unit)"
    }

    private func increment(_ goal: GoalDefinition) async {
        let current: Double =
            if case .number(let number) = model.value(for: goal) { number } else { 0 }
        if await model.set(goal, value: .number(current + 1)) {
            geofences?.clearLockedMarkNotice()
        }
    }
}

/// "✓ Tamam" with a tight gap.
private struct GoalStripDoneLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon.accessibilityHidden(true)
            configuration.title
        }
    }
}

/// Lays the goal cards out in a horizontally scrolling strip. The first subview is a ruler as
/// wide as the strip's visible width; the rest are the cards.
struct GoalCardStripLayout: Layout {
    /// The drawing's row holds up to three cards.
    static let mostCardsInARow = 3
    static let spacing: CGFloat = 8
    /// Room around the strip for the cards' outline (1 pt line, centered on the card's edge).
    static let outlineRoom: CGFloat = 1

    /// A card's width in the scrolling arrangement.
    var columnWidth: CGFloat
    /// False for a strip that always scrolls (more than ``mostCardsInARow`` cards).
    var sharesRow: Bool

    /// Whether the cards share the visible width (unit-tested): they do when there are few enough
    /// and their narrowest row is no wider than it.
    static func sharesRow(allowed: Bool, narrowestRow: CGFloat, visibleWidth: CGFloat) -> Bool {
        allowed && visibleWidth > 0 && narrowestRow <= visibleWidth
    }

    /// The system row does the sharing: the same sizes and pixel rounding as an `HStack`.
    private var row: AnyLayout { AnyLayout(HStackLayout(alignment: .top, spacing: Self.spacing)) }

    private struct Plan {
        var cards: Subviews
        /// The visible width while the cards share it; nil while they scroll in columns.
        var rowWidth: CGFloat?
    }

    private func plan(_ subviews: Subviews) -> Plan {
        // An empty strip has no ruler either: an empty range, not one past the end.
        let cards = subviews[min(1, subviews.count)..<subviews.count]
        guard sharesRow, let ruler = subviews.first, !cards.isEmpty else { return Plan(cards: cards) }
        let visibleWidth = ruler.sizeThatFits(.unspecified).width
        var cache = row.makeCache(subviews: cards)
        let narrowest = row.sizeThatFits(
            proposal: ProposedViewSize(width: 0, height: nil), subviews: cards, cache: &cache
        ).width
        let shares = Self.sharesRow(allowed: true, narrowestRow: narrowest, visibleWidth: visibleWidth)
        return Plan(cards: cards, rowWidth: shares ? visibleWidth : nil)
    }

    private func columnsHeight(_ cards: Subviews) -> CGFloat {
        cards.map { $0.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil)).height }.max() ?? 0
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let plan = plan(subviews)
        if let rowWidth = plan.rowWidth {
            var rowCache = row.makeCache(subviews: plan.cards)
            let size = row.sizeThatFits(
                proposal: ProposedViewSize(width: rowWidth, height: nil), subviews: plan.cards, cache: &rowCache)
            return CGSize(width: rowWidth, height: size.height)
        }
        let count = CGFloat(plan.cards.count)
        return CGSize(
            width: count * columnWidth + max(0, count - 1) * Self.spacing, height: columnsHeight(plan.cards))
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(width: nil, height: 0))
        let plan = plan(subviews)
        if plan.rowWidth != nil {
            var rowCache = row.makeCache(subviews: plan.cards)
            row.placeSubviews(
                in: bounds, proposal: ProposedViewSize(bounds.size), subviews: plan.cards, cache: &rowCache)
            return
        }
        var x = bounds.minX
        for card in plan.cards {
            card.place(
                at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading,
                proposal: ProposedViewSize(width: columnWidth, height: bounds.height))
            x += columnWidth + Self.spacing
        }
    }
}
