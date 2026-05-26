import SwiftUI
import SwiftData

/// Root tab container. Wraps SwiftUI's `TabView` (backed by `UITabBar`) so the
/// system handles the Liquid Glass material, Dynamic Type, scroll-edge
/// behavior, and accessibility. The custom `AtlasGlyph` / `CalendarGlyph`
/// drawings are pre-rendered to template `UIImage`s for `.tabItem`.
struct NavBar: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            NavigationStack { ContinentsView() }
                .tabItem {
                    Image(uiImage: Self.atlasIcon)
                    Text("Atlas")
                }
            CalendarTab()
                .tabItem {
                    Image(uiImage: Self.calendarIcon)
                    Text("Calendar")
                }
        }
        .tint(.white)
        .task {
            #if DEBUG
            DebugSeed.seedLogsIfEmpty(context: modelContext)
            #endif
        }
    }

    @MainActor private static let atlasIcon: UIImage    = render(AtlasGlyph(color: .white))
    @MainActor private static let calendarIcon: UIImage = render(CalendarGlyph(color: .white))

    @MainActor private static func render<V: View>(_ view: V) -> UIImage {
        let renderer = ImageRenderer(content: view.frame(width: 28, height: 28))
        renderer.scale = 3
        return (renderer.uiImage ?? UIImage()).withRenderingMode(.alwaysTemplate)
    }
}

// MARK: - Calendar tab

/// Swaps between `CalendarView` (month grid) and `YearView` (year grid).
/// `mode` flips on year-pill tap and back on month-card tap / Today-pill
/// tap. `targetDate` is the scroll anchor passed to `CalendarView` so the
/// month view lands on the month the user picked from the year grid.
///
/// The swap is a `@State` flip, not a `NavigationLink` push — there is no
/// back gesture or back chevron, and the system tab bar stays visible.
/// `DayView` push from `CalendarView` continues to work via the existing
/// `navigationDestination(for: Date.self)` on the shared NavigationStack.
private enum CalendarMode { case month, year }

private struct CalendarTab: View {
    @State private var mode: CalendarMode = .month
    @State private var targetDate: Date = .now

    var body: some View {
        NavigationStack {
            switch mode {
            case .month:
                CalendarView(
                    today: .now,
                    initialScrollDate: targetDate,
                    onYearTap: { mode = .year }
                )
            case .year:
                YearView(
                    today: .now,
                    onSelectMonth: { monthStart in
                        targetDate = monthStart
                        mode = .month
                    },
                    onTodayTap: {
                        targetDate = .now
                        mode = .month
                    }
                )
            }
        }
    }
}

// MARK: - Glyphs

private struct AtlasGlyph: View {
    let color: Color

    // (cx, cy, r, opacity) in a 22×22 viewBox — matches design components.jsx
    private static let circles: [(CGFloat, CGFloat, CGFloat, Double)] = [
        (7,  7,  3.0, 0.95),
        (14, 6,  2.4, 0.7),
        (15, 13, 3.2, 0.85),
        (7,  14, 2.6, 0.6),
        (11, 10, 1.6, 1.0),
    ]

    var body: some View {
        Canvas { ctx, size in
            let s = size.width / 22
            for (cx, cy, r, a) in Self.circles {
                let rect = CGRect(
                    x: (cx - r) * s,
                    y: (cy - r) * s,
                    width: 2 * r * s,
                    height: 2 * r * s
                )
                ctx.fill(Path(ellipseIn: rect), with: .color(color.opacity(a)))
            }
        }
    }
}

private struct CalendarGlyph: View {
    let color: Color

    var body: some View {
        // viewBox 22×22 — outline calendar matching design components.jsx
        GeometryReader { geo in
            let s = geo.size.width / 22
            let stroke = StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round)
            ZStack {
                RoundedRectangle(cornerRadius: 3 * s, style: .continuous)
                    .stroke(color, style: stroke)
                    .frame(width: 17 * s, height: 15 * s)
                    .offset(x: (2.5 + 17/2 - 11) * s, y: (4 + 15/2 - 11) * s)

                Path { p in
                    p.move(to: CGPoint(x: 2.5 * s, y: 8.5 * s))
                    p.addLine(to: CGPoint(x: 19.5 * s, y: 8.5 * s))
                }
                .stroke(color, style: stroke)

                Path { p in
                    p.move(to: CGPoint(x: 7 * s, y: 2.5 * s))
                    p.addLine(to: CGPoint(x: 7 * s, y: 5.5 * s))
                    p.move(to: CGPoint(x: 15 * s, y: 2.5 * s))
                    p.addLine(to: CGPoint(x: 15 * s, y: 5.5 * s))
                }
                .stroke(color, style: stroke)
            }
        }
    }
}

#Preview("Default (dark)") {
    NavBar()
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    NavBar()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
