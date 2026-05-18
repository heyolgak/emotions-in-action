import SwiftUI

/// Plain isosceles triangle (the only emotion that draws as a straight-edged
/// triangle on the web is anger).
struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

/// Per-emotion silhouette generator for the States page. Mirrors the d3 area
/// generators in atlas-of-emotions/src/states.js (`setUpAreaGenerators`):
///   anger     — straight triangle
///   sadness   — basis-smoothed curve through (leftBase, peak, rightBase)
///   enjoyment — bulbous cubic bezier (control points pull sides outward)
///   fear      — asymmetric faceted bezier (3 kinks per side)
///   disgust   — 20-facet wavy edges, perturbed perpendicularly
enum EmotionShape {
    static func path(emotionID: String,
                     leftBase p0: CGPoint,
                     peak p1: CGPoint,
                     rightBase p2: CGPoint,
                     seed: UInt64 = 0) -> Path {
        switch emotionID {
        case "anger":     return triangle(p0, p1, p2)
        case "enjoyment": return enjoyment(p0, p1, p2)
        case "fear":      return fear(p0, p1, p2)
        case "disgust":   return disgust(p0, p1, p2, seed: seed)
        case "sadness":   return sadness(p0, p1, p2)
        default:          return triangle(p0, p1, p2)
        }
    }

    // states.js: anger uses d3.svg.area with no .interpolate() — straight lines.
    private static func triangle(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint) -> Path {
        Path { p in
            p.move(to: p0)
            p.addLine(to: p1)
            p.addLine(to: p2)
            p.closeSubpath()
        }
    }

    // states.js enjoyment: cubic bezier with control2 pulled to (xBase, midY)
    // on each side, producing bulbous left and right lobes.
    private static func enjoyment(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint) -> Path {
        let midY = p0.y - (p0.y - p1.y) / 2
        return Path { p in
            p.move(to: p0)
            p.addCurve(to: p1,
                       control1: p0,
                       control2: CGPoint(x: p0.x, y: midY))
            p.addCurve(to: p2,
                       control1: p1,
                       control2: CGPoint(x: p2.x, y: midY))
            p.closeSubpath()
        }
    }

    // states.js fear: quadratic bezier on each side, sampled at 3 T values
    // and connected with line segments — leaves a kinked silhouette.
    private static func fear(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint) -> Path {
        let steepnessLeft: CGFloat = 1
        let roundnessRight: CGFloat = 0.7
        let leftControl  = CGPoint(x: p0.x + steepnessLeft * (p1.x - p0.x), y: p0.y)
        let rightControl = CGPoint(x: p2.x, y: p1.y + (1 - roundnessRight) * (p2.y - p1.y))
        let leftTs:  [CGFloat] = [0.30, 0.50, 0.76]
        let rightTs: [CGFloat] = [0.14, 0.40, 0.75]

        func bezAt(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ t: CGFloat) -> CGPoint {
            let mt = 1 - t
            return CGPoint(
                x: mt * mt * a.x + 2 * mt * t * b.x + t * t * c.x,
                y: mt * mt * a.y + 2 * mt * t * b.y + t * t * c.y
            )
        }

        return Path { p in
            p.move(to: p0)
            for t in leftTs  { p.addLine(to: bezAt(p0, leftControl,  p1, t)) }
            p.addLine(to: p1)
            for t in rightTs { p.addLine(to: bezAt(p1, rightControl, p2, t)) }
            p.addLine(to: p2)
            p.closeSubpath()
        }
    }

