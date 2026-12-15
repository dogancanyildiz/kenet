import SwiftUI

#if os(macOS)
    import AppKit
#endif

/// Root sections of the Mac sidebar, in sidebar order.
enum DesktopSection: String, CaseIterable, Identifiable {
    case today, days, tasks, people, places, goals, summaries, graph, map
    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .today: "Bugün"
        case .days: "Günlük"
        case .tasks: "Görevler"
        case .people: "Kişiler"
        case .places: "Konumlar"
        case .goals: "Hedefler"
        case .summaries: "Özetler"
        case .graph: "Graph"
        case .map: "Harita"
        }
    }

    var symbol: String {
        switch self {
        case .today: "sun.max"
        case .days: "book.closed"
        case .tasks: "checklist"
        case .people: "person.2"
        case .places: "mappin.and.ellipse"
        case .goals: "target"
        case .summaries: "chart.bar"
        case .graph: "point.3.connected.trianglepath.dotted"
        case .map: "map"
        }
    }
}

/// One selectable sidebar row: a section, a Tasks board or a project.
enum MacSidebarEntry: Hashable {
    case section(DesktopSection)
    case kanban
    case timeline
    case project(String)

    /// Accessibility identifier of the row, `sidebar.<key>` (UI tests, the screen tour).
    var identifier: String {
        switch self {
        case .section(let section): "sidebar.\(section.rawValue)"
        case .kanban: "sidebar.kanban"
        case .timeline: "sidebar.timeline"
        case .project(let name): "sidebar.project.\(name)"
        }
    }

    /// Boards and projects sit one level under "Görevler".
    var isNested: Bool {
        if case .section = self { false } else { true }
    }

    var symbol: String {
        switch self {
        case .section(let section): section.symbol
        case .kanban: "rectangle.split.3x1"
        // An outline Gantt like the drawing's `tm-i-gantt`; `chart.bar.xaxis` is solid bars.
        case .timeline: "align.horizontal.left"
        case .project: "folder"
        }
    }

    var title: Text {
        switch self {
        case .section(let section): Text(section.title)
        case .kanban: Text("Kanban")
        case .timeline: Text("Zaman çizelgesi")
        case .project(let name): Text(verbatim: name)
        }
    }
}

/// Sidebar content and selection as pure values (unit-tested).
enum MacSidebar {
    /// Rows top to bottom; the arrow keys walk them in this order, sub-entries included.
    static func entries(projects: [String]) -> [MacSidebarEntry] {
        DesktopSection.allCases.flatMap { section -> [MacSidebarEntry] in
            guard section == .tasks else { return [.section(section)] }
            return [.section(.tasks), .kanban, .timeline] + projects.map(MacSidebarEntry.project)
        }
    }

    /// The one selected row: the section, and inside "Görevler" the row of the open layout.
    static func selection(section: DesktopSection?, tasks: TasksShellState.Layout) -> MacSidebarEntry? {
        guard let section else { return nil }
        guard section == .tasks else { return .section(section) }
        switch tasks {
        case .list: return .section(.tasks)
        case .kanban: return .kanban
        case .timeline: return .timeline
        case .project(let name): return .project(name)
        }
    }
}

#if os(macOS)
    @MainActor
    enum MacSidebarFocus {
        /// Nothing holds the keyboard focus: no first responder, or the window itself. Reading
        /// the first responder is a query; SwiftUI has no way to ask "is focus anywhere else".
        static func isUnowned(in window: NSWindow?) -> Bool {
            guard let window, let responder = window.firstResponder else { return true }
            return responder === window
        }

        /// The diary window the sidebar lives in (`MainWindowMarker`); the key one when several
        /// are open. A key window elsewhere (Settings, the quick-entry panel) is not it, so it
        /// does not decide whether the sidebar's focus is free.
        static func sidebarWindow(among windows: [NSWindow], key: NSWindow?) -> NSWindow? {
            let diarys = windows.filter { $0.identifier == MainWindowMarker.identifier }
            return diarys.first { $0 === key } ?? diarys.first
        }
    }
#endif

