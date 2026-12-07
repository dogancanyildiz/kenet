import Foundation
import VaultFormat

/// Vault dates use the Gregorian calendar in the user's current time zone.
enum LocalDay {
    /// "Now" for every `today`/`clock` default: `Date()`, except in a DEBUG UI test that froze the
    /// clock (`KENET_UITEST_CLOCK`, with `KENET_UITEST_VAULT`), so every screen of the screen tour
    /// agrees on the day. Release builds always return `Date()`.
    static func currentInstant() -> Date {
        #if DEBUG
            if let frozen = processFrozenInstant { return frozen }
        #endif
        return Date()
    }

    #if DEBUG
        private static let processFrozenInstant: Date? = {
            let environment = ProcessInfo.processInfo.environment
            let hasVault =
                !(environment["KENET_UITEST_VAULT"] ?? "").isEmpty
                || ProcessInfo.processInfo.arguments.contains { $0.hasPrefix("KENET_UITEST_VAULT=") }
            guard hasVault, let value = environment["KENET_UITEST_CLOCK"] else { return nil }
            return fixedTime(value, calendar: .current, now: Date())
        }()
    #endif

    /// `HH:mm` on the day of `now`, or `YYYY-MM-DDTHH:mm` on that day; nil for anything else.
    static func fixedTime(_ value: String, calendar: Calendar, now: Date) -> Date? {
        var day = now
        var time = Substring(value)
        if let separator = value.firstIndex(of: "T") {
            let dateParts = value[..<separator].split(separator: "-", omittingEmptySubsequences: false)
            guard dateParts.count == 3, dateParts[0].count == 4, dateParts[1].count == 2, dateParts[2].count == 2,
                let year = Int(dateParts[0]), let month = Int(dateParts[1]), let dayOfMonth = Int(dateParts[2]),
                let parsed = calendar.date(from: DateComponents(year: year, month: month, day: dayOfMonth)),
                calendar.dateComponents([.year, .month, .day], from: parsed)
                    == DateComponents(year: year, month: month, day: dayOfMonth)
            else { return nil }
            day = parsed
            time = value[value.index(after: separator)...]
        }
        let parts = time.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2, let hour = Int(parts[0]), let minute = Int(parts[1]),
            (0..<24).contains(hour), (0..<60).contains(minute)
        else { return nil }
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
    }

    static func today(at instant: Date = currentInstant(), timeZone: TimeZone = .current) -> CalendarDate {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.year, .month, .day], from: instant)
        return CalendarDate(year: components.year!, month: components.month!, day: components.day!)!
    }

    static func clock(at instant: Date = currentInstant(), timeZone: TimeZone = .current) -> LineClock {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.hour, .minute], from: instant)
        return try! LineClock(hour: components.hour!, minute: components.minute!)
    }

    static func instant(for day: CalendarDate, time: EventTime? = nil, timeZone: TimeZone = .current) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar.date(
            from: DateComponents(
                year: day.year, month: day.month, day: day.day, hour: time?.hour ?? 12,
                minute: time?.minute ?? 0))!
    }
}
