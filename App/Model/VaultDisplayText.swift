import Foundation
import SwiftUI
import VaultFormat

/// Display-only transforms for vault text. Never used on write paths.
enum VaultDisplayText {
    /// Replaces wikilink markup with the visible label and strips trailing app block ids.
    /// Multiline input is handled line-by-line (fences left intact).
    static func line(_ text: String) -> String {
        transform(text, stripBlockIDs: true)
    }

    /// Same as ``line(_:)`` but keeps trailing block identifiers (frontmatter values).
    static func wikilinksOnly(_ text: String) -> String {
        transform(text, stripBlockIDs: false)
    }

    /// Applies ``line(_:)`` to each line (empty lines preserved; CRLF normalized for display).
    static func multiline(_ text: String) -> String {
        transform(text, stripBlockIDs: true)
    }

    /// ``multiline(_:)`` for a note body: Markdown headings lose their `#` marks and read as headings.
    /// Everything else, fenced code included, stays as written.
    static func noteBody(_ text: String) -> AttributedString {
        var result = AttributedString()
        var fenceOpen = false
        var fenceMarker: UInt8?
        var fenceCount = 0
        for (index, line) in multiline(text).split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            if index > 0 { result.append(AttributedString("\n")) }
            let isCode = updateFence(
                bytes: Array(line.utf8), fenceOpen: &fenceOpen, fenceMarker: &fenceMarker, fenceCount: &fenceCount)
            if !isCode, let heading = line.wholeMatch(of: /\ {0,3}(#{1,6})[\ \t]+(.*\S)\s*/) {
                var value = AttributedString(String(heading.2))
                value.font = .ink.section
                value.accessibilityHeadingLevel = .init(rawValue: heading.1.count) ?? .unspecified
                result.append(value)
            } else {
                result.append(AttributedString(String(line)))
            }
        }
        return result
    }

    private static func transform(_ text: String, stripBlockIDs: Bool) -> String {
        let normalized =
            text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        var fenceOpen = false
        var fenceMarker: UInt8?
        var fenceCount = 0
        let lines = normalized.split(separator: "\n", omittingEmptySubsequences: false)
        let mapped = lines.map { substring -> String in
            let line = String(substring)
            let bytes = Array(line.utf8)
            if updateFence(
                bytes: bytes, fenceOpen: &fenceOpen, fenceMarker: &fenceMarker, fenceCount: &fenceCount)
            {
                return line
            }
            let stripped = stripWikilinksOnLine(line)
            return stripBlockIDs ? stripBlockIdentifiers(stripped) : stripped
        }
        return mapped.joined(separator: "\n")
    }

    /// Returns true when the line is inside a fence or is a fence delimiter (open or close).
    private static func updateFence(
        bytes: [UInt8], fenceOpen: inout Bool, fenceMarker: inout UInt8?, fenceCount: inout Int
    ) -> Bool {
        let indent = bytes.prefix(while: { $0 == 0x20 || $0 == 0x09 }).count
        let text = bytes.dropFirst(indent)
        if fenceOpen, let marker = fenceMarker {
            let run = text.prefix(while: { $0 == marker }).count
            if indent <= 3, run >= fenceCount, text.dropFirst(run).allSatisfy({ $0 == 0x20 || $0 == 0x09 }) {
                fenceOpen = false
                fenceMarker = nil
                fenceCount = 0
            }
            return true
        }
        guard let marker = text.first, marker == 0x60 || marker == 0x7E else { return false }
        let count = text.prefix(while: { $0 == marker }).count
        guard count >= 3 else { return false }
        if marker == 0x60, text.dropFirst(count).contains(0x60) { return false }
        guard indent <= 3 else { return false }
        fenceOpen = true
        fenceMarker = marker
        fenceCount = count
        return true
    }

