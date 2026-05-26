import SwiftUI

/// Year-at-a-glance grid (Screen 2 in the design brief). Vertically scrolls
/// across years; each year section is a 3-column grid of 12 `MonthCard`s.
/// Tapping anywhere on a month card calls `onSelectMonth(monthStart)`;
/// tapping the Today pill calls `onTodayTap`. Not wired from the Calendar
/// tab yet — a later PR adds the mode swap in `NavBar.CalendarTab`.
struct YearView: View {
    let today: Date
    let onSelectMonth: (Date) -> Void
    let onTodayTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let years: [Int]
    private let currentYear: Int

    private static let backgroundColor = Color(red: 26/255, green: 26/255, blue: 26/255)
    private static let hairlineColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.18)
    private static let yearsBefore = 10
    private static let yearsAfter = 10
    private static let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12, alignment: .top),
        count: 3
    )

    init(today: Date = .now,
         onSelectMonth: @escaping (Date) -> Void,
         onTodayTap: @escaping () -> Void)
    {
        self.today = today
        self.onSelectMonth = onSelectMonth
        self.onTodayTap = onTodayTap

        let cy = Calendar.current.component(.year, from: today)
        self.currentYear = cy
        self.years = Array((cy - Self.yearsBefore)...(cy + Self.yearsAfter))
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Self.backgroundColor.ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 24) {
                        ForEach(years, id: \.self) { year in
                            yearSection(year)
                                .id(year)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 140)
                }
                .task {
                    // Wait one runloop so the LazyVStack has realized the
                    // surrounding years before we ask the proxy to scroll.
                    try? await Task.sleep(for: .milliseconds(120))
                    proxy.scrollTo(currentYear, anchor: .top)
                }
            }

            bottomChrome
        }
        .overlay(alignment: .top) { topFade }
        .toolbar(.hidden, for: .navigationBar)
        // Same cap as CalendarView — the 3-column grid math doesn't survive
        // accessibility-5 sizing without overlap.
        .dynamicTypeSize(...(.xxLarge))
    }

    // MARK: - Top chrome (status-bar mask)

    /// Opaque-to-transparent fade pinned to the top of the screen so day
    /// rows from the previous year fade out cleanly behind the status bar
    /// / dynamic island instead of butting up against the time readout.
    private var topFade: some View {
        LinearGradient(
            gradient: Gradient(stops: [
                .init(color: Self.backgroundColor, location: 0),
                .init(color: Self.backgroundColor, location: 0.6),
                .init(color: Self.backgroundColor.opacity(0), location: 1),
            ]),
            startPoint: .top, endPoint: .bottom
        )
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }

    // MARK: - Year section

    private func yearSection(_ year: Int) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(String(year))
                .font(.system(size: 36, weight: .bold))
                .tracking(-1.0)
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)

            Rectangle()
                .fill(Self.hairlineColor)
                .frame(height: 0.5)

            LazyVGrid(columns: Self.columns, spacing: 16) {
                ForEach(1...12, id: \.self) { month in
                    monthCard(year: year, month: month)
                }
            }
        }
    }

    @ViewBuilder
    private func monthCard(year: Int, month: Int) -> some View {
        if let monthStart = Calendar.current.date(from: DateComponents(year: year, month: month, day: 1)) {
            MonthCard(monthStart: monthStart, today: today) {
                onSelectMonth(monthStart)
            }
        }
    }

    // MARK: - Bottom chrome (fade + Today pill)

    private var bottomChrome: some View {
        ZStack(alignment: .bottomLeading) {
            // Softer than CalendarView's fade: YearView has multiple months
            // in the bottom strip and a heavier fade would swallow them. Just
            // enough to keep the Today pill legible against scrolled content.
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Self.backgroundColor.opacity(0), location: 0),
                    .init(color: Self.backgroundColor.opacity(0.5), location: 1),
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 60)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)

            GlassPill(height: 42, horizontalPadding: 18) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                onTodayTap()
            } content: {
                Text("Today")
            }
            .padding(.leading, 16)
            .padding(.bottom, 26)
            .accessibilityLabel("Return to today")
        }
    }
}

#Preview("YearView (dark)") {
    let today = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 25))!
    return YearView(today: today, onSelectMonth: { _ in }, onTodayTap: {})
        .preferredColorScheme(.dark)
}

#Preview("YearView (Dynamic Type XL)") {
    let today = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 25))!
    return YearView(today: today, onSelectMonth: { _ in }, onTodayTap: {})
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
