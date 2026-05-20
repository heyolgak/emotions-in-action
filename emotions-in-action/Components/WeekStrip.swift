import SwiftUI

/// Horizontal week strip used in the day-detail view: 7 tappable cells, each
/// showing the weekday letter above the day number. The selected day fills
/// with white; weekends dim like in the month grid.
struct WeekStrip: View {
    let selectedDate: Date
    let today: Date
    let onSelect: (Date) -> Void

    private static let weekdayLetters = ["M", "T", "W", "T", "F", "S", "S"]
    private static let weekdayColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55)
    private static let weekendLetterColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.32)
    private static let weekendDayColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.30)

    var body: some View {
        let weekStart = CalendarMath.startOfWeekMonday(selectedDate)
        let days = (0..<7).map { CalendarMath.addDays(weekStart, $0) }

        HStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, day in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onSelect(day)
                } label: {
                    cell(day: day, column: i)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(accessibilityLabel(day: day))
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 10)
    }

    private func cell(day: Date, column: Int) -> some View {
        let isSelected = CalendarMath.sameDay(day, selectedDate)
        let isWeekend = column >= 5

        return VStack(spacing: 6) {
            Text(Self.weekdayLetters[column])
                .font(.system(size: 13, weight: .medium))
                .tracking(0.5)
                .foregroundStyle(isWeekend ? Self.weekendLetterColor : Self.weekdayColor)

            Text("\(Calendar.current.component(.day, from: day))")
                .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(dayTextColor(isSelected: isSelected, isWeekend: isWeekend))
                .frame(width: 34, height: 34)
                .background(Circle().fill(isSelected ? Color.white : .clear))
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private func dayTextColor(isSelected: Bool, isWeekend: Bool) -> Color {
        if isSelected { return .black }
        if isWeekend { return Self.weekendDayColor }
        return .white
    }

    private func accessibilityLabel(day: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        let base = formatter.string(from: day)
        let traits = [
            CalendarMath.sameDay(day, today) ? "today" : nil,
            CalendarMath.sameDay(day, selectedDate) ? "selected" : nil,
        ].compactMap { $0 }
        return traits.isEmpty ? base : "\(base), \(traits.joined(separator: ", "))"
    }
}

#Preview("Week strip (dark)") {
    let selected = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 20))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        WeekStrip(selectedDate: selected, today: selected, onSelect: { _ in })
    }
    .preferredColorScheme(.dark)
}

#Preview("Week strip (Dynamic Type XL)") {
    let selected = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 20))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        WeekStrip(selectedDate: selected, today: selected, onSelect: { _ in })
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
