import Testing

@testable import Kenet

/// The Tasks list at large text sizes: a project card keeps its name whole and a row's meta
/// line goes onto a second line instead of breaking its words.
@Suite
struct TasksListRowMetaTests {
    @Test func accessibilitySizesAlwaysWrap() {
        #expect(TasksListRowMeta.wraps(isAccessibilitySize: true, isCarriedOver: true, hasRecurrence: false))
        #expect(TasksListRowMeta.wraps(isAccessibilitySize: true, isCarriedOver: false, hasRecurrence: false))
    }

    @Test func carriedOverLineStaysOneLineBelowAccessibilitySizes() {
        #expect(!TasksListRowMeta.wraps(isAccessibilitySize: false, isCarriedOver: true, hasRecurrence: false))
        #expect(TasksListRowMeta.wraps(isAccessibilitySize: false, isCarriedOver: true, hasRecurrence: true))
        #expect(TasksListRowMeta.wraps(isAccessibilitySize: false, isCarriedOver: false, hasRecurrence: false))
    }

    @Test func oneRowNeedsItsIdealWidth() {
        #expect(TaskMetaLineLayout.fitsOnOneRow(idealWidth: 132, in: 132))
        #expect(TaskMetaLineLayout.fitsOnOneRow(idealWidth: 132.4, in: 132))
        #expect(!TaskMetaLineLayout.fitsOnOneRow(idealWidth: 150, in: 132))
    }
}

