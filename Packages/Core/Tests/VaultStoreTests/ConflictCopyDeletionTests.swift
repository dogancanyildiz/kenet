import Foundation
import Testing

@testable import VaultStore

struct ConflictCopyDeletionTests {
    private static let copy = "conflicts/2026-10-02 (conflict 20261002T110533Z).md"

    @Test func deletesOnlyTheNamedCopy() async throws {
        let vault = try StoreVault(sample: true)
        defer { vault.remove() }
        try vault.write(Self.copy, "- 09:00 Kurgusal\n")
        try vault.write("conflicts/2026-10-02 (conflict 20261002T110533Z 2).md", "- 10:00 Kurgusal\n")
        var expected = try vault.allFileBytes()
        expected.removeValue(forKey: Self.copy)
        try await vault.store.deletingConflictCopy(path: Self.copy)
        #expect(try vault.allFileBytes() == expected)
        try vault.check()
    }

    /// The removal runs inside the coordinator's delete boundary; a denial keeps the copy.
    @Test func coordinationDenialKeepsTheCopy() async throws {
        let vault = try StoreVault(sample: true)
        defer { vault.remove() }
        try vault.write(Self.copy, "- 09:00 Kurgusal\n")
        let boundary = DeleteBoundary()
        let denied = VaultStore(vaultRoot: vault.root, index: vault.index, fileCoordination: boundary)
        await #expect(throws: DeleteBoundary.Failure.denied) {
            try await denied.deletingConflictCopy(path: Self.copy)
        }
        #expect(boundary.operation == .delete(vault.root.appendingPathComponent(Self.copy)))
        #expect(try vault.bytes(Self.copy) == Data("- 09:00 Kurgusal\n".utf8))
    }

    @Test func aNewerVaultFormatKeepsTheCopy() async throws {
        let vault = try StoreVault(sample: true)
        defer { vault.remove() }
        try vault.write(Self.copy, "- 09:00 Kurgusal\n")
        try vault.write(".app/vault.json", "{ \"formatVersion\": 999 }\n")
        let store = VaultStore(vaultRoot: vault.root, index: vault.index)
        await #expect(throws: VaultStoreError.readOnlyVault) {
            try await store.deletingConflictCopy(path: Self.copy)
        }
        #expect(try vault.bytes(Self.copy) == Data("- 09:00 Kurgusal\n".utf8))
    }

    /// Anything Diagnostics does not list stays: other files, foreign names, paths that climb out
    /// of the folder, a folder and a link with a copy's name, and a copy that is already gone.
    @Test func rejectsEverythingOutsideTheList() async throws {
        let vault = try StoreVault(sample: true)
        defer { vault.remove() }
        try vault.write("conflicts/Notlar.md", "Kurgusal\n")
        let folder = "conflicts/2026-10-03 (conflict 20261003T110533Z).md"
        try FileManager.default.createDirectory(
            at: vault.root.appendingPathComponent(folder), withIntermediateDirectories: true)
        let link = "conflicts/2026-10-04 (conflict 20261004T110533Z).md"
        try FileManager.default.createSymbolicLink(
            at: vault.root.appendingPathComponent(link),
            withDestinationURL: vault.root.appendingPathComponent(storePath))
        let before = try vault.allFileBytes()
        for path in [
            storePath, "conflicts/Notlar.md", "conflicts/../" + storePath, "conflicts", "", folder, link, Self.copy,
        ] {
            await #expect(throws: VaultStoreError.invalidPath, "\(path)") {
                try await vault.store.deletingConflictCopy(path: path)
            }
        }
        #expect(try vault.allFileBytes() == before)
        #expect(FileManager.default.fileExists(atPath: vault.root.appendingPathComponent(folder).path))
        #expect(
            (try? FileManager.default.destinationOfSymbolicLink(
                atPath: vault.root.appendingPathComponent(link).path)) != nil)
    }
}
