import SwiftUI

/// One day in the calendar grid. Renders just the day-number circle for now;
/// log indicators land in a later PR. Today fills with white + black text,
/// weekend columns dim to keep weekday focus, all other cells are plain white.
struct CalendarDayCell: View {
    let date: Date
    let today: Date
    var logs: [LoggedEmotion] = []

    private var isToday: Bool { CalendarMath.sameDay(date, today) }
    private var isWeekend: Bool { CalendarMath.mondayIndex(date) >= 5 }

    var body: some View {
        VStack(spacing: 5) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 22, weight: isToday ? .semibold : .regular))
                .foregroundStyle(textColor)
                .frame(width: 34, height: 34)
                .background(Circle().fill(isToday ? Color.white : .clear))

            LogIndicator(logs: logs)
        }
        .padding(.top, 10)
        .frame(maxWidth: .infinity, minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        let dateString = formatter.string(from: date)
        let todayPrefix = isToday ? "Today, " : ""
        let logSuffix: String
        switch logs.count {
        case 0: logSuffix = ""
        case 1: logSuffix = ", 1 emotion logged"
        default: logSuffix = ", \(logs.count) emotions logged"
        }
        return "\(todayPrefix)\(dateString)\(logSuffix)"
    }

    private var textColor: Color {
        if isToday { return .black }
        if isWeekend {
            return Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.30)
        }
        return .white
    }
}

#Preview("Day cells (dark)") {
    let today = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 13))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        HStack(spacing: 0) {
            ForEach(11..<18, id: \.self) { day in
                let d = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: day))!
                CalendarDayCell(date: d, today: today)
            }
        }
        .padding(.horizontal, 12)
    }
    .preferredColorScheme(.dark)
}

#Preview("Day cells (Dynamic Type XL)") {
    let today = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 13))!
    return ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        HStack(spacing: 0) {
            ForEach(11..<18, id: \.self) { day in
                let d = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: day))!
                CalendarDayCell(date: d, today: today)
            }
        }
        .padding(.horizontal, 12)
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