    private static func stripWikilinksOnLine(_ text: String) -> String {
        let document = RawDocument(bytes: text.utf8)
        var bytes = Array(text.utf8)
        for link in document.links.reversed() {
            let offset = document.lines.prefix(link.line).reduce(document.hasByteOrderMark ? 3 : 0) {
                $0 + $1.bytes.count
            }
            var lower = offset + link.byteRange.lowerBound
            if link.isEmbedded, lower > 0, bytes[lower - 1] == 0x21 {
                lower -= 1
            }
            let upper = offset + link.byteRange.upperBound
            let label = Array(visibleLabel(for: link).utf8)
            if label.isEmpty {
                var removeLower = lower
                var removeUpper = upper
                if removeLower > 0, bytes[removeLower - 1] == 0x20 {
                    removeLower -= 1
                } else if removeUpper < bytes.count, bytes[removeUpper] == 0x20 {
                    removeUpper += 1
                }
                bytes.replaceSubrange(removeLower..<removeUpper, with: [])
            } else {
                bytes.replaceSubrange(lower..<upper, with: label)
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }

    private static func visibleLabel(for link: WikiLink) -> String {
        if let display = link.displayText, !display.isEmpty { return display }
        if link.target.isEmpty {
            switch link.anchor {
            case .heading(let heading): return heading
            case .block: return ""
            case nil: return ""
            }
        }
        let target = caretStrippedTarget(link.target)
        if target.isEmpty { return "" }
        if target.contains("/") {
            let name = (target as NSString).lastPathComponent
            if name.lowercased().hasSuffix(".md") {
                return String(name.dropLast(3))
            }
            return name
        }
        return target
    }

    /// `Ad^blok` (caret in target, no `#` anchor) shows as `Ad`.
    private static func caretStrippedTarget(_ target: String) -> String {
        guard let caret = target.firstIndex(of: "^") else { return target }
        return String(target[..<caret])
    }

    /// Trailing app-produced block id: space + `^` + 6 `[a-z0-9]` at end of line.
    /// Only the app's format is stripped; longer hand-named Obsidian ids stay visible.
    private static func stripBlockIdentifiers(_ text: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: #"\s+\^[a-z0-9]{6}\s*$"#) else {
            return text
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: range, withTemplate: "")
    }
}

/// Search-result preview only: vault display rules plus fence delimiter / horizontal-rule lines
/// and ATX `#` markers dropped. Fence *interior* is kept verbatim (no list or heading transforms).
enum SearchPreviewText {
    static func display(_ text: String) -> String {
        let normalized =
            text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        var fenceOpen = false
        var fenceMarker: Character?
        var fenceCount = 0
        let lines = normalized.split(separator: "\n", omittingEmptySubsequences: false)
        let result = lines.compactMap { substring -> String? in
            let line = String(substring)
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if let fence = fenceDelimiterRun(trimmed) {
                if fenceOpen, fence.marker == fenceMarker, fence.count >= fenceCount {
                    fenceOpen = false
                    fenceMarker = nil
                    fenceCount = 0
                } else if !fenceOpen {
                    fenceOpen = true
                    fenceMarker = fence.marker
                    fenceCount = fence.count
                }
                return nil
            }
            if fenceOpen { return line }
            if isHorizontalRule(trimmed) { return nil }
            return stripListMarker(stripHeadingMarkers(VaultDisplayText.line(line)))
        }
        return result.joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Preview title; when the match is only fence markers, fall back to the note name.
    static func title(_ text: String, file: String) -> String {
        let preview = display(text)
        return preview.isEmpty ? noteDisplayName(file) : preview
    }

    /// Vault-relative path → note name without `.md` (never a folder path).
    static func noteDisplayName(_ file: String) -> String {
        let name = (file as NSString).lastPathComponent
        if name.lowercased().hasSuffix(".md") {
            return String(name.dropLast(3))
        }
        return name
    }

    private static func fenceDelimiterRun(_ trimmed: String) -> (marker: Character, count: Int)? {
        guard let first = trimmed.first, first == "`" || first == "~" else { return nil }
        let count = trimmed.prefix(while: { $0 == first }).count
        guard count >= 3 else { return nil }
        let rest = trimmed.dropFirst(count)
        if first == "`", rest.contains("`") { return nil }
        return (first, count)
    }

    /// CommonMark-style thematic break: three or more `-`, `*`, or `_`, spaces allowed between.
    private static func isHorizontalRule(_ trimmed: String) -> Bool {
        let marks = trimmed.filter { !$0.isWhitespace }
        guard marks.count >= 3, let first = marks.first, "-*_".contains(first) else { return false }
        return marks.allSatisfy { $0 == first }
    }

    private static func stripHeadingMarkers(_ line: String) -> String {
        var index = line.startIndex
        while index < line.endIndex, line[index] == " " || line[index] == "\t" {
            index = line.index(after: index)
        }
        var hashes = 0
        var cursor = index
        while cursor < line.endIndex, line[cursor] == "#", hashes < 6 {
            hashes += 1
            cursor = line.index(after: cursor)
        }
        guard hashes > 0, cursor < line.endIndex, line[cursor] == " " || line[cursor] == "\t" else {
            return line
        }
        let afterSpace = line.index(after: cursor)
        return String(line[afterSpace...])
    }

    /// Vault-format task status characters inside `- [.] ` (space, x/X, /, -).
    private static let taskBoxStatuses: Set<Character> = [" ", "x", "X", "/", "-"]

    /// Drops `- ` / `* ` list markers and known task boxes for search preview only.
    /// Ordered markers (`1.` / `1)`) and `+` stay — they are content in Turkish prose.
    private static func stripListMarker(_ line: String) -> String {
        var index = line.startIndex
        while index < line.endIndex, line[index] == " " || line[index] == "\t" {
            index = line.index(after: index)
        }
        let body = line[index...]
        guard let first = body.first, first == "-" || first == "*" else { return line }

        var cursor = body.index(after: body.startIndex)
        guard cursor < body.endIndex, body[cursor] == " " || body[cursor] == "\t" else {
            return line
        }
        cursor = body.index(after: cursor)
        while cursor < body.endIndex, body[cursor] == " " || body[cursor] == "\t" {
            cursor = body.index(after: cursor)
        }
        if cursor < body.endIndex, body[cursor] == "[" {
            var box = body.index(after: cursor)
            if box < body.endIndex {
                let status = body[box]
                box = body.index(after: box)
                if box < body.endIndex, body[box] == "]", taskBoxStatuses.contains(status) {
                    box = body.index(after: box)
                    if box == body.endIndex { return "" }
                    if body[box] == " " || body[box] == "\t" {
                        box = body.index(after: box)
                        while box < body.endIndex, body[box] == " " || body[box] == "\t" {
                            box = body.index(after: box)
                        }
                        return String(body[box...])
                    }
                }
            }
        }
        return String(body[cursor...])
    }
}
