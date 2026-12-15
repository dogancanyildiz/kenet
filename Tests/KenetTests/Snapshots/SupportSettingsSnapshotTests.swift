#if os(iOS)
    import SnapshotTesting
    import SwiftUI
    import Testing
    import UIKit

    @testable import Kenet

    enum SupportSettingsSnapshotCase: String, CaseIterable, Sendable {
        case loadedLight
        case unavailableLight
        case thankedLight
        case unverifiedLight
        case supporterLight
        case unconfirmedLight
        case unconfirmedDark
        /// The rows at an accessibility size: the price under the name, the badge at the head.
        case loadedAX3

        var colorScheme: SnapshotColorScheme { self == .unconfirmedDark ? .dark : .light }

        var dynamicType: SnapshotDynamicType { self == .loadedAX3 ? .accessibility3 : .medium }
    }

    /// The support page over a store in memory (``InMemorySupportStorefront``): no App Store.
    @MainActor @Suite("Support settings snapshots", .serialized)
    struct SupportSettingsSnapshotTests {
        static func service(for snapshotCase: SupportSettingsSnapshotCase) async -> SupportService {
            let storefront = InMemorySupportStorefront()
            switch snapshotCase {
            case .loadedLight, .loadedAX3, .thankedLight: break
            case .supporterLight: storefront.history = [SupportHistoryEntry(productID: SupportTier.large.productID)]
            case .unavailableLight: storefront.catalog = nil
            case .unverifiedLight: storefront.purchaseOutcome = .unverified
            case .unconfirmedLight, .unconfirmedDark: storefront.purchaseOutcome = .unconfirmed
            }
            let service = SupportService(storefront: storefront)
            await service.loadProducts()
            await service.refreshBadges()
            switch snapshotCase {
            case .thankedLight, .unverifiedLight, .unconfirmedLight, .unconfirmedDark: await service.buy(.medium)
            case .loadedLight, .loadedAX3, .unavailableLight, .supporterLight: break
            }
            return service
        }

        /// The Settings hub with both badges under the vault card: supporter (medium) and test team.
        @Test func hubWithBadges() async throws {
            let context = try TaskTestContext(sample: false)
            defer { context.clean() }
            let service = SupportService(
                storefront: InMemorySupportStorefront(history: [.medium]), testerProbe: { true })
            await service.refreshBadges()

            await SnapshotHost.assertView(
                colorScheme: .light, dynamicType: .medium, increaseContrast: false, named: "badges",
                store: context.store, testName: "hub"
            ) {
                NavigationStack {
                    PhoneSettingsView(store: context.store)
                }
                .environment(service)
                .environment(\.locale, snapshotLocale)
            }
        }

        @Test(arguments: SupportSettingsSnapshotCase.allCases)
        func support(_ snapshotCase: SupportSettingsSnapshotCase) async throws {
            let context = try TaskTestContext(sample: false)
            defer { context.clean() }
            let service = await Self.service(for: snapshotCase)

            await SnapshotHost.assertView(
                colorScheme: snapshotCase.colorScheme,
                dynamicType: snapshotCase.dynamicType,
                increaseContrast: false,
                named: snapshotCase.rawValue,
                store: context.store,
                testName: "support"
            ) {
                NavigationStack {
                    SupportSettingsView(service: service)
                }
                .environment(\.locale, snapshotLocale)
            }
        }
    }
#endif
