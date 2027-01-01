#if os(iOS)
    import SwiftUI
    import Testing
    import UIKit
    import VaultFormat

    @testable import Kenet

    /// A widget link and a tapped notification over the iPhone's shell, with the app's own check of
    /// what is presented (``PresentedSheet``): an open editor keeps its text, Settings closes.
    @MainActor @Suite(.serialized, .timeLimit(.minutes(3)))
    struct OpenEditorRouteHostedTests {
        private typealias Shell = DuoShellBridgeHostedTests.DuoShell

        @Test func anOpenEditorKeepsItsTextOverAWidgetLinkAndANotification() async throws {
            try await Shell.hosted { shell in
                let link = try await prepare(shell)
                let today = LocalDay.today()
                shell.navigation.diaryEditor = DiaryEditorRoute(day: today, isToday: true)
                await shell.settleUntilEditor(for: today)
                let draft = shell.editorDraft(for: today)
                await shell.settle(until: { draft.isLoaded })
                draft.text = "Yarım cümle"
                await shell.settle(until: { shell.diaryText == "Yarım cümle" })
                try #require(PresentedSheet.depth == 1)

                await link.handler.open(link.url)
                shell.notifications.open(.tasks)
                await shell.settle(rounds: 30)
                #expect(shell.diaryText == "Yarım cümle", "the editor closed")
                #expect(shell.navigation.selectedTab == .today && shell.intent.goalRequest == nil)

                // The editor closed: the same taps work.
                shell.navigation.closeDiaryEditor(DiaryEditorRoute(day: today, isToday: true))
                await shell.settle(until: { PresentedSheet.depth == 0 })
                shell.notifications.open(.tasks)
                await shell.settle(until: { shell.navigation.selectedTab == .tasks })
                #expect(shell.navigation.selectedTab == .tasks)
                await link.handler.open(link.url)
                await shell.settle(until: { focusedField(in: shell) != nil })
                #expect(shell.navigation.selectedTab == .today && focusedField(in: shell) != nil, "the goal's amount")
            }
        }

        /// Settings alone closes and the goal opens after it; with a second sheet over it both stay.
        @Test func settingsClosesUnlessAnotherSheetIsOverIt() async throws {
            try await Shell.hosted { shell in
                let link = try await prepare(shell)
                shell.navigation.showingSettings = true
                await shell.settle(until: { PresentedSheet.depth == 1 && shell.intent.shellSheets.count == 1 })
                let settings = try #require(shell.presenter?.presentedViewController)
                let editor = UIViewController()
                settings.present(editor, animated: false)
                await shell.settle(until: { PresentedSheet.depth == 2 })
                try #require(PresentedSheet.depth == 2)

                await link.handler.open(link.url)
                shell.notifications.open(.tasks)
                await shell.settle(rounds: 30)
                #expect(shell.navigation.showingSettings && editor.viewIfLoaded?.window != nil)
                #expect(shell.navigation.selectedTab == .today && shell.intent.goalRequest == nil)

                editor.dismiss(animated: false)
                await shell.settle(until: { PresentedSheet.depth == 1 })
                await link.handler.open(link.url)
                await shell.settle(until: { focusedField(in: shell) != nil })
                #expect(!shell.navigation.showingSettings && PresentedSheet.depth == 0)
                #expect(shell.intent.shellSheets.isEmpty)
                #expect(focusedField(in: shell) != nil, "the goal's amount")
            }
        }

        private func prepare(_ shell: Shell) async throws -> (handler: WidgetLinkHandler, url: URL) {
            let intent = shell.intent
            shell.notifications.canLeavePage = { intent.canLeavePage() }
            let store = shell.store
            let water = try #require(try await store.goalDefinitions().first { $0.key == "su" })
            let id = IntentGoal(definition: water, root: try #require(store.vaultURL)).id
            let actions = IntentActions(store: store, permitsStart: { true }, isLocked: { false })
            return (WidgetLinkHandler(actions: actions, navigation: intent), WidgetLink.openGoal(id: id).url)
        }

        /// The goal page's amount field: the only number pad on these pages.
        private func focusedField(in shell: Shell) -> UITextField? {
            func walk(_ view: UIView) -> UITextField? {
                if let field = view as? UITextField, field.isFirstResponder, field.keyboardType != .default {
                    return field
                }
                return view.subviews.lazy.compactMap(walk).first
            }
            return walk(shell.window)
        }
    }
#endif