/// Colors of a sidebar row (`docs/design.md`, rule 12, Şafak drawing `c-mac`): the selected row
/// is the accent's soft tone with the accent icon and semibold ink; the other rows keep ordinary
/// ink and a gray outline icon. In a window that is not key the selected icon turns gray too.
enum MacSidebarChrome {
    /// Fill inset from the sidebar edges, like the system selection.
    static let fillInset: CGFloat = 10

    /// `nil`: no fill (a row that is not selected). One tone in both window states: it stays
    /// visible on the elevated sidebar (`well` did not).
    static func fillToken(isSelected: Bool, isWindowActive: Bool) -> InkPalette.Token? {
        isSelected ? .accentSoft : nil
    }

    static func titleToken(isSelected: Bool, isWindowActive: Bool) -> InkPalette.Token {
        .text
    }

    static func iconToken(isSelected: Bool, isWindowActive: Bool) -> InkPalette.Token {
        isSelected && isWindowActive ? .accent : .secondaryText
    }

    /// iOS row names: icon and name on one line, cut at the end. At accessibility text sizes
    /// the row is the name alone, wrapped between words and read whole: the icon's column is
    /// room the longest name needs to keep its words in one piece.
    static func wrapsTitle(dynamicTypeSize: DynamicTypeSize) -> Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    /// How far a one-line name shrinks before it is cut. The selected row is semibold: at 17 pt
    /// "Zaman çizelgesi" is then about 6 pt wider than the room beside its icon in the 240 pt
    /// sidebar, and was cut to "Zaman çizelg…" only while selected.
    static let titleMinimumScale: CGFloat = 0.9

    /// The same for a project name at accessibility sizes. A project name is one word (a tag)
    /// with nowhere to wrap: "performans" at AX5 is wider than the row and broke inside the
    /// word ("perfor- / mans"). It keeps one line and shrinks instead (as the project cards do).
    static let accessibilityProjectMinimumScale: CGFloat = 0.6

    /// Lines of a name at accessibility sizes: a project name keeps one, the others wrap
    /// between their words.
    static func accessibilityLineLimit(for entry: MacSidebarEntry) -> Int? {
        if case .project = entry { 1 } else { nil }
    }
}

/// The sidebar list. Selection stays the system's (arrow keys, focus, VoiceOver "selected");
/// only its drawing is ours, so the selected row reads in both appearances.
///
/// iOS (the iPhone Duo inner screen, an iPad) draws the same rows. A touch selects through
/// the list: an extra tap gesture there keeps the list from selecting at all, so ``onClick``
/// comes from the list's own choice (a tap on the selected row is a choice too), and the
/// keyboard focus hand-back is Mac only.
struct MacSidebarList: View {
    let entries: [MacSidebarEntry]
    @Binding var selection: MacSidebarEntry?
    /// Runs on every click or tap on a row, also when it is already selected.
    var onClick: (MacSidebarEntry) -> Void = { _ in }
    /// Set by the shell when a choice in the sidebar swaps the split view: the new list takes
    /// the keyboard focus the old one had, so the arrow keys keep walking the rows. Mac only.
    var restoresFocus: Binding<Bool> = .constant(false)
    #if os(macOS)
        /// False once focus has gone somewhere else in this sidebar's window (the user clicked
        /// into the page): then the sidebar leaves it there. Focus in another window (Settings,
        /// a panel) does not count.
        var focusIsFree: @MainActor () -> Bool = {
            MacSidebarFocus.isUnowned(
                in: MacSidebarFocus.sidebarWindow(among: NSApp.windows, key: NSApp.keyWindow))
        }
        @FocusState private var isFocused: Bool
    #endif
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        List(selection: listSelection) {
            ForEach(entries, id: \.self) { entry in
                MacSidebarRow(
                    entry: entry, isSelected: selection == entry,
                    isWindowActive: appearsActive
                )
                #if os(macOS)
                    .simultaneousGesture(TapGesture().onEnded { onClick(entry) })
                #endif
                .accessibilityIdentifier(entry.identifier)
            }
        }
        .listStyle(.sidebar)
        // A legacy scroller (a mouse, with scroll bars set to automatic) reserves its
        // width, so the row background stops short of the trailing edge. The indicator
        // is not drawn; the list still scrolls with the wheel, the trackpad and the arrow keys.
        .scrollIndicators(.never, axes: .vertical)
        .scrollContentBackground(.hidden)
        .background(Color.ink.elevated)
        #if os(macOS)
            // In a short window the rows scroll under the opaque toolbar: a hairline marks the edge.
            .inkScrollEdgeRule()
            .focused($isFocused)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                MacSidebarQuickEntryCard()
            }
            // The window toolbar draws no ground (`inkPage()`): rows scrolled up under it are
            // covered by the sidebar's own ground.
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear.frame(height: 0)
                .background { Color.ink.elevated.ignoresSafeArea(.container, edges: .top) }
            }
        #else
            // iPadOS floats the sidebar as a glass panel over the system's gray; the panel is
            // elevated like the Mac sidebar. The keyboard focus halo is not drawn over the
            // fill (the fill already marks the row; focus and VoiceOver stay the system's).
            .tint(Color.clear)
        #endif
        .macSidebarColumn()
        #if os(macOS)
            .task {
                guard restoresFocus.wrappedValue else { return }
                restoresFocus.wrappedValue = false
                // One request, one turn after the list is installed: asked any earlier it is
                // dropped (measured in the app and in the hosted test). It never takes focus
                // from another control.
                isFocused = false
                await Task.yield()
                guard !Task.isCancelled, focusIsFree() else { return }
                isFocused = true
            }
        #endif
    }
}

