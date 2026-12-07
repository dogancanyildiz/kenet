import SwiftUI
import VaultFormat

/// The three first-launch tour pages (docs/screens.md "Tanıtım"). Drawings use real components
/// with fictional sample content; no image assets.
struct TourView: View {
    var onFinished: () -> Void
    /// Fixed page for snapshots; `nil` lets the user swipe.
    var initialPage: TourPage? = nil

    @State private var page: TourPage = .write
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 0) {
            // Content (illustration + copy + dots) centers in the space above the buttons.
            contentAboveButtons
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .layoutPriority(0)
            // Pin buttons: never compress when the content region is tight (SE).
            buttons
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
                .padding(.top, InkSpacing.row)
                .padding(.bottom, InkSpacing.row)
        }
        .padding(.horizontal, InkSpacing.margin)
        .frame(maxWidth: InkSpacing.macPageWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .inkPage()
        .inkGlow()
        .accessibilityIdentifier("screen.tour")
        .onAppear {
            if let initialPage { page = initialPage }
        }
    }

    /// Illustration + title + body + dots, vertically centered; scrolls when the stack does not fit.
    private var contentAboveButtons: some View {
        GeometryReader { geo in
            let ax = dynamicTypeSize.isAccessibilitySize
            // AX keeps a smaller drawing so title/body stay fully visible (round 2 finding 7).
            let illustrationCap = geo.size.height * (ax ? 0.28 : 0.55)
            let stack = VStack(alignment: .leading, spacing: InkSpacing.row) {
                illustrations(maxHeight: illustrationCap)
                VStack(alignment: .leading, spacing: InkSpacing.row) {
                    PageHeadline(page.title)
                    Text(page.body)
                        .font(.body)
                        .foregroundStyle(Color.ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                pageDots
            }
            // ScrollView + minHeight: centers when short; scrolls when AX/SE overflows.
            // (ViewThatFits+Spacer always "fits" because Spacers collapse.)
            ScrollView {
                stack
                    .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .center)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    @ViewBuilder private func illustrations(maxHeight: CGFloat) -> some View {
        #if os(macOS)
            TourFittingIllustration(page: page, maxHeight: maxHeight)
                .accessibilityIdentifier("screen.tour.\(page.rawValue)")
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: page)
        #else
            TabView(selection: $page) {
                ForEach(TourPage.allCases) { item in
                    TourFittingIllustration(page: item, maxHeight: maxHeight)
                        .tag(item)
                        .accessibilityIdentifier("screen.tour.\(item.rawValue)")
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            // Cap height for every page so the title stays put while swiping (D4).
            .frame(height: max(80, maxHeight))
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: page)
        #endif
    }

    private var buttons: some View {
        // Keep the button band at the İleri+Geç height so the content region (and title) stay put.
        ZStack {
            VStack(spacing: InkSpacing.row) {
                Button("İleri", action: {})
                    .buttonStyle(InkPrimaryButtonStyle())
                Button("Tanıtımı geç", action: {})
                    .buttonStyle(InkTextButtonStyle())
            }
            .opacity(0)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            Group {
                if page == TourPage.allCases.last {
                    Button {
                        finish()
                    } label: {
                        Text("Başla")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(InkPrimaryButtonStyle())
                    .accessibilityIdentifier("button.tour.start")
                } else {
                    VStack(spacing: InkSpacing.row) {
                        Button {
                            advance()
                        } label: {
                            Text("İleri")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(InkPrimaryButtonStyle())
                        .accessibilityIdentifier("button.tour.next")
                        Button("Tanıtımı geç", action: finish)
                            .buttonStyle(InkTextButtonStyle())
                            .accessibilityIdentifier("button.tour.skip")
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var pageDots: some View {
        let total = TourPage.allCases.count
        let current = page.index + 1
        return HStack(spacing: 8) {
            ForEach(TourPage.allCases) { item in
                Circle()
                    .fill(item == page ? Color.ink.accent : Color.ink.control)
                    .frame(width: 8, height: 8)
            }
        }
        .frame(minWidth: TapTarget.minimumLength, minHeight: TapTarget.minimumLength)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Sayfa", comment: "Tour page indicator accessibility label"))
        .accessibilityValue(Text(verbatim: "\(current) / \(total)"))
        .accessibilityAdjustableAction { direction in
            let all = TourPage.allCases
            guard let index = all.firstIndex(of: page) else { return }
            switch direction {
            case .increment:
                if index + 1 < all.count { page = all[index + 1] }
            case .decrement:
                if index > 0 { page = all[index - 1] }
            @unknown default:
                break
            }
        }
    }

    private func advance() {
        let all = TourPage.allCases
        guard let index = all.firstIndex(of: page), index + 1 < all.count else {
            finish()
            return
        }
        page = all[index + 1]
    }

    private func finish() {
        onFinished()
    }
}

/// The three tour pages, in order.
enum TourPage: String, CaseIterable, Identifiable, Sendable {
    case write
    case tasks
    case people

    var id: String { rawValue }

    var index: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }

    var title: LocalizedStringKey {
        switch self {
        case .write: "Yaz, bağlansın"
        case .tasks: "Görevler ve hedefler"
        case .people: "Kişi ve gün geçmişi"
        }
    }

    var body: LocalizedStringKey {
        switch self {
        case .write: "Kısa bir olay yaz. Kişi ve konum adları kendiliğinden bağlanır."
        case .tasks: "Tarihli görev ekle, Kanban'da taşı, zincirli hedefi işaretle."
        case .people: "Kişi sayfasında son görüşmeyi gör. Graph ilişkileri gösterir."
        }
    }
}

/// Scales the drawing down when it exceeds `maxHeight`; never scales up.
/// Publishes the display height via ``TourDrawingHeightKey`` for the pager frame.
private struct TourFittingIllustration: View {
    let page: TourPage
    let maxHeight: CGFloat
    @State private var intrinsicHeight: CGFloat = 0

    private var displayHeight: CGFloat {
        intrinsicHeight > 1 ? min(intrinsicHeight, maxHeight) : min(160, maxHeight)
    }

    var body: some View {
        let scale: CGFloat = {
            guard intrinsicHeight > 1, maxHeight > 1, intrinsicHeight > maxHeight else { return 1 }
            return maxHeight / intrinsicHeight
        }()
        TourIllustration(page: page)
            .fixedSize(horizontal: false, vertical: true)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(
                        key: TourIllustrationHeightKey.self, value: proxy.size.height)
                }
            }
            .onPreferenceChange(TourIllustrationHeightKey.self) { value in
                // Ignore sub-point jitter so scale ↔ measure does not loop.
                if abs(value - intrinsicHeight) > 1 { intrinsicHeight = value }
            }
            .scaleEffect(scale, anchor: .center)
            .frame(height: displayHeight)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

private struct TourIllustrationHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Decorative illustration for one tour page (title/body live outside the pager).
private struct TourIllustration: View {
    let page: TourPage

    var body: some View {
        Group {
            switch page {
            case .write: TourWriteIllustration()
            case .tasks: TourTasksIllustration()
            case .people: TourPeopleIllustration()
            }
        }
        .inkPageColumn()
        .frame(maxWidth: .infinity)
    }
}

/// Quick-entry capsule with linked "Deniz", chip inside the capsule row, and a day-row event.
private struct TourWriteIllustration: View {
    @Environment(\.locale) private var locale
    @State private var mode: QuickEntryMode = .event

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            QuickEntryCapsule(mode: $mode, canSubmit: false, onSubmit: {}, isModeEnabled: false) {
                InkLinkedText(segments: entrySegments)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } accessory: {
                Text(verbatim: "09:41")
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.ink.well, in: Capsule())
            } chips: {
                // Same slot as Today quick entry (two-row capsule top row).
                TagChip(title: "Deniz", systemImage: "person")
            }
            .allowsHitTesting(false)
            InkCard {
                InkEventRow(time: "09:41", segments: Self.daySegments)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// EN word order: "Coffee with Deniz"; TR keeps the linked name first.
    private var entrySegments: [InkLinkSegment] {
        let resolved = PresentationLocalization.resolvedLocale(locale)
        if resolved.language.languageCode?.identifier == "en" {
            return [
                InkLinkSegment(text: "Coffee with ", kind: .plain),
                InkLinkSegment(text: "Deniz", kind: .person, target: "Deniz"),
            ]
        }
        return [
            InkLinkSegment(text: "Deniz", kind: .person, target: "Deniz"),
            InkLinkSegment(
                text: PresentationLocalization.string(localized: "'le kahve", locale: locale),
                kind: .plain),
        ]
    }

    private static var daySegments: [InkLinkSegment] {
        [
            InkLinkSegment(text: "Deniz", kind: .person, target: "Deniz"),
            InkLinkSegment(text: " · ", kind: .plain),
            InkLinkSegment(text: "Moda Sahili", kind: .place, target: "Moda Sahili"),
        ]
    }
}

/// Compact three-column Kanban and a 7-day goal streak strip.
private struct TourTasksIllustration: View {
    private let streak: [HeatmapCellKind] = [
        .full, .full, .full, .full, .empty, .full, .today,
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: InkSpacing.row) {
            HStack(alignment: .top, spacing: 8) {
                // Real Kanban column keys (KanbanLabels: Yapılacak / Devam / Bitti).
                kanbanColumn(title: "Yapılacak", cards: ["Raporu bitir"])
                kanbanColumn(title: "Devam", cards: ["Spor salonuna git"])
                kanbanColumn(title: "Bitti", cards: ["Deniz'le kahve"])
            }
            InkCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Spor")
                        .font(.ink.section)
                        .foregroundStyle(Color.ink.text)
                    Text("Güncel zincir: 4")
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                    HStack(spacing: 5) {
                        ForEach(Array(streak.enumerated()), id: \.offset) { _, kind in
                            HeatmapCell(
                                kind: kind,
                                size: 16,
                                isToday: kind == .today,
                                accessibilityValue: Text(verbatim: ""))
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func kanbanColumn(title: LocalizedStringKey, cards: [LocalizedStringKey]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.ink.meta.weight(.semibold))
                .foregroundStyle(Color.ink.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            ForEach(Array(cards.enumerated()), id: \.offset) { _, card in
                InkKanbanCard {
                    // Same size in every column — no per-card shrinking.
                    Text(card)
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.text)
                        .lineLimit(3)
                        .minimumScaleFactor(1)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

/// Person page head: name, alias, last meeting, 90-day dots, and a labeled Graph sketch.
private struct TourPeopleIllustration: View {
    /// Sparse mention pattern for a decorative 45-dot strip (about half of 90).
    private let recent: [Bool] = [
        false, false, true, false, false, false, true, false, false, true,
        false, false, false, false, true, false, true, false, false, false,
        false, true, false, false, false, false, false, true, false, false,
        true, false, false, false, true, false, false, false, false, true,
        false, false, true, false, true,
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: InkSpacing.row) {
            InkCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text(verbatim: "Deniz")
                        .font(.ink.section)
                        .foregroundStyle(Color.ink.text)
                    Text("takma ad \("Den")")
                        .font(.ink.meta)
                        .foregroundStyle(Color.ink.secondaryText)
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("Son görüşme")
                            .font(.headline)
                            .foregroundStyle(Color.ink.text)
                        Spacer(minLength: 8)
                        Text("3 gün önce")
                            .font(.ink.meta)
                            .foregroundStyle(Color.ink.secondaryText)
                    }
                    HStack(spacing: 1) {
                        ForEach(Array(recent.enumerated()), id: \.offset) { index, mentioned in
                            HeatmapCell(
                                kind: mentioned ? .full : .empty,
                                size: 6,
                                isToday: index == recent.count - 1,
                                accessibilityValue: Text(verbatim: ""))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            TourGraphSketch()
                .frame(maxWidth: .infinity)
                .frame(height: 120)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Three Graph nodes with names and clear edges — decorative, not interactive.
private struct TourGraphSketch: View {
    private struct Node: Identifiable {
        let id: String
        let name: String
        let kind: GraphNode.Kind
        let unit: CGPoint
    }

    private let nodes: [Node] = [
        Node(id: "deniz", name: "Deniz", kind: .person, unit: CGPoint(x: 0.18, y: 0.42)),
        Node(id: "mert", name: "Mert", kind: .person, unit: CGPoint(x: 0.50, y: 0.22)),
        Node(id: "moda", name: "Moda Sahili", kind: .place, unit: CGPoint(x: 0.82, y: 0.55)),
    ]

    var body: some View {
        GeometryReader { proxy in
            let radius: CGFloat = min(16, max(12, proxy.size.height * 0.12))
            ZStack {
                Canvas { context, size in
                    let points = nodes.map {
                        CGPoint(x: size.width * $0.unit.x, y: size.height * $0.unit.y)
                    }
                    var stroke = context
                    stroke.opacity = 0.7
                    for (index, point) in points.enumerated() {
                        guard index + 1 < points.count else { break }
                        var path = Path()
                        path.move(to: point)
                        path.addLine(to: points[index + 1])
                        stroke.stroke(
                            path, with: .color(Color.ink.rule), lineWidth: InkStroke.highPriority)
                    }
                    var close = Path()
                    close.move(to: points[0])
                    close.addLine(to: points[2])
                    stroke.stroke(
                        close, with: .color(Color.ink.rule), lineWidth: InkStroke.highPriority)
                    for (index, node) in nodes.enumerated() {
                        let point = points[index]
                        let rect = CGRect(
                            x: point.x - radius, y: point.y - radius, width: radius * 2,
                            height: radius * 2)
                        context.fill(
                            GraphNodeShape(kind: node.kind).path(in: rect),
                            with: .color(GraphNodeStyle.fill(node.kind)))
                    }
                }
                ForEach(nodes) { node in
                    Text(verbatim: node.name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.ink.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .position(
                            x: proxy.size.width * node.unit.x,
                            y: proxy.size.height * node.unit.y + radius + 12)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
