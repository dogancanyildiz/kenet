import AppIntents
import Foundation
import GoalTracking
import Observation
import SwiftUI

@MainActor @Observable
final class IntentNavigation {
    static let shared = IntentNavigation()
    @ObservationIgnored var onOpenToday: (() -> Void)?
    struct MentionRequest {
        let id = UUID()
        let entity: EntitySummary
        let vault: URL?
    }
    private(set) var mentionRequest: MentionRequest?
    private(set) var todayRequest: UUID?
    private(set) var focusRequest: UUID?
    private(set) var pendingFocus = false
    /// A number goal the Today page opens on its amount (the chain widget); the page takes it.
    private(set) var goalRequest: GoalDefinition?

    func openTodayForWriting(isLocked: Bool = IntentActions.shared.isLocked()) {
        if isLocked {
            pendingFocus = true
            return
        }
        pendingFocus = false
        guard canLeavePage() else { return }
        mentionRequest = nil
        focusRequest = UUID()
        navigateToday()
    }

    func unlocked() {
        if pendingFocus { openTodayForWriting(isLocked: false) }
    }
    func mention(_ entity: EntitySummary, vault: URL?) {
        mentionRequest = MentionRequest(entity: entity, vault: vault)
        navigateToday()
    }
    func takeMention(vault: URL?) -> EntitySummary? {
        defer { mentionRequest = nil }
        guard mentionRequest?.vault == vault else { return nil }
        return mentionRequest?.entity
    }
    func openToday() {
        pendingFocus = false
        guard canLeavePage() else { return }
        mentionRequest = nil
        navigateToday()
    }
    /// Settings and Search on screen, until they are gone: a route closes them. By presentation, as
    /// a shell swap can show the new sheet before the old one goes.
    var shellSheets: Set<UUID> = []
    /// Tests that run beside suites with sheets of their own replace it.
    @ObservationIgnored var sheetDepth: () -> Int = { PresentedSheet.depth }
    /// A sheet besides Settings and Search, or over them, so perhaps with unsaved text. It would go
    /// with the page or the sheet that presents it.
    var hasOpenEditor: Bool { sheetDepth() > shellSheets.count }

    /// Whether a tap from outside the app (widget, Siri, notification) may change the page: with an
    /// editor open it is dropped.
    func canLeavePage() -> Bool {
        // A sheet closed before it was up may never report that it is gone.
        if sheetDepth() == 0 { shellSheets = [] }
        return !hasOpenEditor
    }

    /// After ``openToday()``: Today's page pushes the goal, unless an editor is open.
    func openGoal(_ goal: GoalDefinition) {
        if !hasOpenEditor { goalRequest = goal }
    }
    func takeGoal() -> GoalDefinition? {
        defer { goalRequest = nil }
        return goalRequest
    }
    private func navigateToday() {
        goalRequest = nil
        onOpenToday?()
        todayRequest = UUID()
    }
}

/// The sheets over the shells, stacked ones counted each, without those already closing. Every
/// shell takes a route, so all their windows count; on the Mac the Settings window is not one.
@MainActor enum PresentedSheet {
    static var depth: Int {
        #if os(macOS)
            NSApp.windows.filter { $0.identifier == MainWindowMarker.identifier }.reduce(0) { total, window in
                total + sequence(first: window, next: \.attachedSheet).dropFirst().reduce(0) { count, _ in count + 1 }
            }
        #else
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
                .compactMap(\.rootViewController).reduce(0) { total, root in
                    total
                        + sequence(first: root, next: \.presentedViewController).dropFirst()
                        .prefix { !$0.isBeingDismissed }.count
                }
        #endif
    }
}

/// Settings and Search (``IntentNavigation/shellSheets``).
private struct ShellSheet<Sheet: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let sheet: Sheet
    @State private var id = UUID()
    @Environment(IntentNavigation.self) private var navigation: IntentNavigation?

    func body(content: Content) -> some View {
        // Both ends: the Mac reports only the dismissal, a shell swap only the disappearance.
        content.sheet(isPresented: $isPresented, onDismiss: closed) {
            sheet
                .onAppear { navigation?.shellSheets.insert(id) }
                .onDisappear(perform: closed)
        }
    }

    private func closed() { navigation?.shellSheets.remove(id) }
}

extension View {
    /// A sheet that a route to Today closes.
    func shellSheet(isPresented: Binding<Bool>, @ViewBuilder content: () -> some View) -> some View {
        modifier(ShellSheet(isPresented: isPresented, sheet: content))
    }
}

/// App target implementation; the widget target supplies a no-op implementation.
extension OpenQuickEntryIntent {
    @MainActor
    func perform() async throws -> some IntentResult {
        IntentNavigation.shared.openTodayForWriting()
        return .result()
    }
}
