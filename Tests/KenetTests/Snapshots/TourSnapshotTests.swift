#if os(iOS)
    import SnapshotTesting
    import SwiftUI
    import Testing
    import UIKit

    @testable import Kenet

    /// Tour pages × light/dark, one English light page, one AX size. References are recorded by
    /// CI `record-snapshots` (docs/development.md); do not commit locally recorded PNGs.
    enum TourSnapshotCase: String, CaseIterable, Sendable {
        case writeLight, writeDark
        case tasksLight, tasksDark
        case peopleLight, peopleDark
        case writeEnglishLight
        case writeAccessibility

        var page: TourPage {
            switch self {
            case .writeLight, .writeDark, .writeEnglishLight, .writeAccessibility: .write
            case .tasksLight, .tasksDark: .tasks
            case .peopleLight, .peopleDark: .people
            }
        }

        var colorScheme: SnapshotColorScheme {
            switch self {
            case .writeDark, .tasksDark, .peopleDark: .dark
            default: .light
            }
        }

        var locale: Locale {
            switch self {
            case .writeEnglishLight: Locale(identifier: "en_US")
            default: snapshotLocale
            }
        }

        var dynamicType: SnapshotDynamicType {
            switch self {
            case .writeAccessibility: .accessibility3
            default: .medium
            }
        }
    }

    @MainActor
    @Suite("Tour snapshots", .serialized)
    struct TourSnapshotTests {
        @Test(arguments: TourSnapshotCase.allCases)
        func tour(_ snapshotCase: TourSnapshotCase) async throws {
            let context = try SnapshotHost.makeContext()
            defer { context.clean() }
            await SnapshotHost.assertView(
                colorScheme: snapshotCase.colorScheme,
                dynamicType: snapshotCase.dynamicType,
                increaseContrast: false,
                named: snapshotCase.rawValue,
                store: context.store,
                testName: "tour"
            ) {
                TourView(onFinished: {}, initialPage: snapshotCase.page)
                    .environment(\.locale, snapshotCase.locale)
            }
        }
    }
#endif
