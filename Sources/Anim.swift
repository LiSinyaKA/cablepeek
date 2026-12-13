import SwiftUI

/// Christmas (1 to 26 December): when a card appears, a small hat drops onto its icon and a little snow falls
/// behind the text. Plays once, about 3 s. The rest of the year nothing changes.
enum Decor {
    case none, christmas
    static func forToday(_ d: Date = Date()) -> Decor {
        let c = Calendar.current.dateComponents([.month, .day], from: d)
        return c.month == 12 && (c.day ?? 0) <= 26 ? .christmas : .none
    }
}

private struct ClockKey: EnvironmentKey { static let defaultValue: Date? = nil }
private struct PlainKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    /// Fixed time for offline rendering (check video); nil = live.
    var decorClock: Date? { get { self[ClockKey.self] } set { self[ClockKey.self] = newValue } }
    /// Solid card background instead of glass, for offline rendering.
    var plainGlass: Bool { get { self[PlainKey.self] } set { self[PlainKey.self] = newValue } }
}

/// Deterministic pseudo random so the snow looks the same every time.
private func rnd(_ i: Int, _ k: Int) -> Double {
    let x = sin(Double(i * 127 + k * 311) * 12.9898) * 43758.5453
    return x - x.rounded(.down)
}

/// Icon with the hat dropping onto it.
struct DecorIcon<Content: View>: View {
    let decor: Decor; let since: Date; let color: Color
    @ViewBuilder let content: Content
    @Environment(\.decorClock) var clock
    var body: some View {
        if decor == .christmas {
            TimelineView(.animation(minimumInterval: 1/60)) { tl in
                let x = min(max((clock ?? tl.date).timeIntervalSince(since) / 0.5, 0), 1)
                content.overlay(alignment: .top) {
                    Hat().frame(width: 15, height: 12).offset(x: 3, y: -10 - 14 * (1 - x) * (1 - x)).rotationEffect(.degrees(12))
                }
            }
        } else { content }
    }
}

/// Little red hat with a white bobble.
struct Hat: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Path { p in
                p.move(to: CGPoint(x: 1, y: 10)); p.addQuadCurve(to: CGPoint(x: 13, y: 1), control: CGPoint(x: 4, y: 0))
                p.addLine(to: CGPoint(x: 14, y: 10)); p.closeSubpath()
            }.fill(Color(red: 0.86, green: 0.16, blue: 0.2))
            Capsule().fill(.white).frame(width: 15, height: 3.5)
            Circle().fill(.white).frame(width: 4.5, height: 4.5).position(x: 13.5, y: 1.5)
        }
    }
}

/// Snow behind the text, clipped to the card.
struct DecorLayer: View {
    let decor: Decor; let since: Date
    @Environment(\.decorClock) var clock
    var body: some View {
        if decor == .christmas {
            TimelineView(.animation(minimumInterval: 1/60)) { tl in
                let t = (clock ?? tl.date).timeIntervalSince(since)
                Canvas { ctx, s in
                    for i in 0..<14 {
                        let start = rnd(i, 1) * 1.2, life = 2.4 + rnd(i, 2)
                        let u = (t - start) / life
                        guard u > 0, u < 1 else { continue }
                        let x = rnd(i, 3) * s.width + sin(u * 6 + Double(i)) * 6, y = -4 + u * (s.height + 8)
                        let r = 1.1 + rnd(i, 4) * 1.5
                        ctx.opacity = 0.9 * min(1, u * 6, (1 - u) * 4)
                        ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(.white))
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

/// `CablePeek --animations-video <dir>`: renders one card with the Christmas animation to PNG frames
/// (30 fps, 4 s) for checking, without a window or screen capture.
@MainActor enum AnimVideo {
    static func run(_ dir: String) {
        var p = PortState(number: 1); p.active = true; p.location = "left-back"
        p.devices = [Device(name: "T7", bps: 10e9, volumes: ["Samsung T7"], loc: 0)]
        let base = Date(timeIntervalSince1970: 0)
        for f in 0..<120 {
            let v = Card(p: p, settled: true, left: true, decor: .christmas, since: base).frame(width: 360, height: 84)
                .background(Color(red: 0.2, green: 0.22, blue: 0.35))
                .environment(\.decorClock, base.addingTimeInterval(Double(f) / 30 - 0.2)).environment(\.plainGlass, true)
            let r = ImageRenderer(content: v); r.scale = 2
            guard let img = r.nsImage, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:]) else { continue }
            try? png.write(to: URL(fileURLWithPath: dir).appendingPathComponent(String(format: "f%03d.png", f)))
        }
    }
}
