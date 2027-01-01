import Foundation
import XCTest

/// One element the accessibility audit may report for one audit type, and why the report stands.
///
/// An element is named by its accessibility identifier or by its String Catalog key: the key matches the
/// element's label in every language of `App/Resources/Localizable.xcstrings` (a format argument
/// matches any text), so the table holds in an English and a Turkish run alike. `open` marks a real
/// finding that is not fixed yet; the reason says what fixing it needs.
struct AccessibilityAuditExemption {
    enum Element {
        case identifier(String)
        case identifierPrefix(String)
        case catalogKey(String)
        /// A label that carries the key's text among other parts ("Kişi · … · son görülme …").
        case containsCatalogKey(String)
        /// System chrome the catalog does not hold: its label in the test languages.
        case systemLabel([String])
        case labelPattern(String)
    }

    let type: XCUIAccessibilityAuditType
    let element: Element
    let reason: String
    var open = false
    /// The audited screens (the `screen` an audit names) this entry holds for; `nil` holds for all.
    var screens: Set<String>? = nil

    func applies(to screen: String?) -> Bool {
        guard let screens else { return true }
        return screen.map(screens.contains) ?? false
    }

    /// The reason as logged: an open finding says so.
    var logged: String { open ? "OPEN FINDING: " + reason : reason }

    func matches(identifier: String, label: String) -> Bool {
        switch element {
        case .identifier(let wanted): identifier == wanted
        case .identifierPrefix(let prefix): identifier.hasPrefix(prefix)
        case .catalogKey(let key): Catalog.shared.patterns(for: key).contains { label.wholeMatch(of: $0) != nil }
        case .containsCatalogKey(let key): Catalog.shared.patterns(for: key).contains { label.contains($0) }
        case .systemLabel(let labels): labels.contains(label)
        case .labelPattern(let pattern): (try? Regex(pattern)).map { label.wholeMatch(of: $0) != nil } ?? false
        }
    }
}

