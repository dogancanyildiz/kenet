import Foundation

/// The app's side of a widget tap (`WidgetLink`): it opens Today, opens a number goal there on its
/// amount, and marks a yes/no goal for today through the App Intent path (`IntentActions.markGoal`). A local or selected vault's
/// goals come this way; an iCloud vault's are marked in the widget (`WidgetGoalMarker`). A mark
/// asked while the app is locked waits for the unlock.
///
/// The link's source is not checked: the app registers no URL scheme, so only WidgetKit opens a
/// `kenet-widget` link here (`ReleaseConfigurationTests`). A registered scheme would let any app
/// mark goals; it then needs a source check first.
@MainActor final class WidgetLinkHandler {
    private let actions: IntentActions
    private let navigation: IntentNavigation
    /// The goal a tap asked to mark while the app was locked.
    private(set) var pendingMark: String?
    /// The number goal a locked tap asked to open; the next tap replaces it.
    private(set) var pendingGoal: String?

    init(actions: IntentActions, navigation: IntentNavigation) {
        self.actions = actions
        self.navigation = navigation
    }

    /// False for a URL that is not a widget link; it is left to whoever else handles it.
    @discardableResult func open(_ url: URL) async -> Bool {
        guard let link = WidgetLink(url: url) else { return false }
        pendingGoal = nil
        if link == .write {
            navigation.openTodayForWriting(isLocked: actions.isLocked())
            return true
        }
        navigation.openToday()
        switch link {
        case .markGoal(let id): await mark(id)
        case .openGoal(let id): await openGoal(id)
        case .today, .write: break
        }
        return true
    }

    /// Marks the goal a locked tap asked for.
    func unlocked() async {
        guard !actions.isLocked() else { return }
        navigation.unlocked()
        if let id = pendingGoal {
            pendingGoal = nil
            await openGoal(id)
        }
        guard let id = pendingMark else { return }
        pendingMark = nil
        await mark(id)
    }

    /// Today is already asked for: a goal deleted since the widget drew, another vault's goal or a
    /// vault that does not open leaves it there.
    private func openGoal(_ id: String) async {
        guard !actions.isLocked() else {
            pendingGoal = id
            return
        }
        let asked = navigation.todayRequest
        let goal = try? await actions.goals().first { $0.id == id }?.definition
        // Opening the vault took time: a later tap (Today, write) or a new lock comes first.
        guard navigation.todayRequest == asked else { return }
        guard !actions.isLocked() else {
            pendingGoal = id
            return
        }
        guard let goal, goal.kind == .number else { return }
        navigation.openGoal(goal)
    }

    private func mark(_ id: String) async {
        do {
            _ = try await actions.markGoal(id: id)
        } catch IntentActionError.appLocked {
            pendingMark = id
        } catch {
            // The goal or the vault is gone since the widget drew: Today shows the day as it is.
        }
    }
}
