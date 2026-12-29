import SwiftUI

extension Transaction {
    /// The change was made by the person marking a goal here: a ring it fills moves once
    /// (``GoalRing``). A load, a sync or another day fills it at rest.
    @Entry var marksGoal = false
}

/// The success band over the top of the page. It takes no room and no touches, so the controls
/// under it keep working while it is up.
private struct SuccessBandOverlay: ViewModifier {
    let success: SuccessFeedback
    var isSheet: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.locale) private var locale

    private var text: String? {
        guard isSheet || success.openSheets == 0 else { return nil }
        return success.moment?.text(locale: locale)
    }

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            ZStack {
                if let text {
                    InfoBand(kind: .success, verbatim: text)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 480)
                        .padding(.horizontal, InkSpacing.margin)
                        // A sheet's grabber stays visible.
                        .padding(.top, isSheet ? 16 : 4)
                        .accessibilityIdentifier("banner.success")
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(reduceMotion ? nil : .default, value: text)
            .allowsHitTesting(false)
        }
    }
}

extension View {
    /// The shell's one host: haptics, the VoiceOver announcement and the band.
    func successFeedback(_ success: SuccessFeedback) -> some View {
        modifier(SuccessFeedbackHost(success: success))
    }

    /// The band inside a sheet, which covers the shell's.
    func successBandInSheet(_ success: SuccessFeedback) -> some View {
        modifier(SuccessBandOverlay(success: success, isSheet: true))
            .onAppear { success.openSheets += 1 }
            .onDisappear { success.openSheets -= 1 }
    }
}

private struct SuccessFeedbackHost: ViewModifier {
    let success: SuccessFeedback
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .modifier(SuccessBandOverlay(success: success, isSheet: false))
            .sensoryFeedback(trigger: success.pulse) { _, pulse in
                pulse.completes ? .success : .impact(weight: .light)
            }
            .onChange(of: success.moment) { _, moment in
                guard let moment else { return }
                // High: the marked row's new value would cut a default one off.
                var text = AttributedString(moment.text(locale: locale))
                text.accessibilitySpeechAnnouncementPriority = .high
                AccessibilityNotification.Announcement(text).post()
            }
    }
}