extension AccessibilityAuditExemption {
    /// Audit issues that name their element. Each entry is one element and one audit type.
    static let all: [AccessibilityAuditExemption] = [
        // MARK: dynamicType
        // Sheet toolbar words (InkSheet) sit in the system bar, which keeps bar-item text at its own
        // size at every Dynamic Type size (component.sheetReadingAX3.png); the page under it scales.
        .init(type: .dynamicType, element: .identifier("button.settings.close"), reason: Reason.barItem),
        .init(type: .dynamicType, element: .identifier("button.closeDay.close"), reason: Reason.barItem),
        .init(type: .dynamicType, element: .identifier("button.weeklyReview.cancel"), reason: Reason.barItem),
        .init(type: .dynamicType, element: .identifier("button.search.close"), reason: Reason.barItem),
        .init(type: .dynamicType, element: .identifier("button.relation.cancel"), reason: Reason.barItem),
        .init(type: .dynamicType, element: .identifier("button.relation.save"), reason: Reason.barItem),
        // List rows: the text uses semantic text styles and grows with Dynamic Type in the AX3
        // references; the audit's live size change does not reach text hosted in a list cell or a
        // system Menu label.
        .init(
            type: .dynamicType, element: .catalogKey("Bölüm"),
            reason: "section menu label grows (tasksScreen.tasksAX3.png)"),
        // The "Bu hafta" card's title and count are semantic text inside an InkCard; both grow in
        // the AX3 reference, but on iPad the audit's live size change does not reach the card text
        // and reports one of them on some runs (PR #377 run 42808922759: the count; dev 170b9aa:
        // the title), not on others.
        .init(
            type: .dynamicType, element: .identifierPrefix("tasks.weekly."),
            reason: "weekly card text grows (tasksScreen.tasksAX3.png); iPad audit misses card text",
            screens: ["tasks"]),
        // The day graph's legend caption is `.footnote` text under the legend; it grows in the AX3
        // reference, and the audit reports it on some iPhone runs (PR #378 run 42825559532).
        .init(
            type: .dynamicType,
            element: .catalogKey("Gün, o gün geçen her kayda bağlanır. Öteki çizgiler elle kurulan bağları gösterir."),
            reason: "graph legend caption grows (graph AX3 references); audit misses it on some runs",
            screens: ["dayGraph", "graph"]),
        // A subpage's back item (InkBackButton) is `.body` text and grows with Dynamic Type; on the
        // day graph it names the day ("Sunday, September 27"), and the CI runner's audit reported it
        // once (PR #380 run 42933878685) after the title stopped being cut to one line.
        .init(
            type: .dynamicType, element: .labelPattern(Pattern.weekdayDate),
            reason: "back item day title is .body text and grows with Dynamic Type",
            screens: ["dayGraph"]),
        .init(
            type: .dynamicType, element: .catalogKey("Yaklaşan"),
            reason: "section menu value grows (tasksScreen.tasksAX3.png)"),
        // Close the day's task rows use the same InkLabeledMenu (label and value are the system
        // Menu label the audit's live size change does not reach). Since the rows moved into a card
        // (D4) every local run reports the label or the value, one or the other.
        .init(
            type: .dynamicType, element: .catalogKey("Karar"),
            reason: "close-day choice menu label grows like the Tasks menu (tasksScreen.tasksAX3.png)"),
        .init(
            type: .dynamicType, element: .catalogKey("Kalsın"),
            reason: "close-day choice menu value grows like the Tasks menu (tasksScreen.tasksAX3.png)"),
        // Every SectionHeader title and counter carries the component's identifier (SectionHeader.swift):
        // section titles grow with Dynamic Type at AX3 (tasksScreen.tasksAX3.png "Devreden",
        // shell.todayLandscapeAX3.png "Hedefler", "Görevler"). On the CI runner the audit reports one
        // list-row title or another between runs ('Carried over', 'Unlinked mentions', …), so the
        // component is named, not each title.
        .init(type: .dynamicType, element: .identifier("sectionHeader"), reason: Reason.sectionHeader),
        .init(type: .dynamicType, element: .identifier("sectionHeader.count"), reason: Reason.sectionHeader),
        // The Relations header action ("Bağ kur") shares the SectionHeader's list row: its byline text
        // grows at AX3 (relations.sectionAX3.png), yet the entity page audit reports it on the CI runner
        // and locally alike (runs 40338860083, 40349149278, 40353693585), like the titles above.
        .init(
            type: .dynamicType, element: .identifier("button.addRelation"),
            reason: "Relations header action grows at AX3 (relations.sectionAX3.png)"),
        // The Tasks künye ("14 açık · 11 devreden") grows and wraps at AX3 (tasksScreen.tasksAX3.png,
        // largeText.tasksLandscapeAX3.png). In the iPad list column the audit reports it on some runs of
        // the CI runner and not on others (runs 44808684730, 45031517661), like the titles above.
        .init(
            type: .dynamicType, element: .catalogKey("%@ açık · %@"), reason: Reason.tasksByline,
            screens: ["tasks"]),
        // Days calendar weekday letters (`veryShortStandaloneWeekdaySymbols`, `.ink.meta`) in the list
        // column; they grow at AX3 (shell.todayLandscapeAX3.png: "S Ç P C C P"). Reported on the CI
        // runner's iPad only (run 39497456184, Today, 'S').
        .init(
            type: .dynamicType, element: .labelPattern(Pattern.weekdayLetter),
            reason: "calendar weekday letter grows (shell.todayLandscapeAX3.png)"),
        // iPad sidebar names grow and, at accessibility sizes, wrap (shell.todayLandscapeAX3.png,
        // largeText.todayLandscapeAX5.png). A row switches from the list's label to its name alone
        // (no icon) at those sizes, and the audit reports one row or another as not growing
        // (CI runs and locally, about one run in three; the names are whole in every reference).
        .init(type: .dynamicType, element: .identifierPrefix("sidebar."), reason: Reason.sidebarName),
        // EmptyState's sentence is body-sized serif and grows (largeText.tasksLandscapeAX3.png,
        // "Bir görev seç"); the CI runner reported the iPad detail column's one (run 39529050288).
        .init(type: .dynamicType, element: .identifier("emptyState"), reason: Reason.emptyState),
        // The entity page grows at AX3: subtitle, row dates, meta lines and links
        // (entities.personDatesAX3.png).
        .init(
            type: .dynamicType, element: .catalogKey("Günlükteki geçişlere dayanır."),
            reason: Reason.entityPage),
        // With mentions the note is the second sentence of the 90-day strip's one element ("1 day in
        // the last 90 days. Based on diary mentions.", Entity90DayStrip), which the whole-label entry
        // above stopped matching; the line is `.ink.meta` text that wraps whole at AX5 on iPhone 17e.
        .init(
            type: .dynamicType, element: .containsCatalogKey("Günlükteki geçişlere dayanır."),
            reason: "90-day strip note grows and wraps with Dynamic Type; the audit names the merged element",
            screens: ["unlinkedMentions"]),
        .init(type: .dynamicType, element: .catalogKey("Tümünü göster (%lld)"), reason: Reason.entityPage),
        .init(type: .dynamicType, element: .catalogKey("İlk geçiş"), reason: Reason.entityPage),
        .init(type: .dynamicType, element: .containsCatalogKey("son görülme %@"), reason: Reason.entityPage),
        .init(type: .dynamicType, element: .labelPattern(Pattern.shortDate), reason: Reason.entityPage),
        // Settings section rows (`PhoneSettingsView` InkCard): body text grows at AX3
        // (shellSheet.settingsSheetAX3.png); the audit's live size change does not reach list-cell text.
        .init(
            type: .dynamicType, element: .identifierPrefix("settings.section."),
            reason: Reason.settingsRow),
        // Entity page read-only rows (EntityView.labeledRow, "Gelen bağlantılar" and its count) and
        // the "Graph'ta göster" link use semantic styles (.footnote, .body) and grow in the AX3
        // reference; since the rows sit in an InkCard the audit's live size change reports the label
        // or the value, one or the other, on every run (d5-ci-duzeltme.md).
        .init(type: .dynamicType, element: .identifierPrefix("entity.labeledRow."), reason: Reason.entityPage),
        .init(type: .dynamicType, element: .catalogKey("Graph'ta göster"), reason: Reason.entityPage),
        // The goal card's title line is a `ViewThatFits` (one line, or the value under the name): the
        // audit's live size change measures the branch it left. Name, chip and value grow and are read
        // whole on the iPad at xxxLarge and AX3.
        .init(
            type: .dynamicType, element: .identifier("goals.row.title"), reason: Reason.goalTitle,
            screens: ["goals"]),
        .init(
            type: .textClipped, element: .identifier("goals.row.title"), reason: Reason.goalTitle,
            screens: ["goals"]),
        // Kanban card text: the title grows until its widest word fills the narrow column, then stops
        // (`InkWordFit`); project and date are `.footnote` text that grows and wraps
        // (tasksScreen.kanbanAX3.png). The live size change reports one card or another.
        .init(
            type: .dynamicType, element: .identifier("kanban.card.title"),
            reason: "card title grows until its widest word fits the column (tasksScreen.kanbanAX3.png)",
            screens: ["kanban"]),
        .init(
            type: .dynamicType, element: .identifier("kanban.card.meta"),
            reason: "card project and date grow (tasksScreen.kanbanAX3.png)", screens: ["kanban"]),
        // The priority mark inside the decorative task box: it scales with the box from a 12 pt floor.
        // The card speaks the priority as its value.
        .init(
            type: .dynamicType, element: .labelPattern("!!?"),
            reason: "decorative priority mark, scaled with its box; the card's value says the priority",
            screens: ["kanban"]),
        // MARK: textClipped
        .init(
            type: .textClipped, element: .catalogKey("Takvim ve Konum"),
            reason: "Settings row wraps to two lines at AX3 (shellSheet.settingsSheetAX3.png)"),
        .init(
            type: .textClipped, element: .catalogKey("Tanılama"),
            reason: "Settings row; rows wrap at AX3 (shellSheet.settingsSheetAX3.png)"),
        .init(
            type: .textClipped, element: .identifier("field.entities.filter"),
            reason: "single-line filter field: typed text scrolls sideways, as every text field does"),
        .init(
            type: .textClipped, element: .identifier("field.relation.search"),
            reason: "single-line filter field: typed text scrolls sideways, as every text field does"),
        .init(
            type: .textClipped, element: .identifier("field.search"),
            reason: "single-line search field: typed text scrolls sideways, as every text field does"),
        // The entity page's byline (iPad detail column, a list cell): no line limit; it wraps and is
        // read whole at every size (entities.personDatesAX3.png; the iPad app measured at xxxLarge
        // and AX3). The audit reports it on the iPad only.
        .init(type: .textClipped, element: .containsCatalogKey("son görülme %@"), reason: Reason.entityPage),
        // "Tümünü göster (n)" under the unlinked mentions: no line limit, it wraps. Reported only when
        // the row sits in the screen's lower third: the audit's size change grows the rows above and
        // pushes it under the tab bar; scrolled to the middle it is not reported (d5-ci-duzeltme.md).
        .init(
            type: .textClipped, element: .identifier("button.unlinkedMention.showAll"),
            reason: "position-dependent: the grown rows above push it under the tab bar (unlinkedMentions.light.png)"),
        // The entity page's section titles (SectionHeader, "Timeline"/"Zaman çizelgesi" and the rest)
        // have no line limit and are read whole. The test scrolls with swipes until the first "Link"
        // button shows, so where the page stops varies; a title that stops on the viewport's lower edge
        // (y 776 of 852 pt, under the tab bar) is reported as clipped by the audit's viewport cut
        // (PR #377 run 42808922759; the page's layout is unchanged from dev). Position, not size: only
        // this screen (d4-ci-duzeltme.md).
        .init(
            type: .textClipped, element: .identifier("sectionHeader"),
            reason: "position-dependent: the swipe-scrolled page can stop with a section title on the"
                + " viewport's lower edge (unlinkedMentions.light.png)",
            screens: ["unlinkedMentions"]),
        // Its counter ("1 day") is `fixedSize` and drawn whole in the audit's own screenshot (PR #381
        // run 42994956020); reported once on this swipe-scrolled page like the title above.
        .init(
            type: .textClipped, element: .identifier("sectionHeader.count"),
            reason: "position-dependent like the section title; the counter is fixedSize and drawn whole",
            screens: ["unlinkedMentions"]),
        .init(
            type: .textClipped, element: .identifier("field.quickEntry"),
            reason: "the placeholder ends in a written \"…\" (\"Gününden bir an…\") and is drawn whole",
            screens: ["todayAX3", "todayPadAX3"]),
        // iPad only (`…PadAX3`, LargeTextAuditUITests): the audit names these on the split shell, yet
        // each is drawn whole in the audit's own screenshots at AX3 and in captures at AX5
        // (iPad Pro 13", 2026-12-29). They have room to spare or wrap; the phone run stays strict.
        // Sidebar: one row or another between runs ("People", then "Today"), never the same set;
        // the names wrap and are whole in largeText.todayLandscapeAX5.png too.
        .init(
            type: .textClipped, element: .identifierPrefix("sidebar."), reason: Reason.padDrawnWhole,
            screens: [
                "todayPadAX3", "daysPadAX3", "tasksPadAX3", "entitiesPadAX3", "personPadAX3", "kanbanPadAX3",
            ]),
        .init(
            type: .textClipped, element: .identifierPrefix("tasks.projectCard."), reason: Reason.padDrawnWhole,
            screens: ["tasksPadAX3"]),
        .init(
            type: .textClipped, element: .identifierPrefix("kanban.card."), reason: Reason.padDrawnWhole,
            screens: ["kanbanPadAX3"]),
        .init(
            type: .textClipped, element: .catalogKey("Devam"), reason: Reason.padDrawnWhole,
            screens: ["kanbanPadAX3"]),
        // The month between the arrows of the iPad's Günlük column, in English ("December"): the
        // text keeps its full size for the audit and is drawn smaller (`InkWordFit`).
        .init(
            type: .textClipped, element: .identifier("days.calendar.month"), reason: Reason.padDrawnWhole,
            screens: ["todayPadAX3", "daysPadAX3"]),
        // MARK: hitRegion
        .init(
            type: .hitRegion, element: .systemLabel(["Hide Sidebar", "Kenar Çubuğunu Gizle", "Kenar çubuğunu gizle"]),
            reason: "the split view's own sidebar button (system chrome)"),
        .init(
            type: .hitRegion, element: .labelPattern("[0-9]+"),
            reason: "value of a read-only list row (EntityView \"Gelen bağlantılar\"); the list cell is the row"),
    ]

