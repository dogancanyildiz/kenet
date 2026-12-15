import Foundation
import Security

/// A second home for the test team badge that outlives the app: deleting the app clears its
/// UserDefaults, but on iOS its Keychain items stay. ``KeychainTesterBadge`` is the real one;
/// unit tests use a fake.
@MainActor protocol TesterBadgeKeeping: AnyObject {
    var isKept: Bool { get }
    func keep()
}

/// One generic password item whose presence is the badge. Not synchronizable: it stays on this
/// device. A failed read or write (no keychain entitlement on a local build) means no badge here.
@MainActor final class KeychainTesterBadge: TesterBadgeKeeping {
    private let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "com.dogancanyildiz.kenet.support",
        kSecAttrAccount as String: "testerBadge",
        kSecUseDataProtectionKeychain as String: true,
    ]

    var isKept: Bool {
        SecItemCopyMatching(query as CFDictionary, nil) == errSecSuccess
    }

    func keep() {
        guard !isKept else { return }
        var item = query
        item[kSecValueData as String] = Data([1])
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(item as CFDictionary, nil)
    }
}
