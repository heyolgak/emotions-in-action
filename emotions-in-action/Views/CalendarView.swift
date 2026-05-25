import SwiftUI
import SwiftData

/// Scrolling Monday-first month grid (Screen 3). Days are non-tappable in
/// this iteration; log dots and date detail come in later PRs.
///
/// Layout follows the design's absolute-positioned chrome: a fixed black
/// mask covers the top 196pt of the screen with the year pill, large month
/// title, and weekday header. The scroller sits behind the mask via
/// `.ignoresSafeArea(edges: .top)`, so weeks fade out cleanly as they
/// scroll under the chrome.
struct CalendarView: View {
    let today: Date
    let initialScrollDate: Date?
    let onYearTap: (() -> Void)?

    @State private var visibleMonthIndex: Int
    @State private var visibleYear: Int
    @State private var scrollAnchorID: String?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \LoggedEmotion.date) private var allLogs: [LoggedEmotion]

    private var logsByDate: [String: [LoggedEmotion]] {
        Dictionary(grouping: allLogs) { CalendarMath.dateKey($0.date) }
    }

    private let weeks: [[Date]]
    private let todayWeekID: String
    private let initialAnchorID: String
    private static let monthsBefore = 4
    private static let monthsAfter = 4
    private static let weekHeight: CGFloat = 72
    // Chrome is a solid opaque band (no gradient) — matches iOS Calendar's
    // chrome behavior. A hairline sits just below the weekday header in the
    // same color as the inter-week separators.
    private static let chromeHeight: CGFloat = 210
    private static let topInset: CGFloat = chromeHeight
    private static let bottomInset: CGFloat = 60

    private static let monthNames = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December",
    ]
    private static let weekdayLetters = ["M", "T", "W", "T", "F", "S", "S"]

    private static let backgroundColor = Color(red: 26/255, green: 26/255, blue: 26/255)
    private static let weekdayColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55)
    private static let weekendLetterColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.32)
    private static let hairlineColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.18)

    init(today: Date = .now, initialScrollDate: Date? = nil, onYearTap: (() -> Void)? = nil) {
        self.today = today
        self.initialScrollDate = initialScrollDate
        self.onYearTap = onYearTap

        let cal = Calendar.current
        let scrollTarget = initialScrollDate ?? today

        // Widen the rendered window so both today and the scroll target sit
        // within it — needed when YearView jumps the user to a month outside
        // the default ±4-month range around today.
        let monthGap = cal.dateComponents([.month], from: today, to: scrollTarget).month ?? 0
        let monthsBefore = Self.monthsBefore + max(0, -monthGap)
        let monthsAfter  = Self.monthsAfter  + max(0,  monthGap)

        let weeks = CalendarMath.weeksRange(
            around: today,
            monthsBefore: monthsBefore,
            monthsAfter: monthsAfter
        )
        self.weeks = weeks

        let todayWeek = weeks.first { row in
            row.contains { CalendarMath.sameDay($0, today) }
        } ?? weeks.first ?? []
        self.todayWeekID = CalendarMath.dateKey(todayWeek.first ?? today)

        let anchorWeek: [Date]
        if let initialScrollDate {
            anchorWeek = weeks.first { row in
                row.contains { CalendarMath.sameDay($0, initialScrollDate) }
            } ?? todayWeek
        } else {
            anchorWeek = todayWeek
        }
        let anchorID = CalendarMath.dateKey(anchorWeek.first ?? today)
        self.initialAnchorID = anchorID
        self._scrollAnchorID = State(initialValue: anchorID)

        let anchorThursday = anchorWeek.count > 3 ? anchorWeek[3] : (anchorWeek.first ?? today)
        self._visibleMonthIndex = State(initialValue: cal.component(.month, from: anchorThursday) - 1)
        self._visibleYear = State(initialValue: cal.component(.year, from: anchorThursday))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Self.backgroundColor.ignoresSafeArea()

            ScrollViewReader { proxy in
                scroller
                    .ignoresSafeArea(edges: .top)
                    .task {
                        // Wait one runloop so the VStack has measured all
                        // weeks before we ask the proxy to scroll to today.
                        try? await Task.sleep(for: .milliseconds(80))
                        proxy.scrollTo(initialAnchorID, anchor: UnitPoint(x: 0.5, y: 0.4))
                    }
                    .overlay(alignment: .bottom) {
                        bottomChromeContent(proxy: proxy)
                    }
            }

            topChromeContent
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
        }
        .toolbar(.hidden, for: .navigationBar)
        // Calendar chrome uses absolute positioning that can't scale
        // arbitrarily without overlap — same pattern as the other tabs.
        .dynamicTypeSize(...(.xxLarge))
        .navigationDestination(for: Date.self) { date in
            DayView(initialDate: date, today: today)
        }
    }

    // MARK: - Scroller

    private var scroller: some View {
        ScrollView(showsIndicators: false) {
            // Regular VStack (not Lazy): proxy.scrollTo needs every row laid
            // out so it can compute the offset to today. The full range is
            // ~45 weeks — cheap to render eagerly.
            VStack(spacing: 0) {
                Color.clear.frame(height: Self.topInset)
                ForEach(Array(weeks.enumerated()), id: \.offset) { _, days in
                    weekBlock(days)
                        .id(weekID(days))
                }
                Color.clear.frame(height: Self.bottomInset)
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $scrollAnchorID, anchor: .center)
        .onChange(of: scrollAnchorID) { _, newID in
            updateVisibleMonth(from: newID)
        }
    }

    private func weekBlock(_ days: [Date]) -> some View {
        VStack(spacing: 0) {
            if let firstDay = firstOfMonth(in: days) {
                MonthDivider(firstOfMonth: firstDay)
            }
            weekRow(days)
        }
    }

    private func weekRow(_ days: [Date]) -> some View {
        let byDate = logsByDate
        return ZStack(alignment: .top) {
            Rectangle()
                .fill(Self.hairlineColor)
                .frame(height: 0.5)
                .padding(.horizontal, 12)

            HStack(spacing: 0) {
                ForEach(days, id: \.timeIntervalSince1970) { d in
                    NavigationLink(value: d) {
                        CalendarDayCell(
                            date: d,
                            today: today,
                            logs: byDate[CalendarMath.dateKey(d)] ?? []
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
        }
        .frame(minHeight: 72)
    }

    // MARK: - Top chrome

    private var topChromeContent: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                Self.backgroundColor
                    .frame(height: Self.chromeHeight)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 0) {
                    Color.clear.frame(height: 68)

                    GlassPill(height: 40, horizontalPadding: 14, action: onYearTap) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                        Text(String(visibleYear))
                    }
                    .padding(.leading, 16)

                    Color.clear.frame(height: 22)  // 68 + 40 + 22 = 130

                    Text(Self.monthNames[visibleMonthIndex])
                        .font(.system(size: 36, weight: .bold))
                        .tracking(-1.0)
                        .foregroundStyle(.white)
                        .padding(.leading, 20)
                        .accessibilityAddTraits(.isHeader)

                    Spacer(minLength: 0)

                    weekdayHeader

                    Rectangle()
                        .fill(Self.hairlineColor)
                        .frame(height: 0.5)
                        .padding(.horizontal, 12)
                }
                .frame(height: Self.chromeHeight)
            }

            Spacer(minLength: 0)
        }
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                Text(Self.weekdayLetters[i])
                    .font(.system(size: 13, weight: .medium))
                    .tracking(0.5)
                    .foregroundStyle(i >= 5 ? Self.weekendLetterColor : Self.weekdayColor)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
        .accessibilityHidden(true)
    }

    // MARK: - Bottom chrome (fade + Today pill)

    private func bottomChromeContent(proxy: ScrollViewProxy) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Self.backgroundColor.opacity(0), location: 0),
                    .init(color: Self.backgroundColor.opacity(0.85), location: 0.7),
                    .init(color: Self.backgroundColor, location: 1),
                ]),
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 120)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)

            GlassPill(height: 42, horizontalPadding: 18) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                scrollToToday(proxy: proxy, animated: true)
            } content: {
                Text("Today")
            }
            .padding(.leading, 16)
            .padding(.bottom, 26)
            .accessibilityLabel("Scroll to today")
        }
    }

    // MARK: - Helpers

    private func weekID(_ week: [Date]) -> String {
        CalendarMath.dateKey(week.first ?? today)
    }

    private func firstOfMonth(in week: [Date]) -> Date? {
        week.first { Calendar.current.component(.day, from: $0) == 1 }
    }

    private func scrollToToday(proxy: ScrollViewProxy, animated: Bool) {
        let anchor = UnitPoint(x: 0.5, y: 0.4)
        if animated, !reduceMotion {
            withAnimation(.easeInOut(duration: 0.45)) {
                proxy.scrollTo(todayWeekID, anchor: anchor)
            }
        } else {
            proxy.scrollTo(todayWeekID, anchor: anchor)
        }
        // Defensive: programmatic scrolls don't always update the
        // scrollPosition binding, so set the chrome label directly.
        setVisibleMonthToToday()
    }

    private func updateVisibleMonth(from id: String?) {
        guard let id, let week = weeks.first(where: { weekID($0) == id }) else { return }
        let thursday = week[3]
        let cal = Calendar.current
        visibleMonthIndex = cal.component(.month, from: thursday) - 1
        visibleYear = cal.component(.year, from: thursday)
    }

    private func setVisibleMonthToToday() {
        let cal = Calendar.current
        visibleMonthIndex = cal.component(.month, from: today) - 1
        visibleYear = cal.component(.year, from: today)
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
