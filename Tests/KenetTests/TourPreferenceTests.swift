import Foundation
import Testing

@testable import Kenet

struct TourPreferenceTests {
    @Test func newInstallShowsTourOnce() throws {
        let defaults = try TestDefaults()
        defer { defaults.clean() }
        #expect(!TourPreference.hasSeen(in: defaults.defaults))
        #expect(
            TourPreference.shouldShow(
                hasSeen: false, requiresOnboarding: true, environment: [:], arguments: []))
        TourPreference.markSeen(in: defaults.defaults)
        #expect(TourPreference.hasSeen(in: defaults.defaults))
        #expect(
            !TourPreference.shouldShow(
                hasSeen: true, requiresOnboarding: true, environment: [:], arguments: []))
    }

    @Test func registeredVaultHidesTourEvenWhenUnseen() {
        #expect(
            !TourPreference.shouldShow(
                hasSeen: false, requiresOnboarding: false, environment: [:], arguments: []))
    }

    @Test func uiTestVaultHidesTourAtLaunch() {
        #expect(
            !TourPreference.shouldShow(
                hasSeen: false, requiresOnboarding: true,
                environment: ["KENET_UITEST_VAULT": "/tmp/vault"], arguments: []))
        #expect(
            !TourPreference.shouldShow(
                hasSeen: false, requiresOnboarding: true,
                environment: ["KENET_NO_AUTOSTART": "1"], arguments: []))
    }

    @Test func uiTestTourForceShowsRegardlessOfSeenFlag() {
        let environment = ["KENET_UITEST_TOUR": "1"]
        #expect(TourPreference.isForcedByUITest(environment: environment))
        #expect(
            TourPreference.shouldShow(
                hasSeen: false, requiresOnboarding: false, environment: environment, arguments: []))
        #expect(
            TourPreference.shouldShow(
                hasSeen: true, requiresOnboarding: false, environment: environment, arguments: []))
    }

    @Test func appRootPrefersTourOverOnboarding() {
        #expect(
            AppRootScreen.resolve(
                requiresOnboarding: true, isVaultInaccessible: false, shouldShowTour: true) == .tour)
        #expect(
            AppRootScreen.resolve(
                requiresOnboarding: true, isVaultInaccessible: false, shouldShowTour: false)
                == .onboarding)
    }

    @Test func markSeenWritesSeenFlag() throws {
        let defaults = try TestDefaults()
        defer { defaults.clean() }
        #expect(!TourPreference.hasSeen(in: defaults.defaults))
        TourPreference.markSeen(in: defaults.defaults)
        #expect(TourPreference.hasSeen(in: defaults.defaults))
    }

    @Test func launchRootShowsTourForNewInstall() {
        #expect(
            TourPreference.launchRoot(
                hasSeen: false, finishedThisSession: false, requiresOnboarding: true,
                isVaultInaccessible: false, forced: false, environment: [:], arguments: [])
                == .tour)
    }

    @Test func launchRootHidesTourWhenFinishedThisSession() {
        #expect(
            TourPreference.launchRoot(
                hasSeen: false, finishedThisSession: true, requiresOnboarding: true,
                isVaultInaccessible: false, forced: false, environment: [:], arguments: [])
                == .onboarding)
    }

    @Test func launchRootHidesTourWhenVaultRegistered() {
        #expect(
            TourPreference.launchRoot(
                hasSeen: false, finishedThisSession: false, requiresOnboarding: false,
                isVaultInaccessible: false, forced: false, environment: [:], arguments: [])
                == .main)
    }

    @Test func launchRootForcedShowsThenOnboardingAfterFinish() {
        #expect(
            TourPreference.launchRoot(
                hasSeen: true, finishedThisSession: false, requiresOnboarding: false,
                isVaultInaccessible: false, forced: true,
                environment: ["KENET_UITEST_TOUR": "1"], arguments: []) == .tour)
        #expect(
            TourPreference.launchRoot(
                hasSeen: true, finishedThisSession: true, requiresOnboarding: false,
                isVaultInaccessible: false, forced: true,
                environment: ["KENET_UITEST_TOUR": "1"], arguments: []) == .onboarding)
    }
}
