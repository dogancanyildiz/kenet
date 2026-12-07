import SwiftUI

/// The device's appearance choice. Never written to the vault.
enum AppearancePreference: String, CaseIterable {
    case system, light, dark

    static let key = "appearance.preference"

    static func stored(in defaults: UserDefaults = .standard) -> AppearancePreference {
        defaults.string(forKey: key).flatMap(AppearancePreference.init) ?? .system
    }

    var title: LocalizedStringResource {
        switch self {
        case .system: "settings.appearance.system"
        case .light: "settings.appearance.light"
        case .dark: "settings.appearance.dark"
        }
    }

    // Set on the window (iOS) and the app (Mac), not with `preferredColorScheme`: that one does not
    // reach the Mac quick-entry panel, and going back to nil can leave an open sheet unchanged.
    // Neither override touches the contrast setting, so Increase Contrast keeps working.
    #if os(iOS)
        var interfaceStyle: UIUserInterfaceStyle {
            switch self {
            case .system: .unspecified
            case .light: .light
            case .dark: .dark
            }
        }
    #else
        var appearanceName: NSAppearance.Name? {
            switch self {
            case .system: nil
            case .light: .aqua
            case .dark: .darkAqua
            }
        }

        /// Every window and panel follows the app's appearance; nil follows the system.
        @MainActor func applyToApp() {
            NSApplication.shared.appearance = appearanceName.flatMap(NSAppearance.init(named:))
        }
    #endif
}

#if os(iOS)
    extension View {
        /// Applies the appearance choice to the window holding this view, with its sheets and covers.
        func appAppearance() -> some View { modifier(AppAppearanceModifier()) }
    }

    private struct AppAppearanceModifier: ViewModifier {
        @AppStorage(AppearancePreference.key) private var preference = AppearancePreference.system

        func body(content: Content) -> some View {
            content.background(WindowAppearance(style: preference.interfaceStyle))
        }
    }

    private struct WindowAppearance: UIViewRepresentable {
        let style: UIUserInterfaceStyle

        func makeUIView(context: Context) -> Anchor { Anchor() }
        func updateUIView(_ view: Anchor, context: Context) { view.style = style }

        final class Anchor: UIView {
            var style = UIUserInterfaceStyle.unspecified {
                didSet { window?.overrideUserInterfaceStyle = style }
            }

            override func didMoveToWindow() {
                super.didMoveToWindow()
                window?.overrideUserInterfaceStyle = style
            }
        }
    }
#endif

/// Görünüm: system, light or dark. Pushed from the iPhone and iPad hub; a Settings tab on Mac.
struct AppearanceSettingsView: View {
    @AppStorage(AppearancePreference.key) private var preference = AppearancePreference.system

    var body: some View {
        List {
            #if os(iOS)
                InkPageTitleRow("settings.appearance.title")
            #endif
            Section {
                InkCard(padded: false) {
                    InkLabeledMenu(
                        "settings.appearance.theme", selection: $preference,
                        options: [
                            InkMenuOption("settings.appearance.system", value: AppearancePreference.system),
                            InkMenuOption("settings.appearance.light", value: AppearancePreference.light),
                            InkMenuOption("settings.appearance.dark", value: AppearancePreference.dark),
                        ], identifier: "menu.settings.appearance"
                    )
                    .frame(minHeight: InkButtonChrome.minimumHeight)
                    .padding(.horizontal, InkSpacing.cardPadding)
                }
                .inkListRow()
                Text("settings.appearance.footnote")
                    .font(.ink.meta)
                    .foregroundStyle(Color.ink.secondaryText)
                    .inkListRow()
            }
        }
        .listStyle(.plain)
        .inkPageNavigationTitle("settings.appearance.title")
        .inkPageScrollColumn()
        .inkPage()
        #if os(macOS)
            .onChange(of: preference) { _, value in value.applyToApp() }
        #endif
    }
}
