import Charts
import GoalTracking
import SwiftUI
import VaultFormat

/// "Son 90 gün" (30 at accessibility sizes) on a number goal's page: daily values against the target (daily goal), or totals
/// per week or month (weekly and yearly goals). Boolean and milestone goals draw nothing.
struct GoalValueChart: View {
    let goal: GoalDefinition
    let logs: [GoalLog]
    let today: CalendarDate
    /// The card's title ("Son 90 gün"): drawn in the chart's own header row with the summary on
    /// its trailing side; nil keeps the summary under the plot.
    var title: String? = nil
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// One line of `ink.meta` (footnote) axis text, scaled with Dynamic Type.
    @ScaledMetric(relativeTo: .footnote) private var labelHeight: CGFloat = 16

    static let height: CGFloat = 160
    private static let axisNumber = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...1))

    /// Plot labels: the chart reads as one accessibility element, so these are never shown.
    private enum Plot {
        static let day = "day"
        static let value = "value"
        static let target = "target"
        static let segment = "segment"
        static let period = "period"
    }

    static func isShown(for goal: GoalDefinition) -> Bool { goal.kind == .number }

    /// Days drawn by a daily goal: 90, or 30 at accessibility sizes, where the wider axis labels
    /// leave too little room for 90 points.
    static func span(isAccessibilitySize: Bool) -> Int { isAccessibilitySize ? 30 : 90 }

    /// Y axis values to label: the target always, and 0 and the top only when they sit at least `gap`
    /// (a fraction of the axis) away from it, so a label never overlaps "hedef N".
    static func axisValues(target: Double, top: Double, domain: Double, gap: Double) -> [Double] {
        ([0, top].filter { domain > 0 && abs($0 - target) / domain >= gap } + [target]).sorted()
    }

    /// A span shorter than 60 days names its first and last day in a line under the plot.
    static func namesSpanBelow(span: Int) -> Bool { span < 60 }

    /// "22 Ağu – 20 Eyl": the plot's first and last day, one text that wraps between its words.
    static func spanText(from start: String, to end: String) -> String { start + " – " + end }

    static func title(for goal: GoalDefinition, isAccessibilitySize: Bool, locale: Locale = .current) -> String {
        switch goal.period {
        case .day:
            PresentationLocalization.string(
                localized: "Son \(span(isAccessibilitySize: isAccessibilitySize)) gün", locale: locale)
        case .week: PresentationLocalization.string(localized: "Son 12 hafta", locale: locale)
        case .year: PresentationLocalization.string(localized: "Son 12 ay", locale: locale)
        }
    }

    /// The axis fraction one label line needs: the label's height over the plot, at least 15 %.
    private var labelGap: Double { max(0.15, Double(labelHeight / Self.height)) }

    var body: some View {
        Group {
            if goal.period == .day {
                daily(
                    GoalValueSeries.daily(
                        logs: logs, target: goal.target, today: today,
                        span: Self.span(isAccessibilitySize: typeSize.isAccessibilitySize)))
            } else if let totals = GoalPeriodTotals.make(goal: goal, logs: logs, today: today) {
                periodic(totals)
            }
        }
        .transaction { if reduceMotion { $0.animation = nil } }
    }

    // MARK: Daily line

    @ViewBuilder
    private func daily(_ series: GoalValueSeries) -> some View {
        if let average = series.average, let peak = series.peak {
            VStack(alignment: .leading, spacing: 8) {
                header(dailySummary(average: average, metCount: series.metCount))
                // 30 days (accessibility sizes): the span is one line of text under the plot. Two end
                // labels on the axis ran into each other on a 320 pt screen ("22 Ağu" over "20 Eyl").
                let namesSpanBelow = Self.namesSpanBelow(span: series.span)
                lineChart(series, peak: peak)
                    .frame(height: Self.height)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(
                        PresentationLocalization.string(
                            localized:
                                "Son \(series.span) gün: ortalama \(amount(average)), \(series.metCount) gün hedefin üstünde, en yüksek \(amount(peak.value)) \(dayText(peak.day))",
                            locale: locale))
                if namesSpanBelow {
                    Text(verbatim: Self.spanText(from: dayString(series.start), to: dayString(today)))
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityHidden(true)
                }
                if title == nil {
                    Text(
                        PresentationLocalization.string(
                            localized: "Ortalama \(amount(average)) · \(series.metCount) günde hedefin üstünde",
                            locale: locale)
                    )
                    .font(.ink.meta.monospacedDigit())
                    .foregroundStyle(Color.ink.secondaryText)
                    .accessibilityHidden(true)
                } else {
                    legend(target: series.target)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                header(nil)
                Text("Son \(series.span) günde kayıt yok")
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
            }
        }
    }

    /// The title row inside the card: title on the leading side, the summary on the trailing one
    /// (wrapping under the title at large sizes). Draws nothing without a ``title``.
    @ViewBuilder
    private func header(_ summary: Text?) -> some View {
        if let title {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    headerTitle(title)
                    Spacer(minLength: 8)
                    if let summary { headerSummary(summary) }
                }
                VStack(alignment: .leading, spacing: 2) {
                    headerTitle(title)
                    if let summary { headerSummary(summary).fixedSize(horizontal: false, vertical: true) }
                }
            }
        }
    }

    private func headerTitle(_ title: String) -> some View {
        Text(verbatim: title)
            .font(.ink.content.weight(.semibold))
            .foregroundStyle(Color.ink.text)
            .accessibilityAddTraits(.isHeader)
            // A section title like ``SectionHeader``'s: the page's manşet stays its only other heading.
            .accessibilityIdentifier(SectionHeader.titleIdentifier)
    }

    /// Caption size as in the drawing, so "Ortalama 25,2 · hedefin üstünde 78 gün" fits beside the title.
    private func headerSummary(_ summary: Text) -> some View {
        summary
            .font(.caption.monospacedDigit())
            .foregroundStyle(Color.ink.secondaryText)
            .accessibilityHidden(true)
    }

    /// Recorded days as points: filled at or above the target, a ring below it.
    @ChartContentBuilder
    private func dayPoints(_ series: GoalValueSeries) -> some ChartContent {
        ForEach(series.points.filter { $0.value >= series.target }, id: \.index) { point in
            PointMark(x: .value(Plot.day, point.index), y: .value(Plot.value, point.value))
                .symbol {
                    Circle().fill(Color.ink.accent).frame(width: 6, height: 6)
                }
        }
        ForEach(series.points.filter { $0.value < series.target }, id: \.index) { point in
            PointMark(x: .value(Plot.day, point.index), y: .value(Plot.value, point.value))
                .symbol {
                    Circle().fill(Color.ink.surface)
                        .overlay(Circle().strokeBorder(Color.ink.accent, lineWidth: 1.5))
                        .frame(width: 6, height: 6)
                }
        }
    }

    private func lineChart(_ series: GoalValueSeries, peak: GoalValueSeries.Point) -> some View {
        let top = max(peak.value, series.target, series.averages.map(\.value).max() ?? 0)
        // 90 days: a label at each month's first day. 30 days (accessibility sizes): a tick at the
        // first and the last day; the line under the plot names them.
        let isShort = Self.namesSpanBelow(span: series.span)
        let monthStarts = (0..<series.span).filter { series.start.addingDays($0)?.day == 1 }
        return Chart {
            RuleMark(y: .value(Plot.target, series.target))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .foregroundStyle(Color.ink.secondaryText)
            ForEach(series.averages, id: \.index) { point in
                LineMark(
                    x: .value(Plot.day, point.index), y: .value(Plot.value, point.value),
                    series: .value(Plot.segment, point.segment)
                )
                .interpolationMethod(.monotone)
                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                .foregroundStyle(Color.ink.text)
            }
            dayPoints(series)
        }
        .chartXScale(domain: -1...series.span)
        .chartYScale(domain: 0...(max(top, 1) * 1.08))
        .chartXAxis {
            if isShort {
                AxisMarks(values: [0, series.span - 1]) { _ in
                    AxisTick(length: 4, stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Color.ink.control)
                }
            } else {
                AxisMarks(values: monthStarts) { value in
                    AxisTick(length: 4, stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Color.ink.control)
                    AxisValueLabel(anchor: .top) {
                        if let index = value.as(Int.self), let day = series.start.addingDays(index) {
                            Text(monthText(day))
                                .font(.ink.meta)
                                .foregroundStyle(Color.ink.secondaryText)
                        }
                    }
                }
            }
        }
        .chartYAxis {
            // The target's label names it ("hedef 20"): beside the dashed line, off the plotted values.
            AxisMarks(
                position: .leading,
                values: Self.axisValues(target: series.target, top: top, domain: max(top, 1) * 1.08, gap: labelGap)
            ) { value in
                AxisValueLabel {
                    if let number = value.as(Double.self) {
                        Text(
                            number == series.target
                                ? PresentationLocalization.string(
                                    localized: "hedef \(number.formatted(Self.axisNumber.locale(locale)))",
                                    locale: locale)
                                : number.formatted(Self.axisNumber.locale(locale))
                        )
                        .font(.ink.meta.monospacedDigit())
                        .foregroundStyle(Color.ink.secondaryText)
                    }
                }
            }
        }
    }

    // MARK: Weekly / monthly bars

    @ViewBuilder
    private func periodic(_ totals: GoalPeriodTotals) -> some View {
        let peak = totals.peak
        VStack(alignment: .leading, spacing: 8) {
            header(Text(totalText(totals)))
            barChart(totals)
                .frame(height: Self.height)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    PresentationLocalization.string(
                        localized:
                            "\(Self.title(for: goal, isAccessibilitySize: typeSize.isAccessibilitySize, locale: locale)): toplam \(amount(totals.total)), en yüksek \(amount(peak?.total ?? 0)) \(peak.map { bucketText($0.start, unit: totals.unit) } ?? "")",
                        locale: locale))
            // Accessibility sizes: the first and the last period in a line under the plot, as the
            // daily plot does. On the axis two labels ran into each other on a 320 pt screen.
            if typeSize.isAccessibilitySize, let first = totals.buckets.first, let last = totals.buckets.last {
                Text(
                    verbatim: Self.spanText(
                        from: bucketText(first.start, unit: totals.unit),
                        to: bucketText(last.start, unit: totals.unit))
                )
                .font(.ink.meta)
                .foregroundStyle(Color.ink.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            }
            if title == nil {
                Text(totalText(totals))
                    .font(.ink.meta.monospacedDigit())
                    .foregroundStyle(Color.ink.secondaryText)
                    .accessibilityHidden(true)
            }
        }
    }

    private func totalText(_ totals: GoalPeriodTotals) -> String {
        switch totals.unit {
        case .week:
            PresentationLocalization.string(localized: "Son 12 haftada toplam \(amount(totals.total))", locale: locale)
        case .month:
            PresentationLocalization.string(localized: "Son 12 ayda toplam \(amount(totals.total))", locale: locale)
        }
    }

    private func barChart(_ totals: GoalPeriodTotals) -> some View {
        let top = max(totals.peak?.total ?? 0, totals.pace)
        let stacksSpan = typeSize.isAccessibilitySize
        let labelled = totals.buckets.map(\.index).filter { (totals.buckets.count - 1 - $0).isMultiple(of: 3) }
        return Chart {
            ForEach(totals.buckets, id: \.index) { bucket in
                if bucket.total > 0 {
                    BarMark(
                        x: .value(Plot.period, bucket.index), y: .value(Plot.value, bucket.total),
                        width: .fixed(14)
                    )
                    .foregroundStyle(Color.ink.accent)
                    .cornerRadius(2)
                    .annotation(position: .top, spacing: 2) {
                        // Twelve large numbers collide; at accessibility sizes the value axis speaks for the bars.
                        if !stacksSpan {
                            Text(verbatim: bucket.total.formatted(Self.axisNumber.locale(locale)))
                                .font(.ink.meta.monospacedDigit())
                                .foregroundStyle(Color.ink.secondaryText)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
            RuleMark(y: .value(Plot.target, totals.pace))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .foregroundStyle(Color.ink.secondaryText)
        }
        .chartXScale(domain: -0.6...(Double(totals.buckets.count) - 0.4))
        .chartYScale(domain: 0...(max(top, 1) * 1.15))
        .chartXAxis {
            if stacksSpan {
                AxisMarks(values: [0, max(totals.buckets.count - 1, 0)]) { _ in
                    AxisTick(length: 4, stroke: StrokeStyle(lineWidth: 1))
                        .foregroundStyle(Color.ink.control)
                }
            } else {
                AxisMarks(values: labelled) { value in
                    AxisValueLabel(anchor: .top) {
                        if let index = value.as(Int.self), totals.buckets.indices.contains(index) {
                            Text(bucketText(totals.buckets[index].start, unit: totals.unit))
                                .font(.ink.meta)
                                .foregroundStyle(Color.ink.secondaryText)
                        }
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(
                position: .leading,
                values: Self.axisValues(target: totals.pace, top: top, domain: max(top, 1) * 1.15, gap: labelGap)
            ) { value in
                AxisValueLabel {
                    if let number = value.as(Double.self) {
                        Text(
                            number == totals.pace
                                ? paceText(totals) : number.formatted(Self.axisNumber.locale(locale))
                        )
                        .font(.ink.meta.monospacedDigit())
                        .foregroundStyle(Color.ink.secondaryText)
                    }
                }
            }
        }
    }

    private func paceText(_ totals: GoalPeriodTotals) -> String {
        let value = totals.pace.formatted(Self.axisNumber.locale(locale))
        return switch totals.unit {
        case .week: PresentationLocalization.string(localized: "hedef \(value)", locale: locale)
        case .month: PresentationLocalization.string(localized: "ayda \(value)", locale: locale)
        }
    }

    /// The card's summary in the drawing's form: "Ortalama **25,2** · hedefin üstünde **78** gün". The
    /// average carries no unit; the target's legend item names it.
    private func dailySummary(average: Double, metCount: Int) -> Text {
        let mean = average.formatted(Self.axisNumber.locale(locale))
        let days = metCount.formatted(.number.locale(locale))
        let text = PresentationLocalization.string(
            localized: "Ortalama \(mean) · hedefin üstünde \(metCount) gün", locale: locale)
        return Self.styledSummary(text, highlights: [mean, days])
    }

    private static func styledSummary(_ text: String, highlights: [String]) -> Text {
        var attributed = AttributedString(text)
        var searchEnd = text.endIndex
        for token in highlights.reversed() {
            guard let range = text.range(of: token, options: .backwards, range: text.startIndex..<searchEnd),
                let lower = AttributedString.Index(range.lowerBound, within: attributed),
                let upper = AttributedString.Index(range.upperBound, within: attributed)
            else { continue }
            attributed[lower..<upper].foregroundColor = Color.ink.text
            attributed[lower..<upper].font = .caption.monospacedDigit().weight(.semibold)
            searchEnd = range.lowerBound
        }
        return Text(attributed)
    }

    /// The daily plot's key under the chart: filled point, ring, the 7-day line and the dashed target.
    /// The chart already reads as one element with its own summary, so VoiceOver skips the key.
    private func legend(target: Double) -> some View {
        InkFlowLayout(spacing: 12, lineSpacing: 4) {
            legendItem(Text("Ulaştı")) {
                Circle().fill(Color.ink.accent).frame(width: 7, height: 7)
            }
            legendItem(Text("Altında")) {
                Circle().strokeBorder(Color.ink.accent, lineWidth: 1.5).frame(width: 7, height: 7)
            }
            legendItem(Text("\(GoalValueSeries.window) gün ort.")) {
                Capsule().fill(Color.ink.text).frame(width: 14, height: 2.5)
            }
            legendItem(Text("Hedef \(target.formatted(Self.axisNumber.locale(locale)))")) {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 1))
                    path.addLine(to: CGPoint(x: 14, y: 1))
                }
                .stroke(Color.ink.secondaryText, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                .frame(width: 14, height: 2)
            }
        }
        .accessibilityHidden(true)
    }

    private func legendItem(_ label: Text, @ViewBuilder mark: () -> some View) -> some View {
        HStack(spacing: 4) {
            mark()
            label
                .font(.ink.meta)
                .foregroundStyle(Color.ink.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Text

    private func amount(_ value: Double) -> String {
        let number = value.formatted(.number.precision(.fractionLength(0)).locale(locale))
        return goal.unit.map { number + " " + $0 } ?? number
    }

    private func style(_ base: Date.FormatStyle) -> Date.FormatStyle {
        var style = base
        style.locale = locale
        style.timeZone = timeZone
        return style
    }

    private func dayText(_ day: CalendarDate) -> String {
        LocalDay.instant(for: day, timeZone: timeZone).formatted(style(.dateTime.day().month(.wide)))
    }

    private func dayString(_ day: CalendarDate) -> String {
        LocalDay.instant(for: day, timeZone: timeZone).formatted(style(.dateTime.day().month(.abbreviated)))
    }

    private func monthText(_ day: CalendarDate) -> String {
        LocalDay.instant(for: day, timeZone: timeZone).formatted(style(.dateTime.month(.abbreviated)))
    }

    private func bucketText(_ start: CalendarDate, unit: GoalPeriodTotals.Unit) -> String {
        let date = LocalDay.instant(for: start, timeZone: timeZone)
        return switch unit {
        case .week: date.formatted(style(.dateTime.day().month(.abbreviated)))
        case .month: date.formatted(style(.dateTime.month(.abbreviated)))
        }
    }
}
