import Foundation
import Testing

@testable import VaultIndex

/// An unreadable file is skipped; the other readable files still land in the index.
@Test func unreadableFileIsSkippedAndOthersRemainIndexed() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur içerik")
        try write(root, "notes/Kapali.md", "Kapali içerik")
        try write(root, "notes/Diger.md", "Diger içerik")
        let blocked = root.appendingPathComponent("notes/Kapali.md").resolvingSymlinksInPath()
        let index = try VaultIndex(readFile: { url in
            if url.resolvingSymlinksInPath() == blocked {
                throw CocoaError(.fileReadNoPermission)
            }
            return try Data(contentsOf: url)
        })
        let result = try index.rebuild(vaultRoot: root)
        #expect(
            result.skippedPaths == [
                SkippedPath(path: "notes/Kapali.md", reason: .unreadable)
            ])
        let paths = try index.files().map(\.path)
        #expect(paths == ["notes/Diger.md", "notes/Okunur.md"])
    }
}

/// Toggleable read gate: seed with every file readable, then block or vanish one path.
private final class UnreadableGate: @unchecked Sendable {
    var blocked: URL?
    var missing: URL?
    func read(_ url: URL) throws -> Data {
        let resolved = url.resolvingSymlinksInPath()
        if let missing, resolved == missing {
            throw CocoaError(.fileReadNoSuchFile, userInfo: [NSFilePathErrorKey: url.path])
        }
        if let blocked, resolved == blocked {
            throw CocoaError(.fileReadNoPermission)
        }
        return try Data(contentsOf: url)
    }
}

/// Stamp-reader failure on refresh is skipped like a content-read failure (B6).
@Test func refreshSkipsWhenStampReaderFails() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Kapali.md", "Kapali")
        let index = try VaultIndex()
        try index.rebuild(vaultRoot: root)
        #expect(try index.files().count == 2)

        let blocked = root.appendingPathComponent("notes/Kapali.md").resolvingSymlinksInPath()
        let failingReader: @Sendable (URL) throws -> FileStamp = { url in
            if url.resolvingSymlinksInPath() == blocked {
                throw CocoaError(.fileReadNoPermission)
            }
            return try FileStamp(url: url)
        }
        try write(root, "notes/Okunur.md", "Okunur2")
        let result = try FileStamp.$reader.withValue(failingReader) {
            try index.refresh(vaultRoot: root)
        }
        #expect(
            result.skippedPaths.contains {
                $0.path == "notes/Kapali.md" && $0.reason == .unreadable
            })
        #expect(try index.files().map(\.path).contains("notes/Kapali.md"))
        #expect(try index.search("Okunur2").count == 1)
    }
}

/// A file deleted between scan and read is omitted, not listed as unreadable (B9).
@Test func missingFileBetweenScanAndReadIsNotListedUnreadable() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Gecici.md", "Gecici")
        let missing = root.appendingPathComponent("notes/Gecici.md").resolvingSymlinksInPath()
        let index = try VaultIndex(readFile: { url in
            if url.resolvingSymlinksInPath() == missing {
                throw CocoaError(.fileReadNoSuchFile, userInfo: [NSFilePathErrorKey: url.path])
            }
            return try Data(contentsOf: url)
        })
        let result = try index.rebuild(vaultRoot: root)
        #expect(!result.skippedPaths.contains { $0.reason == .unreadable })
        #expect(try index.files().map(\.path) == ["notes/Okunur.md"])
    }
}

/// Same ENOENT skip on the incremental `refresh` path (Y3).
@Test func refreshMissingFileBetweenScanAndReadIsNotListedUnreadable() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Gecici.md", "Gecici")
        let missing = root.appendingPathComponent("notes/Gecici.md").resolvingSymlinksInPath()
        let gate = UnreadableGate()
        let index = try VaultIndex(readFile: gate.read)
        try index.rebuild(vaultRoot: root)
        #expect(try index.files().count == 2)
        gate.missing = missing
        try write(root, "notes/Okunur.md", "Okunur2")
        let result = try index.refresh(vaultRoot: root)
        #expect(!result.skippedPaths.contains { $0.reason == .unreadable })
        #expect(try index.search("Okunur2").count == 1)
        #expect(try index.files().map(\.path).contains("notes/Gecici.md"))
    }
}

/// Write-backed `update(paths:)` must not swallow a read failure (day-copy / persistence path).
@Test func updatePathsThrowsWhenFileIsUnreadable() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Kapali.md", "Kapali")
        let gate = UnreadableGate()
        let index = try VaultIndex(readFile: gate.read)
        try index.rebuild(vaultRoot: root)
        gate.blocked = root.appendingPathComponent("notes/Kapali.md").resolvingSymlinksInPath()
        try write(root, "notes/Kapali.md", "Kapali2")
        #expect(throws: CocoaError.self) {
            try index.update(paths: ["notes/Kapali.md"], vaultRoot: root)
        }
        #expect(try index.search("Kapali").count == 1)
        #expect(try index.search("Kapali2").count == 0)
    }
}

