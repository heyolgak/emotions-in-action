import SwiftUI

/// Compact single-month grid used by `YearView`. Tapping anywhere on the
/// card calls `onTap`; individual day cells are not interactive. Mirrors
/// `CalendarDayCell`'s today treatment (white circle, black text) at a
/// smaller scale, with no log indicators in this iteration.
struct MonthCard: View {
    let monthStart: Date
    let today: Date
    let onTap: () -> Void

    private static let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    private static let rowHeight: CGFloat = 22
    private static let circleSize: CGFloat = 20

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                Text(monthName)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.leading, 4)

                LazyVGrid(columns: Self.columns, spacing: 4) {
                    ForEach(0..<42, id: \.self) { i in
                        cell(at: i)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private func cell(at index: Int) -> some View {
        if let day = dayNumber(at: index), let cellDate = cellDate(dayNumber: day) {
            let isToday = CalendarMath.sameDay(cellDate, today)
            Text("\(day)")
                .font(.system(size: 13, weight: isToday ? .semibold : .regular))
                .foregroundStyle(isToday ? .black : .white)
                .frame(width: Self.circleSize, height: Self.circleSize)
                .background(Circle().fill(isToday ? Color.white : .clear))
                .frame(maxWidth: .infinity, minHeight: Self.rowHeight)
        } else {
            Color.clear.frame(height: Self.rowHeight)
        }
    }

    private var leadingBlanks: Int {
        CalendarMath.mondayIndex(monthStart)
    }

    private var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: monthStart)?.count ?? 0
    }

    private func dayNumber(at index: Int) -> Int? {
        let day = index - leadingBlanks + 1
        guard day >= 1, day <= daysInMonth else { return nil }
        return day
    }

    private func cellDate(dayNumber: Int) -> Date? {
        Calendar.current.date(byAdding: .day, value: dayNumber - 1, to: monthStart)
    }

    private var monthName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return formatter.string(from: monthStart)
    }

    private var accessibilityLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return "\(formatter.string(from: monthStart)), opens month view"
    }
}

#Preview("Month cards (dark)") {
    let cal = Calendar.current
    let today = cal.date(from: DateComponents(year: 2026, month: 5, day: 25))!
    let jan = cal.date(from: DateComponents(year: 2026, month: 1, day: 1))!
    let may = cal.date(from: DateComponents(year: 2026, month: 5, day: 1))!
    let dec = cal.date(from: DateComponents(year: 2026, month: 12, day: 1))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        HStack(alignment: .top, spacing: 12) {
            MonthCard(monthStart: jan, today: today, onTap: {})
            MonthCard(monthStart: may, today: today, onTap: {})
            MonthCard(monthStart: dec, today: today, onTap: {})
        }
        .padding(.horizontal, 16)
    }
    .preferredColorScheme(.dark)
}

#Preview("Month card (Dynamic Type XL)") {
    let cal = Calendar.current
    let today = cal.date(from: DateComponents(year: 2026, month: 5, day: 25))!
    let may = cal.date(from: DateComponents(year: 2026, month: 5, day: 1))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        MonthCard(monthStart: may, today: today, onTap: {})
            .padding(.horizontal, 16)
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
