import Foundation
import SwiftUI
import Testing

@testable import Kenet

struct AppearancePreferenceTests {
    @Test func systemIsTheDefaultAndUnknownValuesFallBackToIt() throws {
        let name = "appearance.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        #expect(AppearancePreference.stored(in: defaults) == .system)
        defaults.set("dark", forKey: AppearancePreference.key)
        #expect(AppearancePreference.stored(in: defaults) == .dark)
        defaults.set("sepia", forKey: AppearancePreference.key)
        #expect(AppearancePreference.stored(in: defaults) == .system)
    }

    /// System overrides nothing; the other two name their scheme.
    @MainActor @Test func eachChoiceMapsToTheWindowOverride() {
        #if os(iOS)
            #expect(AppearancePreference.allCases.map(\.interfaceStyle) == [.unspecified, .light, .dark])
        #else
            #expect(AppearancePreference.allCases.map(\.appearanceName) == [nil, .aqua, .darkAqua])
        #endif
    }
}