/// Watcher-style `update(…, skippingUnreadable: true)` skips one bad file and indexes the rest (Y2).
@Test func updatePathsSkippingUnreadableKeepsOtherChanges() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Kapali.md", "Kapali")
        try write(root, "notes/Diger.md", "Diger")
        let gate = UnreadableGate()
        let index = try VaultIndex(readFile: gate.read)
        try index.rebuild(vaultRoot: root)
        gate.blocked = root.appendingPathComponent("notes/Kapali.md").resolvingSymlinksInPath()
        try write(root, "notes/Okunur.md", "Okunur2")
        try write(root, "notes/Kapali.md", "Kapali2")
        try write(root, "notes/Diger.md", "Diger2")
        let result = try index.update(
            paths: ["notes"], vaultRoot: root, skippingUnreadable: true)
        #expect(
            result.skippedPaths.contains {
                $0.path == "notes/Kapali.md" && $0.reason == .unreadable
            })
        #expect(try index.search("Okunur2").count == 1)
        #expect(try index.search("Diger2").count == 1)
        #expect(try index.search("Kapali2").count == 0)
    }
}

/// Refresh also skips one unreadable file instead of aborting the whole update.
@Test func refreshSkipsUnreadableFileAndKeepsOthers() throws {
    try withVault { root in
        try write(root, "notes/Okunur.md", "Okunur")
        try write(root, "notes/Kapali.md", "Kapali")
        try write(root, "notes/Diger.md", "Diger")
        let gate = UnreadableGate()
        let index = try VaultIndex(readFile: gate.read)
        try index.rebuild(vaultRoot: root)
        #expect(try index.files().count == 3)

        gate.blocked = root.appendingPathComponent("notes/Kapali.md").resolvingSymlinksInPath()
        try write(root, "notes/Okunur.md", "Okunur2")
        try write(root, "notes/Kapali.md", "Kapali2")
        try write(root, "notes/Diger.md", "Diger2")
        let result = try index.refresh(vaultRoot: root)
        #expect(
            result.skippedPaths.contains {
                $0.path == "notes/Kapali.md" && $0.reason == .unreadable
            })
        let paths = try index.files().map(\.path)
        #expect(paths.contains("notes/Okunur.md"))
        #expect(paths.contains("notes/Diger.md"))
        #expect(paths.contains("notes/Kapali.md"))
        #expect(try index.refresh(vaultRoot: root).addedPaths.isEmpty)
    }
}

@Test func symbolicFilesAndDirectoriesAreReportedWithoutFollowing() throws {
    try withVault { root in
        try write(root, "notes/Su.md", "Su")
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("Kitap.md"),
            withDestinationURL: root.appendingPathComponent("notes/Su.md"))
        try FileManager.default.createSymbolicLink(
            at: root.appendingPathComponent("people"),
            withDestinationURL: root.appendingPathComponent("notes"))
        let index = try VaultIndex()
        let result = try index.rebuild(vaultRoot: root)
        #expect(
            result.skippedPaths == [
                SkippedPath(path: "Kitap.md", reason: .symbolicLink),
                SkippedPath(path: "people", reason: .symbolicLink),
            ])
        #expect(try index.files().map(\.path) == ["notes/Su.md"])
        #expect(try index.search("Su").count == 1)
    }
}

@Test func duplicateNormalizedPathsKeepFirstPhysicalByteSpelling() throws {
    try withVault { root in
        let composed = "Çınaraltı Kafe.md"
        let decomposed = composed.decomposedStringWithCanonicalMapping
        let nfcURL = root.appendingPathComponent(composed)
        let nfdURL = root.appendingPathComponent(decomposed)
        try Data("Kitap".utf8).write(to: nfcURL)
        try Data("Su".utf8).write(to: nfdURL)
        let physical = try FileManager.default.contentsOfDirectory(atPath: root.path)
        if physical.count == 2 {
            try write(root, "Spor.md", "Spor")
            let index = try VaultIndex()
            let result = try index.rebuild(vaultRoot: root)
            #expect(result.skippedPaths.count == 1)
            #expect(Array(result.skippedPaths[0].path.utf8) == Array(composed.utf8))
            #expect(result.skippedPaths[0].reason == .duplicateNormalizedPath)
            #expect(try index.files().count == 2)
            #expect(try index.search("Su").count == 1)
            #expect(try index.search("Kitap").isEmpty)
        }
        // Canonically insensitive filesystems cannot store both spellings; verify the scanner's
        // selection with explicit physical spellings too, without relying on filesystem equality.
        let candidates = [
            ScannedFile(url: nfcURL, path: composed, physicalPath: composed),
            ScannedFile(url: nfdURL, path: composed, physicalPath: decomposed),
            ScannedFile(url: root.appendingPathComponent("Spor.md"), path: "Spor.md", physicalPath: "Spor.md"),
        ]
        for ordered in [candidates, Array(candidates.reversed())] {
            var skipped: [SkippedPath] = []
            let files = VaultScanner.deduplicate(ordered, skipped: &skipped)
            #expect(files.count == 2)
            #expect(Array(files.first { $0.path == composed }!.physicalPath.utf8) == Array(decomposed.utf8))
            #expect(skipped.count == 1 && skipped[0].reason == .duplicateNormalizedPath)
            #expect(Array(skipped[0].path.utf8) == Array(composed.utf8))
        }
    }
}
