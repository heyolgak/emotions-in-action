import SwiftUI

struct CalendarView: View {
    var body: some View {
        ZStack {
            Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
            VStack(spacing: 8) {
                Text("Calendar")
                    .font(.system(size: 34, weight: .regular, design: .serif))
                    .tracking(-0.5)
                    .foregroundStyle(.white)
                Text("Coming soon")
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.24)
                    .foregroundStyle(Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55))
            }
        }
        .navigationBarHidden(true)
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
