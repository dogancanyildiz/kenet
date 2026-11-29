import Foundation
import VaultIndex

/// Plain-text diagnostics export. Carries no vault paths, person names, or place names.
struct DiagnosticsSummary: Sendable {
    enum VaultKindLabel: String, Sendable {
        case iCloud = "iCloud"
        case local = "local"
        case folder = "folder"
    }

    struct Input: Sendable {
        var appVersion: String
        var buildNumber: String
        var operatingSystem: String
        var deviceModel: String
        var platform: String
        var vaultKind: VaultKindLabel
        var schemaVersion: Int
        var counts: IndexCounts
        var skippedCount: Int
        var unreadableCount: Int
        var dayCopyCount: Int
        var conflictVersionCount: Int
        var lastErrorKind: String?
    }

    let text: String

    init(_ input: Input) {
        var lines: [String] = []
        lines.append("Kenet diagnostics")
        lines.append("App: \(input.appVersion) (\(input.buildNumber))")
        lines.append("OS: \(input.operatingSystem)")
        lines.append("Device: \(input.deviceModel)")
        lines.append("Platform: \(input.platform)")
        lines.append("Vault: \(input.vaultKind.rawValue)")
        lines.append("Index schema: \(input.schemaVersion)")
        lines.append("Files: \(input.counts.files)")
        lines.append("Days (diary/): \(input.counts.filesByKind["day", default: 0])")
        lines.append("People: \(input.counts.filesByKind["person", default: 0])")
        lines.append("Places: \(input.counts.filesByKind["place", default: 0])")
        lines.append("Goals: \(input.counts.filesByKind["goal", default: 0])")
        lines.append("Notes: \(input.counts.filesByKind["note", default: 0])")
        lines.append("Events: \(input.counts.events)")
        lines.append("Tasks: \(input.counts.tasks)")
        lines.append("Entities: \(input.counts.entities)")
        lines.append("Links: \(input.counts.links)")
        lines.append("Unresolved links: \(input.counts.unresolvedLinks)")
        lines.append("Skipped paths: \(input.skippedCount)")
        lines.append("Unreadable files: \(input.unreadableCount)")
        lines.append("Day copies: \(input.dayCopyCount)")
        lines.append("Conflict versions: \(input.conflictVersionCount)")
        if let kind = input.lastErrorKind, !kind.isEmpty {
            lines.append("Last index error: \(Self.scrub(kind))")
        } else {
            lines.append("Last index error: none")
        }
        text = lines.joined(separator: "\n")
    }

    /// Builds export input from store-facing facts. Keeps free-form error text out of the summary.
    static func makeInput(
        appVersion: String,
        buildNumber: String,
        operatingSystem: String,
        deviceModel: String,
        platform: String,
        vaultKind: VaultKindLabel,
        schemaVersion: Int,
        counts: IndexCounts,
        skippedPaths: [SkippedPath],
        dayCopyCount: Int,
        conflictVersionCount: Int,
        lastErrorKind: String?
    ) -> Input {
        let unreadable = skippedPaths.filter { $0.reason == .unreadable }.count
        let skipped = skippedPaths.count - unreadable
        return Input(
            appVersion: appVersion, buildNumber: buildNumber, operatingSystem: operatingSystem,
            deviceModel: deviceModel, platform: platform, vaultKind: vaultKind,
            schemaVersion: schemaVersion, counts: counts, skippedCount: skipped,
            unreadableCount: unreadable, dayCopyCount: dayCopyCount,
            conflictVersionCount: conflictVersionCount, lastErrorKind: lastErrorKind)
    }

    /// Pure factory for the share text: takes typed `lastErrorKind`, never free-form `errorText`.
    static func makeSummary(
        appVersion: String,
        buildNumber: String,
        platform: String,
        vaultKind: VaultLocation.Kind,
        counts: IndexCounts,
        skippedPaths: [SkippedPath],
        dayCopyCount: Int,
        conflictVersionCount: Int,
        lastErrorKind: String?,
        deviceModel: String = deviceModelLabel(),
        operatingSystem: String = ProcessInfo.processInfo.operatingSystemVersionString,
        schemaVersion: Int = IndexSchema.version
    ) -> DiagnosticsSummary {
        DiagnosticsSummary(
            makeInput(
                appVersion: appVersion, buildNumber: buildNumber, operatingSystem: operatingSystem,
                deviceModel: deviceModel, platform: platform, vaultKind: Self.vaultKind(from: vaultKind),
                schemaVersion: schemaVersion, counts: counts, skippedPaths: skippedPaths,
                dayCopyCount: dayCopyCount, conflictVersionCount: conflictVersionCount,
                lastErrorKind: lastErrorKind))
    }

    /// Strips path-like and quoted fragments so an error string never leaks a vault file name.
    static func scrub(_ message: String) -> String {
        var result = message
        // ICU (NSRegularExpression): use real curly-quote code points, not `\u{…}` Swift escapes.
        let patterns = [
            // Quoted spans first (curly and straight), so Cocoa “Name.md” never leaks.
            "[\u{201C}][^\u{201D}]*[\u{201D}]",
            "\"[^\"]*\"",
            "'[^']*'",
            // Windows paths, including spaces in folder or file names.
            #"[A-Za-z]:\\[^\n]*"#,
            // Absolute Unix paths; path components may contain spaces. Not mid-token (`people/…`).
            #"(?<![A-Za-z0-9])(?:/[^\s:]+(?:\s+[^\s:/\\]+)*)+"#,
            // Vault-relative Markdown paths; spaces allowed between folder and stem.
            #"\b(?:diary|people|places|goals|notes|projects|conflicts)/[^\n]*?\.md\b"#,
            // Bare Markdown file names.
            #"\b[^\s/]+\.md\b"#,
        ]
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(result.startIndex..<result.endIndex, in: result)
            result = regex.stringByReplacingMatches(in: result, range: range, withTemplate: "[path]")
        }
        return result
    }

    /// Maps a stored vault kind into an export label.
    static func vaultKind(from kind: VaultLocation.Kind) -> VaultKindLabel {
        switch kind {
        case .icloud: .iCloud
        case .local: .local
        case .selected: .folder
        }
    }

    /// Hardware model for the Device line. Never the computer's localized host name.
    static func deviceModelLabel() -> String {
        #if os(macOS)
            return hardwareModel("hw.model") ?? "Mac"
        #else
            // `UIDevice` is main-actor isolated; the sysctl code ("iPhone17,1") needs no actor.
            #if targetEnvironment(simulator)
                if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"],
                    !simulated.isEmpty
                {
                    return simulated
                }
            #endif
            return hardwareModel("hw.machine") ?? "iOS"
        #endif
    }

    private static func hardwareModel(_ name: String) -> String? {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        guard size > 0 else { return nil }
        var machine = [CChar](repeating: 0, count: Int(size))
        guard sysctlbyname(name, &machine, &size, nil, 0) == 0 else { return nil }
        let bytes = machine.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
        return String(decoding: bytes, as: UTF8.self)
    }
}
