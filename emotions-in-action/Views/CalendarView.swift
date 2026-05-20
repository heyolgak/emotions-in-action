import SwiftUI

/// Calendar tab entry. Hosts the navigation chrome and the month grid;
/// future PRs will add day-detail navigation here.
struct CalendarView: View {
    var body: some View {
        CalendarMonthView()
    }
}

#Preview("Default (dark)") {
    NavigationStack { CalendarView() }
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    NavigationStack { CalendarView() }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