    /// Controls under 44 × 44 pt that ``AccessibilityAuditPolicy/assertTouchTargets(in:screen:)`` accepts.
    static let touchTargets: [AccessibilityAuditExemption] = [
        .init(
            type: .hitRegion, element: .systemLabel(["Legal", "Yasal"]),
            reason: "MapKit's own attribution link (system chrome)", screens: ["map"]),
        // iOS 26 shares the canvas height among them (29 pt each, CI run 52601177289).
        .init(
            type: .hitRegion, element: .identifier("graph.node"),
            reason: "VoiceOver's list of the canvas, drawn nowhere; a finger taps the drawn node"
                + " (GraphCanvas.minimumHitRadius)", screens: ["graph"]),
    ]
}

private enum Reason {
    static let sectionHeader = "SectionHeader text grows at AX3 (tasksScreen.tasksAX3.png, shell.todayLandscapeAX3.png)"
    static let tasksByline = "Tasks künye grows at AX3 (tasksScreen.tasksAX3.png, largeText.tasksLandscapeAX3.png)"
    static let entityPage = "entity page text grows with Dynamic Type (entities.personDatesAX3.png)"
    static let goalTitle =
        "goal card title line grows whole at xxxLarge and AX3; the audit measures the branch"
        + " ViewThatFits left"
    static let sidebarName =
        "sidebar name grows and wraps at accessibility sizes (largeText.todayLandscapeAX5.png)"
    static let emptyState = "EmptyState sentence grows with Dynamic Type (largeText.tasksLandscapeAX3.png)"
    static let padDrawnWhole = "iPad split shell: drawn whole at AX3 and AX5 on screen; the audit disagrees"
    static let barItem =
        "sheet toolbar word in the system bar, which keeps bar-item text at a fixed size"
        + " (component.sheetReadingAX3.png)"
    static let settingsRow =
        "Settings section row grows at AX3 (shellSheet.settingsSheetAX3.png); list-cell text"
        + " does not see the audit's live size change"
}