    // states.js disgust: 20 facets per edge, each at perpendicularly-perturbed
    // points, then smoothed with d3 'basis'. We use a Catmull-Rom approximation
    // with a deterministic LCG so the shape is stable across re-renders.
    private static func disgust(_ p0: CGPoint,
                                _ p1: CGPoint,
                                _ p2: CGPoint,
                                seed: UInt64) -> Path {
        let numFacets = 20
        let distFromLineFactor: CGFloat = 10
        var rng = LCG(seed: seed)

        func perturbed(_ a: CGPoint, _ b: CGPoint, _ pct: CGFloat) -> CGPoint {
            let randomVariation = 1 + (rng.next() - 0.05) / CGFloat(numFacets)
            let dx = b.x - a.x
            let dy = b.y - a.y
            let dist = max(sqrt(dx * dx + dy * dy), 0.0001)
            let onLine = CGPoint(
                x: a.x + dx * pct * randomVariation,
                y: a.y + dy * pct * randomVariation
            )
            let perpMag = (rng.next() - 0.5) * dist / distFromLineFactor
            return CGPoint(
                x: onLine.x + dx / dist * perpMag,
                y: onLine.y - dy / dist * perpMag
            )
        }

        var leftPts:  [CGPoint] = [p0]
        var rightPts: [CGPoint] = [p1]
        for i in 1..<(numFacets - 2) {
            let pct = CGFloat(i) / CGFloat(numFacets)
            leftPts.append(perturbed(p0, p1, pct))
            rightPts.append(perturbed(p1, p2, pct))
        }
        leftPts.append(p1)
        rightPts.append(p2)

        return Path { p in
            p.move(to: leftPts[0])
            Self.addCatmullRom(&p, points: leftPts)
            Self.addCatmullRom(&p, points: rightPts)
            p.closeSubpath()
        }
    }

    // states.js sadness: d3 'basis' interpolation through (p0, p1, p2). With
    // only 3 anchors a Catmull-Rom approximation produces a soft arc whose blur
    // (applied at the call site) carries the actual sadness "haze" effect.
    private static func sadness(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint) -> Path {
        Path { p in
            p.move(to: p0)
            Self.addCatmullRom(&p, points: [p0, p1, p2])
            p.addLine(to: p0)
            p.closeSubpath()
        }
    }

    private static func addCatmullRom(_ path: inout Path, points: [CGPoint]) {
        guard points.count >= 2 else { return }
        for i in 0..<(points.count - 1) {
            let p0 = i == 0 ? points[i] : points[i - 1]
            let p1 = points[i]
            let p2 = points[i + 1]
            let p3 = i + 2 < points.count ? points[i + 2] : points[i + 1]
            let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6,
                             y: p1.y + (p2.y - p0.y) / 6)
            let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6,
                             y: p2.y - (p3.y - p1.y) / 6)
            path.addCurve(to: p2, control1: c1, control2: c2)
        }
    }
}

/// Wraps `EmotionShape.path` as a `Shape` so the detail view can use it via
/// `.fill(...)` modifiers (no Canvas needed).
struct EmotionLandscapeShape: Shape {
    let emotionID: String
    let seed: UInt64

    func path(in rect: CGRect) -> Path {
        EmotionShape.path(
            emotionID: emotionID,
            leftBase:  CGPoint(x: rect.minX, y: rect.maxY),
            peak:      CGPoint(x: rect.midX, y: rect.minY),
            rightBase: CGPoint(x: rect.maxX, y: rect.maxY),
            seed: seed
        )
    }
}

/// Deterministic linear-congruential generator. Used so disgust's "random"
/// facet offsets stay identical across re-renders of the same state.
private struct LCG {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 1 : seed }
    mutating func next() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        let bits = UInt32(truncatingIfNeeded: state >> 32)
        return CGFloat(bits) / CGFloat(UInt32.max)
    }
}

private struct EmotionShapeGallery: View {
    private let ids = ["anger", "sadness", "enjoyment", "fear", "disgust"]
    var body: some View {
        VStack(spacing: 24) {
            ForEach(Array(ids.enumerated()), id: \.offset) { i, id in
                VStack(spacing: 6) {
                    Text(id.uppercased())
                        .font(.caption2)
                        .tracking(1.2)
                        .foregroundStyle(.secondary)
                    EmotionLandscapeShape(emotionID: id, seed: UInt64(i + 1) &* 2654435761)
                        .fill(.tint)
                        .frame(height: 80)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 26/255, green: 26/255, blue: 26/255))
    }
}

#Preview("Default (dark)") {
    EmotionShapeGallery()
        .preferredColorScheme(.dark)
}

#Preview("Dynamic Type XL") {
    EmotionShapeGallery()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility5)
}
