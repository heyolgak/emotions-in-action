import Foundation

/// Pure date helpers shared by the Calendar tab. Monday-first per the design;
/// stateless so the views can compute layouts without holding their own
/// `Calendar` instance.
enum CalendarMath {

    /// 0 = Monday … 6 = Sunday. Used to position the 1st of a month inside its
    /// week row, and to dim weekend columns.
    static func mondayIndex(_ date: Date) -> Int {
        // Sun = 1 in Apple's Gregorian weekday numbering; shift to Mon = 0.
        let weekday = Calendar.current.component(.weekday, from: date)
        return (weekday + 5) % 7
    }

    static func addDays(_ date: Date, _ n: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: n, to: date) ?? date
    }

    /// Midnight on the Monday that opens `date`'s week.
    static func startOfWeekMonday(_ date: Date) -> Date {
        let startOfDay = Calendar.current.startOfDay(for: date)
        return addDays(startOfDay, -mondayIndex(date))
    }

    static func sameDay(_ a: Date, _ b: Date) -> Bool {
        Calendar.current.isDate(a, inSameDayAs: b)
    }

    /// Stable `"YYYY-MM-DD"` key, used to group logs by day for fast lookup.
    static func dateKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// All Monday-anchored weeks covering `[date - monthsBefore, date + monthsAfter]`,
    /// inclusive of the weeks that straddle either boundary.
    static func weeksRange(around date: Date, monthsBefore: Int, monthsAfter: Int) -> [[Date]] {
        let cal = Calendar.current
        let firstOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: date)) ?? date
        guard let startBase = cal.date(byAdding: .month, value: -monthsBefore, to: firstOfMonth),
              let endBase   = cal.date(byAdding: .month, value:  monthsAfter, to: firstOfMonth),
              let monthAfterEnd = cal.date(byAdding: .month, value: 1, to: endBase)
        else { return [] }

        let startMon = startOfWeekMonday(startBase)
        let endMon   = startOfWeekMonday(addDays(monthAfterEnd, -1))
        let limit    = addDays(endMon, 6)

        var weeks: [[Date]] = []
        var cursor = startMon
        while cursor <= limit {
            weeks.append((0..<7).map { addDays(cursor, $0) })
            cursor = addDays(cursor, 7)
        }
        return weeks
    }
}
