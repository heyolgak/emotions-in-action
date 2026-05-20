import SwiftUI

/// Small Liquid Glass capsule used by the calendar chrome (year pill, Today
/// pill, month-back pill). Wraps the system `.glassEffect(.regular
/// .interactive(), in: .capsule)` rather than reinventing translucency —
/// per Liquid Glass guidance, system materials handle contrast against the
/// dark backdrop and respond to touch automatically.
struct GlassPill<Content: View>: View {
    var height: CGFloat = 38
    var horizontalPadding: CGFloat = 14
    var action: (() -> Void)? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        if let action {
            Button(action: action) { capsule }
                .buttonStyle(.plain)
        } else {
            capsule
        }
    }

    private var capsule: some View {
        HStack(spacing: 6) { content() }
            .font(.system(size: 17, weight: .medium))
            .tracking(-0.43)
            .foregroundStyle(.white)
            .padding(.horizontal, horizontalPadding)
            .frame(height: height)
            .glassEffect(.regular.interactive(), in: .capsule)
    }
}

#Preview("Glass pills (dark)") {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        VStack(spacing: 16) {
            GlassPill(height: 40) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                Text("2026")
            }
            GlassPill(height: 42, horizontalPadding: 18, action: {}) {
                Text("Today")
            }
            GlassPill(height: 40, action: {}) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                Text("May")
            }
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Glass pills (Dynamic Type XL)") {
    ZStack {
        Color(red: 26/255, green: 26/255, blue: 26/255).ignoresSafeArea()
        GlassPill(height: 42, horizontalPadding: 18, action: {}) {
            Text("Today")
        }
    }
    .preferredColorScheme(.dark)
    .dynamicTypeSize(.accessibility5)
}
