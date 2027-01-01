import SwiftUI
import VaultFormat

struct DaysCalendarView: View {
    /// `card`: the phone's Günlük list and the month picker sheet. `column`: the Günlük column of
    /// the iPad and the Mac (centred month between accent arrows, one-letter day names).
    enum Style {
        case card
        case column
    }

    let store: IndexStore
    var selected: CalendarDate? = nil
    var initialMonth: CalendarDate? = nil
    /// The split shell's column calls with the default; the phone screens pass `card`.
    var style: Style = .column
    let select: (CalendarDate) -> Void
    @Environment(\.locale) private var locale
    @Environment(\.clockNow) private var clockNow
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var month: CalendarDate?
    /// The last month whose days were queried. Until the asked month's answer arrives it stays on
    /// screen, so the grid never shows a month without its marks; before the first answer the
    /// days are not drawn.
    @State private var loaded: DiaryCalendar?
    private var resolvedMonth: CalendarDate { month ?? initialMonth ?? selected ?? LocalDay.today(at: clockNow()) }
    private var model: DiaryCalendar {
        loaded ?? DiaryCalendar(month: resolvedMonth, days: [])
    }
    private var calendar: Calendar {
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        return result
    }
    private var today: CalendarDate { LocalDay.today(at: clockNow()) }
    private var monthRequest: DayRangeRequest {
        let range = DiaryCalendar.range(of: resolvedMonth)
        return DayRangeRequest(from: range.lowerBound, to: range.upperBound, updated: store.lastUpdated)
    }

    var body: some View {
        Group {
            switch style {
            case .card:
                InkCard { grid }
            case .column:
                #if os(macOS)
                    // Mac drawing (j-mac2): the month sits in a card in the column.
                    InkCard { grid }
                #else
                    // iPad drawing (c-mac): the month lies on the column without a card.
                    // Seven 44 pt targets can be wider than the column: the month then takes the
                    // side padding, and does not widen the column's stack and cut the day rows.
                    grid.padding(.horizontal, 12).frame(minWidth: 0, maxWidth: .infinity)
                #endif
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            if month == nil { month = initialMonth ?? selected ?? LocalDay.today(at: clockNow()) }
        }
        .task(id: monthRequest) {
            let asked = resolvedMonth
            let range = DiaryCalendar.range(of: asked)
            if let days = try? await store.computeDaySummaries(from: range.lowerBound, to: range.upperBound) {
                let fragments = store.content.fragments
                let enriched = days.map { $0.enriched(with: fragments[$0.id]) }
                loaded = DiaryCalendar(month: asked, days: enriched)
            }
        }
    }

    private var grid: some View {
        VStack(spacing: 8) {
            header
            let symbols =
                style == .column ? calendar.veryShortStandaloneWeekdaySymbols : calendar.shortStandaloneWeekdaySymbols
            let weekday = calendar.firstWeekday
            let cells = model.cells(firstWeekday: weekday)
            // An eager Grid, not a LazyVGrid: inside a List row the lazy grid's height came out
            // 8 pt short on some passes and right on others (same build, same simulator), so the
            // card and every row under it moved. No column gap: seven 44 pt tap targets fill the
            // phone column (7 × 46.6 pt) without overflowing the card. No row gap either: the
            // 44 pt targets already space the weeks (Şafak çizimi: tight rows).
            Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                GridRow {
                    ForEach(0..<7, id: \.self) { offset in
                        Text(verbatim: symbols[(weekday - 1 + offset) % 7])
                            .font(.caption)
                            .foregroundStyle(.ink.secondaryText)
                            // Short names ("Sun", "Paz") are never truncated (audit).
                            .fixedSize()
                            .frame(maxWidth: .infinity)
                    }
                }
                ForEach(Self.weeks(of: cells), id: \.self) { week in
                    GridRow {
                        ForEach(week, id: \.self) { index in
                            dayCell(cells[index])
                        }
                    }
                }
            }
        }
    }

    /// Phone list (`card`): month on the leading edge, both arrows on the trailing one. Column:
    /// the arrows on either side of the centred month, in accent (iPad and Mac drawings).
    @ViewBuilder private var header: some View {
        HStack(spacing: 0) {
            if style == .column {
                previousButton
                Spacer(minLength: 4)
                monthTitle.multilineTextAlignment(.center)
                Spacer(minLength: 4)
                nextButton
            } else {
                monthTitle.padding(.leading, 4)
                Spacer(minLength: 8)
                previousButton
                nextButton
            }
        }
        // Inside a List row every bordered button fires on one tap; borderless keeps them separate.
        .buttonStyle(.borderless)
    }