private enum Pattern {
    /// "10 Eki 2026" or "Oct 10, 2026".
    static let shortDate = #"\d{1,2} \p{L}{3}\.? \d{4}|\p{L}{3} \d{1,2}, \d{4}"#
    /// One weekday letter of the calendar header, English (S M T W F) or Turkish (P S Ç C).
    static let weekdayLetter = #"[SMTWFPÇC]"#
    /// A back item's day title: "Sunday, September 27" or "27 Eylül Pazar".
    static let weekdayDate = #"\p{L}+, \p{L}+ \d{1,2}|\d{1,2} \p{L}+ \p{L}+"#
}

/// The app's String Catalog read from the repository (the simulator shares the host's file system).
private final class Catalog: @unchecked Sendable {
    static let shared = Catalog()

    private let strings: [String: Any]

    private init() {
        let url = UITestSupport.repositoryRoot().appendingPathComponent("App/Resources/Localizable.xcstrings")
        let data = (try? Data(contentsOf: url)) ?? Data()
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        strings = root?["strings"] as? [String: Any] ?? [:]
    }

    /// Whole-label patterns for every translation of `key` (and the key itself): format arguments
    /// match any text.
    func patterns(for key: String) -> [Regex<AnyRegexOutput>] {
        var values = [key]
        if let entry = strings[key] as? [String: Any],
            let localizations = entry["localizations"] as? [String: Any]
        {
            for case let localization as [String: Any] in localizations.values {
                values += Self.values(in: localization)
            }
        }
        return values.compactMap { value in
            let escaped = NSRegularExpression.escapedPattern(for: value)
            let pattern = escaped.replacingOccurrences(
                of: #"%(\d+\\\$)?(lld|ld|d|@|f|\.\d+f)"#, with: ".+", options: .regularExpression)
            return try? Regex(pattern)
        }
    }

    /// Every `stringUnit.value` in a localization, plural and device variations included.
    private static func values(in node: [String: Any]) -> [String] {
        var result: [String] = []
        if let unit = node["stringUnit"] as? [String: Any], let value = unit["value"] as? String {
            result.append(value)
        }
        for case let child as [String: Any] in node.values {
            result += values(in: child)
        }
        return result
    }
}
