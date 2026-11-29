import Foundation
import Testing

@testable import Kenet

@Suite("InkByline")
struct InkBylineTests {
    /// Dated day künye: the task count must be highlighted, not a digit stolen from the date (Y1).
    @Test func highlightRangesPrefersCountAfterDatePrefix() {
        let en = Locale(identifier: "en_US")
        let text = "Sunday, November 29, 2026 · 2 tasks"
        let ranges = InkByline.highlightRanges(in: text, counts: [2], locale: en)
        #expect(ranges.count == 1)
        let highlighted = String(text[ranges[0]])
        #expect(highlighted == "2")
        #expect(ranges[0].lowerBound == text.range(of: "2 tasks")?.lowerBound)
    }

    /// Week interval künye: the leading day number must not steal the task count.
    @Test func highlightRangesPrefersCountAfterWeekInterval() {
        let en = Locale(identifier: "en_US")
        let text = "3 – 9 November 2026 · 3 tasks"
        let ranges = InkByline.highlightRanges(in: text, counts: [3], locale: en)
        #expect(ranges.count == 1)
        #expect(String(text[ranges[0]]) == "3")
        #expect(ranges[0].lowerBound == text.range(of: "3 tasks")?.lowerBound)
    }

    /// Multi-count künye still paints each count once, left to right.
    @Test func highlightRangesFindsEachCountRightToLeft() {
        let en = Locale(identifier: "en_US")
        let text = "3 events · 1 task"
        let ranges = InkByline.highlightRanges(in: text, counts: [3, 1], locale: en)
        #expect(ranges.map { String(text[$0]) } == ["3", "1"])
    }
}
