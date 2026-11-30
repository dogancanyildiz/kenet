import Foundation

/// Which top-level surface ContentView should present for the current vault session.
enum AppRootScreen: Equatable {
    case tour
    case onboarding
    case vaultInaccessible
    case main

    static func resolve(
        requiresOnboarding: Bool,
        isVaultInaccessible: Bool,
        shouldShowTour: Bool = false
    ) -> AppRootScreen {
        if shouldShowTour { return .tour }
        if requiresOnboarding { return .onboarding }
        if isVaultInaccessible { return .vaultInaccessible }
        return .main
    }
}
