import SwiftUI

enum NavBarTab: String, Hashable {
    case atlas
    case calendar
}

struct NavBar: View {
    @Binding var active: NavBarTab

    var body: some View {
        HStack(spacing: 4) {
            tabButton(.atlas, label: "Atlas")
            tabButton(.calendar, label: "Calendar")
        }
        .padding(.horizontal, 8)
        .frame(height: 60)
        .modifier(LiquidGlassBackground())
        .environment(\.colorScheme, .dark)
    }

    @ViewBuilder
    private func tabButton(_ tab: NavBarTab, label: String) -> some View {
        let isActive = active == tab
        let color: Color = isActive
            ? .white
            : Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.4)

        Button {
            active = tab
        } label: {
            VStack(spacing: 2) {
                glyph(for: tab, color: color)
                    .frame(width: 24, height: 24)
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .tracking(0.1)
                    .foregroundStyle(color)
            }
            .padding(.horizontal, 22)
            .frame(height: 48)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func glyph(for tab: NavBarTab, color: Color) -> some View {
        switch tab {
        case .atlas:    AtlasGlyph(color: color)
        case .calendar: CalendarGlyph(color: color)
        }
    }
}

// MARK: - Liquid Glass background

/// Applies a Liquid Glass capsule background.
/// iOS 26+: uses the native `.glassEffect(_:in:)` modifier.
/// Pre-26: falls back to a hand-rolled capsule that approximates the look.
private struct LiquidGlassBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular.interactive(), in: Capsule())
        } else {
            content
                .background(LegacyLiquidGlassCapsule())
                .clipShape(Capsule())
        }
    }
}

private struct LegacyLiquidGlassCapsule: View {
    var body: some View {
        ZStack {
            Capsule().fill(.ultraThinMaterial)
            Capsule().fill(Color(red: 60/255, green: 60/255, blue: 67/255).opacity(0.42))
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.32),
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.06),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .blendMode(.plusLighter)
            Capsule()
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.5)
        }
        .shadow(color: Color.black.opacity(0.32), radius: 16, x: 0, y: 8)
        .shadow(color: Color.black.opacity(0.6), radius: 1, x: 0, y: 1)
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
                // body
                RoundedRectangle(cornerRadius: 3 * s, style: .continuous)
                    .stroke(color, style: stroke)
                    .frame(width: 17 * s, height: 15 * s)
                    .offset(x: (2.5 + 17/2 - 11) * s, y: (4 + 15/2 - 11) * s)

                // header divider
                Path { p in
                    p.move(to: CGPoint(x: 2.5 * s, y: 8.5 * s))
                    p.addLine(to: CGPoint(x: 19.5 * s, y: 8.5 * s))
                }
                .stroke(color, style: stroke)

                // tabs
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

#Preview {
    struct PreviewWrapper: View {
        @State var active: NavBarTab = .atlas
        var body: some View {
            ZStack {
                Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
                VStack {
                    Spacer()
                    NavBar(active: $active)
                        .padding(.bottom, 22)
                }
            }
        }
    }
    return PreviewWrapper()
}