    @ViewBuilder
    private var monthTitle: some View {
        let date = LocalDay.instant(for: model.month)
        let format = Date.FormatStyle.dateTime.month(.wide).year()
        // A narrow column at accessibility sizes: a month wider than the room between the arrows
        // shrinks ("Decem- / ber"). Only there: at the default size the iOS 26 audit reports the
        // fitted text as clipped (run 52628488809).
        if style == .column, dynamicTypeSize.isAccessibilitySize {
            let title = date.formatted(format.locale(locale))
            monthText(Text(verbatim: title))
                .modifier(
                    InkWordFitModifier(
                        wordWidth: InkWordFit.wordWidth(in: title, style: .section, size: dynamicTypeSize)))
        } else {
            monthText(Text(date, format: format))
        }
    }

    private func monthText(_ text: Text) -> some View {
        text
            .font(.ink.section)
            .foregroundStyle(.ink.text)
            .accessibilityIdentifier("days.calendar.month")
            // A narrow column at accessibility sizes: month and year on two lines, never cut,
            // even where the column's stack is short of height.
            .fixedSize(horizontal: false, vertical: true)
    }

    private var arrowColor: Color { style == .column ? .ink.accent : .ink.text }

    // From the asked month, not the one on screen: a second tap before the first month's answer
    // arrives moves on instead of asking for the same month again.
    private var previousButton: some View {
        Button {
            month = DiaryCalendar(month: resolvedMonth, days: []).adjacentMonth(-1)
        } label: {
            Label("Önceki ay", systemImage: "chevron.left")
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(arrowColor)
                .tapTarget()
        }
    }

    private var nextButton: some View {
        Button {
            month = DiaryCalendar(month: resolvedMonth, days: []).adjacentMonth(1)
        } label: {
            Label("Sonraki ay", systemImage: "chevron.right")
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(arrowColor)
                .tapTarget()
        }
    }

    /// Cell indices split into weeks of seven; the last week may be short.
    static func weeks(of cells: [CalendarDate?]) -> [[Int]] {
        stride(from: 0, to: cells.count, by: 7).map { Array($0..<min($0 + 7, cells.count)) }
    }

    @ViewBuilder
    private func dayCell(_ cell: CalendarDate?) -> some View {
        if let day = cell {
            let isToday = day == today
            let level = model.level(for: day)
            let isSelected = day == selected
            let isFuture = day > today
            Button {
                select(day)
            } label: {
                DaysCalendarDayMark(
                    day: day.day, level: level, isToday: isToday,
                    isSelected: isSelected, isFuture: isFuture
                )
                .tapTarget()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                Text(LocalDay.instant(for: day), format: .dateTime.day().month().year())
            )
            .accessibilityHint(level > 0 ? Text("Günlük kaydı var") : Text("Boş gün"))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            // Until the first answer the days keep their place but are not drawn:
            // a month drawn without its marks would flash them in a moment later.
            .opacity(loaded == nil ? 0 : 1)
            .accessibilityHidden(loaded == nil)
        } else {
            Color.clear.frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
        }
    }
}

/// Caps the preferred (Dynamic Type–scaled) mark so it never exceeds the grid cell.
enum DaysCalendarMarkLayout {
    static func markDiameter(preferred: CGFloat, cellWidth: CGFloat) -> CGFloat {
        min(preferred, max(0, cellWidth))
    }

    /// Minimum gap between the day numeral and today's ring / selected disc.
    static let numeralInset: CGFloat = 2

    /// Diameter of each density dot marker.
    static let dotDiameter: CGFloat = 4

    /// Spacing between density dots.
    static let dotSpacing: CGFloat = 2

    /// Width of the density dots for a given level (0–3).
    static func dotsWidth(for level: Int) -> CGFloat {
        let count = min(max(0, level), 3)
        guard count > 0 else { return 0 }
        return CGFloat(count) * dotDiameter + CGFloat(count - 1) * dotSpacing
    }