extension MacSidebarList {
    /// Mac: the list's selection itself; the tap gesture reports clicks. iOS: every choice the
    /// list makes, the selected row tapped again included, also reports the click. A new row
    /// is so handled twice (the selection's own choice, then the click); both ask the shell for
    /// the same section, as the Mac's selection and click do, so the second changes nothing.
    fileprivate var listSelection: Binding<MacSidebarEntry?> {
        #if os(macOS)
            $selection
        #else
            Binding(
                get: { selection },
                set: { entry in
                    selection = entry
                    if let entry { onClick(entry) }
                })
        #endif
    }
}

struct MacSidebarRow: View {
    let entry: MacSidebarEntry
    let isSelected: Bool
    let isWindowActive: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        label
            .padding(.leading, entry.isNested ? InkSpacing.margin : 0)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .focusEffectDisabled()
            .inkPointerHighlight()
            .listRowBackground(background)
    }

    /// One line, shrunk a little before it is cut with "…" at the end. At accessibility sizes on iOS no column is wide enough for
    /// "Zaman çizelgesi" beside its icon: the row is the name alone, wrapped between its words
    /// and read whole. VoiceOver reads the name in both (the icon was never read).
    @ViewBuilder private var label: some View {
        #if os(iOS)
            if MacSidebarChrome.wrapsTitle(dynamicTypeSize: dynamicTypeSize) {
                let lines = MacSidebarChrome.accessibilityLineLimit(for: entry)
                title
                    .lineLimit(lines)
                    .minimumScaleFactor(lines == nil ? 1 : MacSidebarChrome.accessibilityProjectMinimumScale)
            } else {
                Label {
                    title
                        .lineLimit(1)
                        .minimumScaleFactor(MacSidebarChrome.titleMinimumScale)
                        .truncationMode(.tail)
                } icon: {
                    icon
                }
            }
        #else
            Label {
                title
            } icon: {
                icon
            }
        #endif
    }

    private var title: some View {
        entry.title
            .fontWeight(isSelected ? .semibold : .regular)
            .foregroundStyle(
                color(MacSidebarChrome.titleToken(isSelected: isSelected, isWindowActive: isWindowActive)))
    }

    private var icon: some View {
        Image(systemName: entry.symbol)
            // The drawing's icons are outlines: the iPadOS sidebar would fill some of them.
            .symbolVariant(.none)
            .foregroundStyle(
                color(MacSidebarChrome.iconToken(isSelected: isSelected, isWindowActive: isWindowActive)))
    }

    private var background: some View {
        RoundedRectangle(cornerRadius: InkSize.kanbanCorner, style: .continuous)
            .fill(fillStyle)
            .padding(.horizontal, MacSidebarChrome.fillInset)
    }

    private var fillStyle: Color {
        MacSidebarChrome.fillToken(isSelected: isSelected, isWindowActive: isWindowActive).map(color) ?? .clear
    }

    private func color(_ token: InkPalette.Token) -> Color { Color(token.assetName) }
}
