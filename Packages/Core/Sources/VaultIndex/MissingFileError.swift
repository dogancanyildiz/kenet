import Foundation

#if canImport(Darwin)
    import Darwin
#endif

/// Whether a read failed because the file vanished between scan and open (not "unreadable").
func isMissingFileError(_ error: Error) -> Bool {
    let ns = error as NSError
    if ns.domain == NSCocoaErrorDomain,
        ns.code == NSFileReadNoSuchFileError || ns.code == NSFileNoSuchFileError
    {
        return true
    }
    #if canImport(Darwin)
        if ns.domain == NSPOSIXErrorDomain && ns.code == Int(ENOENT) { return true }
    #endif
    if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? Error {
        return isMissingFileError(underlying)
    }
    return false
}