    /// Square padding so the numeral's layout box fits inside the circle with ``numeralInset``
    /// clearance to the inner edge of the stroke (not merely to the square frame).
    static func numeralInset(diameter: CGFloat, strokeWidth: CGFloat = InkStroke.control) -> CGFloat {
        let gap = numeralInset
        let innerRadius = max(0, diameter / 2 - strokeWidth / 2)
        let maxHalfDiagonal = max(0, innerRadius - gap)
        let contentSide = maxHalfDiagonal * CGFloat(2).squareRoot()
        return max(gap, (diameter - contentSide) / 2)
    }
}

/// Day cell: today = ring, marked = 1–3 density dots, selected = well capsule/disc, future = dimmed.
struct DaysCalendarDayMark: View {
    let day: Int
    let level: Int
    let isToday: Bool
    let isSelected: Bool
    var isFuture: Bool = false
    var isMarked: Bool { level > 0 }
    @ScaledMetric(relativeTo: .body) private var preferredDiameter = 32.0

    init(
        day: Int, level: Int = 0, isToday: Bool = false, isSelected: Bool = false,
        isFuture: Bool = false
    ) {
        self.day = day
        self.level = level
        self.isToday = isToday
        self.isSelected = isSelected
        self.isFuture = isFuture
    }

    init(day: Int, isToday: Bool, isMarked: Bool, isSelected: Bool, isFuture: Bool = false) {
        self.init(
            day: day, level: isMarked ? 1 : 0, isToday: isToday, isSelected: isSelected,
            isFuture: isFuture)
    }

    nonisolated static func accessibilityValueText(
        level: Int, isToday: Bool, isSelected: Bool
    ) -> String {
        [
            isToday ? String(localized: "Bugün") : nil,
            level > 0 ? String(localized: "Yoğunluk \(level) / 3") : nil,
            isSelected ? String(localized: "Seçili") : nil,
        ].compactMap { $0 }.joined(separator: ", ")
    }

    private var numeralColor: Color {
        if isToday {
            // The accent ring marks today; the numeral stays ink, bold (Şafak çizimi).
            return .ink.text
        }
        if isSelected {
            return .ink.text
        }
        if isFuture {
            return .ink.tertiaryText
        }
        return .ink.text
    }

    var body: some View {
        GeometryReader { geo in
            let diameter = DaysCalendarMarkLayout.markDiameter(
                preferred: preferredDiameter, cellWidth: geo.size.width)
            VStack(spacing: 2) {
                Text(day, format: .number)
                    .font(.subheadline.monospacedDigit().weight(isToday ? .bold : .regular))
                    .foregroundStyle(numeralColor)
                    .minimumScaleFactor(0.35)
                    .lineLimit(1)
                    // Only cells that draw a ring or disc need clearance; plain days keep full size.
                    .padding(
                        isToday || isSelected
                            ? DaysCalendarMarkLayout.numeralInset(diameter: diameter) : 0
                    )
                    .frame(width: diameter, height: diameter)
                    .background {
                        if isSelected {
                            Capsule(style: .continuous)
                                .fill(Color.ink.well)
                                .overlay {
                                    if isToday {
                                        Capsule(style: .continuous)
                                            .strokeBorder(Color.ink.accent, lineWidth: InkStroke.control)
                                    }
                                }
                        } else if isToday {
                            Circle().strokeBorder(Color.ink.accent, lineWidth: InkStroke.control)
                        }
                    }
                Group {
                    if level > 0 {
                        HStack(spacing: DaysCalendarMarkLayout.dotSpacing) {
                            ForEach(0..<min(level, 3), id: \.self) { _ in
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                                        .fill(Color.ink.accent)
                                        .frame(
                                            width: DaysCalendarMarkLayout.dotDiameter,
                                            height: DaysCalendarMarkLayout.dotDiameter)
                                } else {
                                    Circle()
                                        .fill(Color.ink.accent)
                                        .frame(
                                            width: DaysCalendarMarkLayout.dotDiameter,
                                            height: DaysCalendarMarkLayout.dotDiameter)
                                }
                            }
                        }
                        .frame(height: DaysCalendarMarkLayout.dotDiameter)
                    } else {
                        Color.clear.frame(height: DaysCalendarMarkLayout.dotDiameter)
                    }
                }
                .accessibilityHidden(true)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityValue(
            Text(
                verbatim: Self.accessibilityValueText(
                    level: level, isToday: isToday, isSelected: isSelected)))
    }
}
