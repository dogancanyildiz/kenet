import Foundation

/// Device preference for the one-time first-launch tour (docs/screens.md "Tanıtım").
/// Stored in the app's UserDefaults, never in the vault or the App Group.
enum TourPreference {
    static let key = "tour.seen"

    /// DEBUG-only: XCUITest launches that must show the tour and then onboarding, without opening
    /// a vault (``AppLaunchPolicy/uiTestTourEnvironmentKey``).
    static func isForcedByUITest(
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Bool {
        #if DEBUG
            environment[AppLaunchPolicy.uiTestTourEnvironmentKey] != nil
        #else
            false
        #endif
    }

    static func hasSeen(in defaults: UserDefaults) -> Bool {
        defaults.bool(forKey: key)
    }

    /// Marks the tour as seen on this device. Settings → "Tanıtımı göster" ignores this flag.
    /// ContentView also sets its session-only hide and `@AppStorage`.
    static func markSeen(in defaults: UserDefaults) {
        defaults.set(true, forKey: key)
    }

    /// Pure decision for whether the tour covers the root at launch.
    ///
    /// - New install (onboarding required, not yet seen): shows.
    /// - Registered vault (onboarding not required): does not show, even if unseen.
    /// - Already seen: does not show at launch.
    /// - UI test vault / no-autostart: does not show at launch (existing UI tests enter the app).
    /// - `KENET_UITEST_TOUR`: forces the tour for the dedicated smoke test.
    static func shouldShow(
        hasSeen: Bool,
        requiresOnboarding: Bool,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) -> Bool {
        // Forced UI-test launches always start on the tour; ContentView hides it for the rest of
        // the session after dismiss (UserDefaults launch arguments can freeze `tour.seen`).
        if isForcedByUITest(environment: environment) { return true }
        return !hasSeen
            && requiresOnboarding
            && AppLaunchPolicy.allowsAutomaticStart(environment: environment, arguments: arguments)
    }

    /// Pure launch root: ContentView only forwards store and session flags into this.
    static func launchRoot(
        hasSeen: Bool,
        finishedThisSession: Bool,
        requiresOnboarding: Bool,
        isVaultInaccessible: Bool,
        forced: Bool,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) -> AppRootScreen {
        let showTour =
            !finishedThisSession
            && shouldShow(
                hasSeen: hasSeen,
                requiresOnboarding: requiresOnboarding || forced,
                environment: environment,
                arguments: arguments)
        return AppRootScreen.resolve(
            requiresOnboarding: requiresOnboarding || (forced && finishedThisSession),
            isVaultInaccessible: isVaultInaccessible,
            shouldShowTour: showTour)
    }
}
