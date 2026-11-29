import SwiftUI

/// Künye counts: digits in `ink.text` semibold; the rest stays the caller's secondary colour
/// (`docs/design.md` rule 7 / colour table). Localization uses `%lld` catalog plurals.
enum InkByline {
    /// A bare number in the künye style (same as the former `bylineNumber` / `countNumber`).
    static func number(_ value: Int, locale: Locale = .autoupdatingCurrent) -> Text {
        Text(verbatim: value.formatted(.number.locale(locale)))
            .fontWeight(.semibold)
            .foregroundStyle(Color.ink.text)
    }

    /// Localizes `format(counts)` (must embed each count as `Int` so keys are `%lld …`) and paints
    /// every formatted count in ink.text semibold.
    static func phrase(
        _ counts: [Int], locale: Locale = .autoupdatingCurrent,
        format: ([Int], Locale) -> String
    ) -> Text {
        styled(format(counts, locale), highlighting: counts, locale: locale)
    }

    /// Single-count convenience.
    static func phrase(
        _ count: Int, locale: Locale = .autoupdatingCurrent,
        format: (Int, Locale) -> String
    ) -> Text {
        phrase([count], locale: locale) { values, locale in format(values[0], locale) }
    }

    /// Ranges of `counts` inside `text`, matched right-to-left so a date prefix cannot steal a digit.
    /// Returned left-to-right for painting. Pure: unit-tested without SwiftUI.
    static func highlightRanges(
        in text: String, counts: [Int], locale: Locale = .autoupdatingCurrent
    ) -> [Range<String.Index>] {
        var found: [Range<String.Index>] = []
        var searchEnd = text.endIndex
        for count in counts.reversed() {
            let digits = count.formatted(.number.locale(locale))
            let region = text.startIndex..<searchEnd
            guard let range = text.range(of: digits, options: .backwards, range: region) else {
                continue
            }
            found.append(range)
            searchEnd = range.lowerBound
        }
        return found.reversed()
    }

    private static func styled(_ text: String, highlighting counts: [Int], locale: Locale) -> Text {
        let ranges = highlightRanges(in: text, counts: counts, locale: locale)
        var attributed = AttributedString(text)
        for range in ranges {
            guard let lower = AttributedString.Index(range.lowerBound, within: attributed),
                let upper = AttributedString.Index(range.upperBound, within: attributed)
            else { continue }
            attributed[lower..<upper].foregroundColor = Color.ink.text
            attributed[lower..<upper].font = .body.weight(.semibold)
        }
        return Text(attributed)
    }
}