#if os(iOS)
    import SwiftUI
    import VaultFormat

    @MainActor @Suite
    struct TasksLargeTextTests {
        nonisolated static let sizes: [DynamicTypeSize] = [
            .large, .xxxLarge, .accessibility1, .accessibility3, .accessibility5,
        ]
        /// A 320 pt screen less the page margins.
        static let cardWidth: CGFloat = 320 - 2 * InkSpacing.margin

        /// "performans" broke into "perfor- / mans" beside the color dot at AX5.
        @Test(arguments: sizes)
        func projectCardKeepsItsNameOnOneLine(_ size: DynamicTypeSize) {
            func card(_ name: String) -> some View {
                TaskProjectCard(
                    project: name, completed: 0, total: 1, width: size.isAccessibilitySize ? nil : 170)
            }
            let word = Self.height(of: card("performans"), size: size)
            let longWord = Self.height(of: card("dokumantasyon"), size: size)
            let letter = Self.height(of: card("p"), size: size)
            // A name that shrinks to fit is lower than the letter; one that wrapped would be taller.
            #expect(word <= letter, "the name wrapped at \(size)")
            #expect(longWord <= letter, "the long name wrapped at \(size)")
        }

        /// The iPad columns at AX5 cut the state to "Not start…". A chip short of width is drawn
        /// smaller, so it is lower than with room to spare; a cut one keeps its height.
        @Test func chipsShrinkInsteadOfBeingCut() {
            let state = ProjectStateChip(state: .notStarted)
            let project = KanbanProjectChip(project: "performans")
            let size = DynamicTypeSize.accessibility5
            #expect(Self.height(of: state, size: size, width: 170) < Self.height(of: state, size: size, width: 700))
            #expect(Self.height(of: project, size: size, width: 170) < Self.height(of: project, size: size, width: 700))
        }

        /// The month asked for more than the iPad's Günlük column has, and the stack it widened cut
        /// the day rows at both edges.
        @Test(arguments: [DynamicTypeSize.large, .accessibility3, .accessibility5])
        func monthStaysInsideTheDaysColumn(_ size: DynamicTypeSize) throws {
            let context = try TaskTestContext()
            defer { context.clean() }
            let column: CGFloat = 304
            let month = DaysCalendarView(store: context.store) { _ in }.environment(\.dynamicTypeSize, size)
            let width = UIHostingController(rootView: month)
                .sizeThatFits(in: CGSize(width: column, height: 4000)).width
            #expect(width <= column, "the month is \(width) pt wide at \(size)")
            let day = DayOverview(
                id: "diary/2026-09-27.md", date: CalendarDate("2026-09-27")!, eventCount: 12, diaryCount: 0,
                preview: nil, taskCount: 12)
            let row = UIHostingController(rootView: DayRow(day: day).environment(\.dynamicTypeSize, size))
                .sizeThatFits(in: CGSize(width: column - 2 * InkSpacing.margin, height: 4000)).width
            #expect(row <= column - 2 * InkSpacing.margin, "the day row is \(row) pt wide at \(size)")
        }

        /// "No project · Sep 26 ↓" shared a short line out at xxxL and drew "No / proje / ct". The
        /// parts now flow: the row is at most one meta line taller than it is with room to spare.
        /// The title is one word: a title that wraps grows the row too.
        @Test(arguments: [DynamicTypeSize.large, .xxxLarge])
        func metaLineFlowsInsteadOfBreakingWords(_ size: DynamicTypeSize) async throws {
            let locale = Locale(identifier: "en_US")
            let heights = try await Self.rowHeights(titles: ["Dinlen"], size: size, locale: locale)
            let line = Self.height(
                of: Text(verbatim: "Sep").font(.ink.meta).fixedSize(), size: size, locale: locale)
            let (narrow, wide) = (heights[0].narrow, heights[0].wide)
            #expect(narrow <= wide + line + 3, "the meta line broke a word at \(size): \(narrow) > \(wide) + \(line)")
        }

        /// A long title takes a second line and is cut there (Y34); accessibility sizes cut nothing.
        @Test(arguments: [DynamicTypeSize.large, .xxxLarge, .accessibility1])
        func titleTakesTwoLinesAtMost(_ size: DynamicTypeSize) async throws {
            let words = "Hafta sonu dinlenme planı yap"
            let long = Array(repeating: words, count: 4).joined(separator: " ")
            let longer = Array(repeating: words, count: 8).joined(separator: " ")
            let heights = try await Self.rowHeights(titles: ["Dinlen", long, longer], size: size).map(\.narrow)
            #expect(heights[1] > heights[0] + 10, "the title was cut to one line at \(size)")
            if size.isAccessibilitySize {
                #expect(heights[2] > heights[1], "the title was cut at \(size)")
            } else {
                #expect(heights[2] == heights[1], "the title went past its limit at \(size)")
                #expect(heights[1] < heights[0] * 1.8, "the title took more than two lines at \(size)")
            }
        }

        /// Each title's row on a narrow phone card and with room to spare.
        private static func rowHeights(
            titles: [String], size: DynamicTypeSize, locale: Locale = Locale(identifier: "tr_TR")
        ) async throws -> [(narrow: CGFloat, wide: CGFloat)] {
            let context = try TaskTestContext()
            defer { context.clean() }
            try FileManager.default.createDirectory(
                at: context.file.deletingLastPathComponent(), withIntermediateDirectories: true)
            let lines = titles.map { "- [ ] \($0) 🔽 📅 2026-09-26\n" }.joined()
            try Data("# 2026-10-03\n\n## Tasks\n\n\(lines)".utf8).write(to: context.file)
            await context.start()
            let rows = try await context.store.allTasks().sorted { $0.sourceLine < $1.sourceLine }
            try #require(rows.count == titles.count)
            return rows.map { row in
                // CI's Swift 6.3 does not carry the main actor into a local function.
                @MainActor func view(width: CGFloat) -> some View {
                    TasksListRow(
                        store: context.store, row: row, day: CalendarDate("2026-09-20")!, isOverdue: false,
                        isBusy: false, allowsReopening: true, namesMissingProject: true
                    ) {}
                    .environment(\.shellKind, .tabs)
                    .frame(width: width)
                }
                return (
                    height(of: view(width: cardWidth), size: size, locale: locale),
                    height(of: view(width: 700), size: size, width: 700, locale: locale)
                )
            }
        }

        private static func height(
            of view: some View, size: DynamicTypeSize, width: CGFloat = cardWidth,
            locale: Locale = Locale(identifier: "tr_TR")
        ) -> CGFloat {
            let sized =
                view
                .frame(width: width)
                .environment(\.dynamicTypeSize, size)
                .environment(\.locale, locale)
            return UIHostingController(rootView: sized)
                .sizeThatFits(in: CGSize(width: width, height: 4000)).height
        }
    }
#endif
