import Foundation
import Testing
import VaultIndex

@testable import Kenet

@Suite("DiagnosticsSummary")
struct DiagnosticsSummaryTests {
    @Test func exportContainsCountsAndOmitsFileNames() {
        var counts = IndexCounts()
        counts.filesByKind = ["day": 2, "person": 3, "place": 1, "goal": 1, "note": 4]
        counts.events = 5
        counts.tasks = 7
        let summary = DiagnosticsSummary(
            DiagnosticsSummary.makeInput(
                appVersion: "1.0.0", buildNumber: "42", operatingSystem: "iOS 26.0",
                deviceModel: "iPhone", platform: "iOS", vaultKind: .iCloud,
                schemaVersion: 10, counts: counts,
                skippedPaths: [
                    SkippedPath(path: "Kitap.md", reason: .symbolicLink),
                    SkippedPath(path: "notes/Kapali.md", reason: .unreadable),
                ],
                dayCopyCount: 2, conflictVersionCount: 0,
                lastErrorKind: IndexStore.errorKindLabel(
                    for: CocoaError(
                        .fileReadNoPermission,
                        userInfo: [
                            NSFilePathErrorKey: "/Users/demo/Vault/people/Deniz Arıkan.md"
                        ]))))
        #expect(summary.text.contains("App: 1.0.0 (42)"))
        #expect(summary.text.contains("Vault: iCloud"))
        #expect(summary.text.contains("Days (diary/): 2"))
        #expect(summary.text.contains("People: 3"))
        #expect(summary.text.contains("Skipped paths: 1"))
        #expect(summary.text.contains("Unreadable files: 1"))
        #expect(summary.text.contains("Last index error: \(NSCocoaErrorDomain) 257"))
        #expect(!summary.text.contains("Deniz"))
        #expect(!summary.text.contains("2026-10-01"))
        #expect(!summary.text.contains("people/"))
        #expect(!summary.text.contains("İşlem başarısız"))
    }

    @Test func scrubRemovesQuotedSpacedWindowsAndTurkishNames() {
        let cocoa = CocoaError(
            .fileReadNoPermission,
            userInfo: [NSFilePathErrorKey: "/Users/demo/Vault/people/Deniz Arıkan.md"]
        ).localizedDescription
        let cases = [
            cocoa,
            "failed at people/Deniz Ali Arıkan.md",
            #"C:\Users\demo\Kasa Günlük\people\Ece Su.md"#,
            "Folder “Ayşe Yılmaz” missing",
            #"You can’t save the file “Moda Sahili.md”"#,
            "failed at /Users/demo/Vault/people/Ece.md and notes/Su.md",
            "bare Su.md alone",
        ]
        for message in cases {
            let scrubbed = DiagnosticsSummary.scrub(message)
            #expect(!scrubbed.contains("Deniz"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Arıkan"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Ece"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Ayşe"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Yılmaz"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Moda"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Sahili"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("Su.md"), "leaked in \(message) → \(scrubbed)")
            #expect(!scrubbed.contains("/Users/"), "leaked in \(message) → \(scrubbed)")
            #expect(scrubbed.contains("[path]"), "no scrub in \(message) → \(scrubbed)")
        }
    }

    @Test func makeInputKeepsTypedErrorKindNotFreeText() {
        let error = CocoaError(
            .fileReadNoPermission,
            userInfo: [NSFilePathErrorKey: "/tmp/people/Deniz Arıkan.md"])
        let kind = IndexStore.errorKindLabel(for: error)
        let input = DiagnosticsSummary.makeInput(
            appVersion: "1", buildNumber: "1", operatingSystem: "macOS",
            deviceModel: "Mac15,3", platform: "macOS", vaultKind: .local,
            schemaVersion: 1, counts: IndexCounts(), skippedPaths: [],
            dayCopyCount: 0, conflictVersionCount: 0, lastErrorKind: kind)
        let summary = DiagnosticsSummary(input)
        #expect(summary.text.contains("Last index error: \(kind)"))
        #expect(!summary.text.contains("Deniz"))
        #expect(!summary.text.contains(error.localizedDescription))
    }

    /// View factory must take `lastErrorKind`, not free-form `errorText` (Y4).
    @Test func makeSummaryUsesTypedLastErrorKindNotErrorText() {
        let error = CocoaError(
            .fileReadNoPermission,
            userInfo: [NSFilePathErrorKey: "/tmp/people/Deniz Arıkan.md"])
        let kind = IndexStore.errorKindLabel(for: error)
        // Literal free-form line as `errorText` would look after localization (locale-stable).
        let free = "İşlem başarısız: The file “Deniz Arıkan.md” couldn’t be opened"
        let summary = DiagnosticsSummary.makeSummary(
            appVersion: "1", buildNumber: "1", platform: "macOS", vaultKind: .local,
            counts: IndexCounts(), skippedPaths: [], dayCopyCount: 0, conflictVersionCount: 0,
            lastErrorKind: kind, deviceModel: "Mac15,3", operatingSystem: "macOS 26.0")
        #expect(summary.text.contains("Last index error: \(kind)"))
        #expect(!summary.text.contains("İşlem başarısız"))
        #expect(!summary.text.contains("couldn’t"))
        #expect(!summary.text.contains("couldn't"))
        // Contract: wiring `errorText` as the kind leaves free-form words after scrub.
        let wrong = DiagnosticsSummary.makeSummary(
            appVersion: "1", buildNumber: "1", platform: "macOS", vaultKind: .local,
            counts: IndexCounts(), skippedPaths: [], dayCopyCount: 0, conflictVersionCount: 0,
            lastErrorKind: free, deviceModel: "Mac15,3", operatingSystem: "macOS 26.0")
        #expect(wrong.text.contains("İşlem başarısız"))
        #expect(wrong.text.contains("couldn’t") || wrong.text.contains("couldn't"))
    }

    @Test func deviceModelLabelIsHardwareModelOrMac() {
        let model = DiagnosticsSummary.deviceModelLabel()
        #if os(macOS)
            let hardware = model.range(of: #"^[A-Za-z]+[0-9]+,[0-9]+$"#, options: .regularExpression) != nil
            #expect(model == "Mac" || hardware, "unexpected device model: \(model)")
        #else
            let hardware = model.range(of: #"^[A-Za-z]+[0-9]+,[0-9]+$"#, options: .regularExpression) != nil
            #expect(model == "iOS" || hardware, "unexpected device model: \(model)")
        #endif
    }

    /// Red when the bare `.md` pattern is removed from `scrub`.
    @Test func scrubRemovesBareMarkdownFileName() {
        let scrubbed = DiagnosticsSummary.scrub("could not open Su.md")
        #expect(!scrubbed.contains("Su.md"))
        #expect(scrubbed.contains("[path]"))
    }
}
