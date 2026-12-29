import SwiftUI

extension Transaction {
    /// The person's own mark completes a goal here: the ring it fills moves once (``GoalRing``).
    /// A load, a sync, another day or a lowered amount redraws it at rest.
    @Entry var completesGoal = false
}

/// The success capsule over the start of the page's top row: as wide as its text, over the day
/// ring and the date, clear of the row's icons at the end. A tap closes it.
private struct SuccessBandOverlay: ViewModifier {
    let success: SuccessFeedback
    /// The page or sheet draws the capsule itself, under its own back or close button.
    var isLocal: Bool
    var rowHeight: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.locale) private var locale
    /// The day ring under it, whole.
    @ScaledMetric(relativeTo: .body) private var ringSide = InkSize.dayRing
    /// A top row's icon chip, as ``InkHeaderAction`` draws it.
    @ScaledMetric(relativeTo: .body) private var chipSide = InkHeaderActionChrome.chipDiameter

    private var moment: SuccessMoment? { isLocal || success.localHosts == 0 ? success.moment : nil }
    /// A split shell starts with its sidebar, so its capsule stands in the middle instead.
    private var isCompact: Bool { sizeClass == .compact }
    /// The most icons a top row has. Accessibility sizes use the whole row: the capsule wraps there.
    private var iconRoom: CGFloat {
        guard isCompact, !typeSize.isAccessibilitySize else { return 0 }
        return CGFloat(InkHeaderActionChrome.maximumCount)
            * (max(TapTarget.minimumLength, chipSide) + InkHeaderActionChrome.spacing)
    }

    func body(content: Content) -> some View {
        content.overlay(alignment: isCompact ? .topLeading : .top) {
            ZStack {
                if let moment {
                    capsule(moment)
                        .padding(.leading, InkSpacing.margin)
                        .padding(.trailing, InkSpacing.margin + iconRoom)
                        // Accessibility sizes start the day ring higher.
                        .padding(.top, (typeSize.isAccessibilitySize ? 2 : 10) + rowHeight)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(reduceMotion ? nil : .default, value: moment)
        }
    }

    private func capsule(_ moment: SuccessMoment) -> some View {
        let shape = RoundedRectangle(cornerRadius: InkCorner.card, style: .continuous)
        return Button {
            success.hide()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: moment.systemImage)
                    .foregroundStyle(Color.ink.accent)
                    .accessibilityHidden(true)
                Text(moment.styledText(locale: locale))
                    .foregroundStyle(Color.ink.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(.ink.meta)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minHeight: typeSize.isAccessibilitySize ? TapTarget.minimumLength : ringSide + 6)
            .background(Color.ink.surface, in: shape)
            .overlay { shape.stroke(Color.ink.rule, lineWidth: InkStroke.rule) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("Kapat"))
        .accessibilityIdentifier("banner.success")
    }
}

extension View {
    /// The shell's one host: haptics, the VoiceOver announcement and the capsule.
    func successFeedback(_ success: SuccessFeedback) -> some View {
        modifier(SuccessFeedbackHost(success: success))
    }

    /// The capsule on a sheet or a pushed page, under its close or back button; the shell's own
    /// stays away meanwhile.
    /// `below` is the height of a back row the page draws itself.
    func successBand(_ success: SuccessFeedback, below row: CGFloat = 0) -> some View {
        modifier(SuccessBandOverlay(success: success, isLocal: true, rowHeight: row))
            .onAppear { success.localHosts += 1 }
            .onDisappear { success.localHosts -= 1 }
    }
}

// shortcut: one capsule per vault, so two Mac windows of it both show it; give each window its own when that matters.
private struct SuccessFeedbackHost: ViewModifier {
    let success: SuccessFeedback
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .modifier(SuccessBandOverlay(success: success, isLocal: false))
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
