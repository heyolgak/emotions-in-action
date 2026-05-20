import SwiftUI

/// Inline month label rendered above the week row that contains the 1st of
/// the month. Sits left-aligned in that day's column (matching iOS Calendar)
/// rather than spanning the full row.
struct MonthDivider: View {
    let firstOfMonth: Date

    private static let monthAbbreviations = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ]

    var body: some View {
        let column = CalendarMath.mondayIndex(firstOfMonth)
        let month = Calendar.current.component(.month, from: firstOfMonth)
        let abbr = Self.monthAbbreviations[max(0, min(11, month - 1))]

        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                Group {
                    if i == column {
                        Text(abbr)
                            .font(.system(size: 24, weight: .bold))
                            .tracking(-0.6)
                            .foregroundStyle(.white)
                            .padding(.leading, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Color.clear
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(minHeight: 56, alignment: .center)
        .padding(.horizontal, 12)
        .padding(.top, 24)
        .padding(.bottom, 4)
    }
}

#Preview("Month divider (dark)") {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        VStack(spacing: 0) {
            MonthDivider(firstOfMonth: Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 1))!)
            MonthDivider(firstOfMonth: Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 1))!)
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Month divider (Dynamic Type XL)") {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        MonthDivider(firstOfMonth: Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 1))!)
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
