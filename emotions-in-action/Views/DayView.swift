import SwiftUI
import SwiftData

/// Date detail (Screen 4): per-day 24-hour timeline. Tap a day from the
/// month grid to push this view. The week strip at top lets the user pick
/// a neighboring day without going back to the month view.
struct DayView: View {
    let initialDate: Date
    let today: Date

    @State private var selectedDate: Date

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \LoggedEmotion.date) private var allLogs: [LoggedEmotion]

    private static let backgroundColor = Color(red: 26/255, green: 26/255, blue: 26/255)
    private static let hairlineColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.16)
    private static let timeLabelColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55)
    private static let emptyTextColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.45)
    private static let titleSeparatorColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.14)
    private static let dotSeparatorColor = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.5)

    private static let hourHeight: CGFloat = 64
    private static let timeColumnWidth: CGFloat = 56
    private static let chromeHeight: CGFloat = 260
    private static let bottomInset: CGFloat = 80

    // Hoisted out of `monthAbbreviation` so Xcode's preview "design-time
    // string" macro doesn't wrap each literal — a 12-element array of
    // wrapped string calls inside a func body blows the type-checker's
    // budget and breaks the canvas while CLI builds remain fine.
    private static let monthAbbreviations = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ]

    init(initialDate: Date, today: Date) {
        self.initialDate = initialDate
        self.today = today
        self._selectedDate = State(initialValue: initialDate)
    }

    private var dayLogs: [LoggedEmotion] {
        allLogs
            .filter { CalendarMath.sameDay($0.date, selectedDate) }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Self.backgroundColor.ignoresSafeArea()

            ScrollViewReader { proxy in
                timelineScroller
                    .ignoresSafeArea(edges: .top)
                    .task {
                        try? await Task.sleep(for: .milliseconds(80))
                        scrollToHour(10, proxy: proxy, animated: false)
                    }
                    .overlay(alignment: .bottom) {
                        bottomChromeContent(proxy: proxy)
                    }
            }

            topChromeContent
        }
        .toolbar(.hidden, for: .navigationBar)
        .dynamicTypeSize(...(.xxLarge))
    }

    // MARK: - Scroller (24-hour timeline)

    private var timelineScroller: some View {
        ScrollView(showsIndicators: false) {
            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    Color.clear.frame(height: Self.chromeHeight)
                    ForEach(0..<24, id: \.self) { hour in
                        hourRow(hour: hour)
                            .id(hourID(hour))
                    }
                    Color.clear.frame(height: Self.bottomInset)
                }

                ForEach(dayLogs) { log in
                    logBlock(log)
                }

                if dayLogs.isEmpty {
                    Text("No emotions logged")
                        .font(.system(size: 17))
                        .tracking(-0.4)
                        .foregroundStyle(Self.emptyTextColor)
                        .frame(maxWidth: .infinity)
                        .offset(y: Self.chromeHeight + 10 * Self.hourHeight + 10)
                }
            }
        }
    }

    private func hourRow(hour: Int) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(Self.hairlineColor)
                .frame(height: 0.5)
                .padding(.leading, Self.timeColumnWidth)
                .padding(.trailing, 0)

            Text(String(format: "%02d:00", hour))
                .font(.system(size: 12).monospacedDigit())
                .tracking(-0.08)
                .foregroundStyle(Self.timeLabelColor)
                .padding(.leading, 14)
                .offset(y: -7)
                .accessibilityHidden(true)
        }
        .frame(height: Self.hourHeight, alignment: .top)
    }

    private func logBlock(_ log: LoggedEmotion) -> some View {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: log.date)
        let minute = cal.component(.minute, from: log.date)
        let top = Self.chromeHeight
            + CGFloat(hour) * Self.hourHeight
            + CGFloat(minute) / 60 * Self.hourHeight
            + 1

        let emotion = EmotionData.all.first { $0.id == log.emotionID }
        let stateName = emotion?.states.first { $0.id == log.stateID }?.name ?? "Unknown"
        let baseColor = emotion?.color ?? .white
        let textColor = Color.softColor(forEmotionID: log.emotionID)

        let emotionName = emotion?.name ?? "Unknown"

        return ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(baseColor.opacity(0.2))

            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(textColor)
                .frame(width: 4)
                .padding(.vertical, 6)
                .padding(.leading, 4)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(stateName)
                    .font(.system(size: 15, weight: .semibold))
                    .tracking(-0.3)
                    .foregroundStyle(textColor)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 11))
                    Text(timeString(log.date))
                        .font(.system(size: 12).monospacedDigit())
                }
                .foregroundStyle(textColor.opacity(0.9))
            }
            .padding(.leading, 14)
            .padding(.top, 8)
        }
        .frame(height: Self.hourHeight - 4)
        .padding(.leading, Self.timeColumnWidth)
        .padding(.trailing, 14)
        .offset(y: top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stateName) at \(timeString(log.date)), \(emotionName)")
    }

    // MARK: - Top chrome (back pill + week strip + title)

    private var topChromeContent: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                Self.backgroundColor
                    .frame(height: Self.chromeHeight)
                    .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 0) {
                    Color.clear.frame(height: 68)

                    HStack {
                        GlassPill(height: 40, horizontalPadding: 14) {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            dismiss()
                        } content: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 15, weight: .semibold))
                            Text(monthAbbreviation(initialDate))
                        }
                        .accessibilityLabel("Back to month view")
                        Spacer()
                    }
                    .padding(.leading, 16)

                    Color.clear.frame(height: 16)  // 68 + 40 + 16 = 124

                    WeekStrip(selectedDate: selectedDate, today: today) { day in
                        selectedDate = day
                    }

                    Color.clear.frame(height: 10)

                    titleRow

                    Rectangle()
                        .fill(Self.titleSeparatorColor)
                        .frame(height: 0.5)
                }
                .frame(height: Self.chromeHeight)
            }

            Spacer(minLength: 0)
        }
        .ignoresSafeArea(edges: .top)
    }

    private var titleRow: some View {
        let cal = Calendar.current
        let weekdayName = DateFormatter().weekdaySymbols[cal.component(.weekday, from: selectedDate) - 1]
        let day = cal.component(.day, from: selectedDate)
        let monthName = DateFormatter().monthSymbols[cal.component(.month, from: selectedDate) - 1]
        let year = cal.component(.year, from: selectedDate)

        return HStack(spacing: 4) {
            Text(weekdayName)
            Text("·")
                .foregroundStyle(Self.dotSeparatorColor)
            // `Text("\(year)")` would apply the locale's grouping separator
            // ("2,026") because SwiftUI runs Int interpolations through a
            // number formatter; build the year as a String to keep it bare.
            Text("\(day) \(monthName) \(String(year))")
        }
        .font(.system(size: 17, weight: .semibold))
        .tracking(-0.43)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Bottom chrome (Today pill)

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
                selectedDate = today
                scrollToHour(10, proxy: proxy, animated: true)
            } content: {
                Text("Today")
            }
            .padding(.leading, 16)
            .padding(.bottom, 26)
            .accessibilityLabel("Jump to today")
        }
    }

    // MARK: - Helpers

    private func hourID(_ hour: Int) -> String {
        "hour-\(hour)"
    }

    private func scrollToHour(_ hour: Int, proxy: ScrollViewProxy, animated: Bool) {
        let anchor = UnitPoint(x: 0.5, y: 0.15)
        if animated, !reduceMotion {
            withAnimation(.easeInOut(duration: 0.35)) {
                proxy.scrollTo(hourID(hour), anchor: anchor)
            }
        } else {
            proxy.scrollTo(hourID(hour), anchor: anchor)
        }
    }

    private func monthAbbreviation(_ date: Date) -> String {
        let month = Calendar.current.component(.month, from: date)
        let idx = max(0, min(Self.monthAbbreviations.count - 1, month - 1))
        return Self.monthAbbreviations[idx]
    }

    private func timeString(_ date: Date) -> String {
        let cal = Calendar.current
        let h = cal.component(.hour, from: date)
        let m = cal.component(.minute, from: date)
        return String(format: "%02d:%02d", h, m)
    }
}

#Preview("Default (dark)") {
    let today = Date()
    return NavigationStack { DayView(initialDate: today, today: today) }
        .preferredColorScheme(.dark)
        .modelContainer(for: LoggedEmotion.self, inMemory: true)
}

#Preview("Dynamic Type XL") {
    let today = Date()
    return NavigationStack { DayView(initialDate: today, today: today) }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
        .modelContainer(for: LoggedEmotion.self, inMemory: true)
}
