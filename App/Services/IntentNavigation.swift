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
        mentionRequest = nil
        navigateToday()
    }
    /// Settings and Search on screen, until they are gone: a route to Today closes them.
    var isShellSheetUp = false
    /// Tests that run beside suites with sheets of their own replace it.
    @ObservationIgnored var isSheetOpen: () -> Bool = { PresentedSheet.isOpen }
    /// A sheet a route does not close, so perhaps with unsaved text: the page that presents it
    /// stays, because the sheet goes with its page.
    var hasOpenEditor: Bool { !isShellSheetUp && isSheetOpen() }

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
        // A sheet closed before it was up may never report that it is gone.
        if !isSheetOpen() { isShellSheetUp = false }
        onOpenToday?()
        todayRequest = UUID()
    }
}

/// Whether a window of the app presents a sheet that is not already closing.
@MainActor enum PresentedSheet {
    static var isOpen: Bool {
        #if os(macOS)
            NSApp.windows.contains { $0.sheetParent != nil }
        #else
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).contains {
                $0.rootViewController?.presentedViewController?.isBeingDismissed == false
            }
        #endif
    }
}

/// Settings and Search (``IntentNavigation/isShellSheetUp``).
private struct ShellSheet<Sheet: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let sheet: Sheet
    @Environment(IntentNavigation.self) private var navigation: IntentNavigation?

    func body(content: Content) -> some View {
        // Both ends: the Mac reports only the dismissal, a shell swap only the disappearance.
        content.sheet(isPresented: $isPresented, onDismiss: closed) {
            sheet
                .onAppear { navigation?.isShellSheetUp = true }
                .onDisappear(perform: closed)
        }
    }

    private func closed() { navigation?.isShellSheetUp = false }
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
