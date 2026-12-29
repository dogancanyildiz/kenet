import Foundation

/// Info / warning / error / success band kind.
enum InfoBandKind: String, CaseIterable, Sendable {
    case info
    case warning
    case error
    /// A success moment (``SuccessMoment``).
    case success

    var markSystemImage: String {
        switch self {
        case .info: "info.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .error: "xmark.octagon.fill"
        case .success: "checkmark.circle.fill"
        }
    }
}
