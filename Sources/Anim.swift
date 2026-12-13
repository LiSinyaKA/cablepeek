import SwiftUI

/// Small one-shot animation when a card appears. Plays once, about 3 s, then the card is plain again.
enum Decor: String, CaseIterable {
    case none, pop, sparks, christmas, snow, petals, sun, leaves

    /// Seasonal pick by date (northern hemisphere), neutral otherwise.
    static func forToday(_ d: Date = Date()) -> Decor {
        let c = Calendar.current.dateComponents([.month, .day], from: d)
        switch c.month ?? 0 {
        case 12 where (c.day ?? 0) <= 26: return .christmas
        case 12, 1, 2: return .snow
        case 3, 4, 5: return .petals
        case 6, 7, 8: return .sun
        default: return .leaves
        }
    }
}

private struct ClockKey: EnvironmentKey { static let defaultValue: Date? = nil }
private struct PlainKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    /// Fixed time for offline rendering (preview video); nil = live.
    var decorClock: Date? { get { self[ClockKey.self] } set { self[ClockKey.self] = newValue } }
    /// Solid card background instead of glass, for offline rendering.
    var plainGlass: Bool { get { self[PlainKey.self] } set { self[PlainKey.self] = newValue } }
}

/// Deterministic pseudo random so each card looks the same every time.
private func rnd(_ i: Int, _ k: Int) -> Double {
    let x = sin(Double(i * 127 + k * 311) * 12.9898) * 43758.5453
    return x - x.rounded(.down)
}

/// Icon wrapper: pop and ripple for the neutral variants, a tiny hat at Christmas.
struct DecorIcon<Content: View>: View {
    let decor: Decor; let since: Date; let color: Color
    @ViewBuilder let content: Content
    @Environment(\.decorClock) var clock
    var body: some View {
        TimelineView(.animation(minimumInterval: 1/60, paused: decor == .none)) { tl in
            let t = (clock ?? tl.date).timeIntervalSince(since)
            content
                .scaleEffect(scale(t))
                .overlay {
                    if decor == .pop || decor == .sparks {
                        let r = min(max(t / 0.7, 0), 1)
                        Circle().stroke(color.opacity(0.7 * (1 - r)), lineWidth: 1.5)
                            .frame(width: 18, height: 18).scaleEffect(1 + r * 1.6)
                    }
                }
                .overlay(alignment: .top) {
                    if decor == .christmas { Hat().frame(width: 15, height: 12).offset(x: 3, y: -10 + hatDrop(t)).rotationEffect(.degrees(12)) }
                }
        }
    }
    func scale(_ t: Double) -> Double {
        guard decor == .pop || decor == .sparks, t >= 0, t < 0.6 else { return 1 }
        // Spring-like: small, overshoot, settle.
        let x = t / 0.6
        return 1 + 0.35 * sin(x * .pi * 2.2) * exp(-x * 4) + (x < 0.15 ? -0.5 * (1 - x / 0.15) : 0)
    }
    func hatDrop(_ t: Double) -> Double {
        let x = min(max(t / 0.5, 0), 1)
        return -14 * (1 - x) * (1 - x) + (x == 1 ? 0 : 0)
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

/// Particles drawn over the card, clipped to it.
struct DecorLayer: View {
    let decor: Decor; let since: Date
    @Environment(\.decorClock) var clock
    var body: some View {
        if [.snow, .christmas, .petals, .leaves, .sparks, .sun].contains(decor) {
            TimelineView(.animation(minimumInterval: 1/60)) { tl in
                let t = (clock ?? tl.date).timeIntervalSince(since)
                Canvas { ctx, size in draw(&ctx, size, t) }
            }
            .allowsHitTesting(false)
        }
    }

    func draw(_ ctx: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        switch decor {
        case .snow, .christmas:
            for i in 0..<14 {
                let start = rnd(i, 1) * 1.2, life = 2.4 + rnd(i, 2)
                let x0 = rnd(i, 3) * s.width, u = (t - start) / life
                guard u > 0, u < 1 else { continue }
                let x = x0 + sin(u * 6 + Double(i)) * 6, y = -4 + u * (s.height + 8)
                let r = 1.1 + rnd(i, 4) * 1.5
                ctx.opacity = 0.9 * fade(u)
                ctx.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(.white))
            }
        case .petals:
            for i in 0..<9 {
                let start = rnd(i, 1) * 1.2, life = 2.6 + rnd(i, 2)
                let u = (t - start) / life
                guard u > 0, u < 1 else { continue }
                let x = rnd(i, 3) * s.width + u * 30 + sin(u * 5 + Double(i)) * 8, y = -4 + u * (s.height + 8)
                var c = ctx; c.opacity = 0.85 * fade(u)
                c.translateBy(x: x, y: y); c.rotate(by: .radians(u * 5 + Double(i)))
                let pink = Color(red: 1, green: 0.72 + rnd(i, 5) * 0.1, blue: 0.8)
                c.fill(Path(ellipseIn: CGRect(x: -4, y: -2.3, width: 8, height: 4.6)), with: .color(pink))
            }
        case .leaves:
            for i in 0..<6 {
                let start = rnd(i, 1) * 1.2, life = 2.8 + rnd(i, 2)
                let u = (t - start) / life
                guard u > 0, u < 1 else { continue }
                let x = rnd(i, 3) * s.width + sin(u * 4 + Double(i)) * 14, y = -6 + u * (s.height + 12)
                var c = ctx; c.opacity = 0.9 * fade(u)
                c.translateBy(x: x, y: y); c.rotate(by: .radians(sin(u * 5 + Double(i)) * 0.9))
                let col = [Color(red: 0.93, green: 0.55, blue: 0.2), Color(red: 0.85, green: 0.35, blue: 0.18), Color(red: 0.9, green: 0.7, blue: 0.25)][i % 3]
                var leaf = Path()
                leaf.move(to: CGPoint(x: 0, y: -5)); leaf.addQuadCurve(to: CGPoint(x: 0, y: 5), control: CGPoint(x: 6, y: 0))
                leaf.addQuadCurve(to: CGPoint(x: 0, y: -5), control: CGPoint(x: -6, y: 0))
                c.fill(leaf, with: .color(col))
            }
        case .sparks:
            // A few dots fly out from the icon (left edge of the card).
            let o = CGPoint(x: 24, y: s.height / 2)
            for i in 0..<8 {
                let u = (t - 0.08) / 0.6
                guard u > 0, u < 1 else { continue }
                let a = Double(i) / 8 * 2 * .pi + 0.3, d = 6 + (1 - pow(1 - u, 3)) * (16 + rnd(i, 1) * 8)
                let r = 1.8 * (1 - u)
                ctx.opacity = 1 - u
                ctx.fill(Path(ellipseIn: CGRect(x: o.x + cos(a) * d - r, y: o.y + sin(a) * d - r, width: r * 2, height: r * 2)), with: .color(.green))
            }
        case .sun:
            // One soft, slanted light sweeps across the glass.
            let u = (t - 0.1) / 1.2
            guard u > 0, u < 1 else { return }
            let x = -40 + u * (s.width + 80)
            var c = ctx; c.opacity = 0.22 * sin(u * .pi); c.blendMode = .plusLighter
            c.translateBy(x: x, y: s.height / 2); c.rotate(by: .degrees(20))
            c.fill(Path(CGRect(x: -16, y: -s.height, width: 32, height: s.height * 2)),
                   with: .linearGradient(Gradient(colors: [.clear, Color(red: 1, green: 0.95, blue: 0.8), .clear]),
                                         startPoint: CGPoint(x: -16, y: 0), endPoint: CGPoint(x: 16, y: 0)))
        default: break
        }
    }
    func fade(_ u: Double) -> Double { min(1, u * 6, (1 - u) * 4) }
}

/// `CablePeek --animations`: a window with every variant on a real card, replayed every 4 s. For choosing, not shipped UI.
@MainActor enum AnimPreview {
    static let names: [Decor: String] = [.pop: "A  Neutral: Pop", .sparks: "B  Neutral: Funken", .christmas: "C  Weihnachten (1.–26.12.)",
                                         .snow: "D  Winter", .petals: "E  Frühling", .sun: "F  Sommer", .leaves: "G  Herbst"]
    struct Grid: View {
        @State var since = Date()
        let p: PortState = {
            var p = PortState(number: 1); p.active = true; p.location = "left-back"
            p.devices = [Device(name: "T7", bps: 10e9, volumes: ["Samsung T7"], loc: 0)]
            return p
        }()
        var body: some View {
            LazyVGrid(columns: [GridItem(.fixed(330)), GridItem(.fixed(330))], alignment: .leading, spacing: 0) {
                ForEach(Decor.allCases.filter { $0 != .none }, id: \.self) { d in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(names[d] ?? "").font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(0.8)).padding(.leading, 16)
                        Card(p: p, settled: true, left: true, decor: d, since: since).frame(height: 84)
                    }
                }
            }
            .padding(20)
            .background(LinearGradient(colors: [Color(red: 0.15, green: 0.2, blue: 0.35), Color(red: 0.35, green: 0.25, blue: 0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .onReceive(Timer.publish(every: 4, on: .main, in: .common).autoconnect()) { _ in since = Date() }
        }
    }
    static func run() {
        let app = NSApplication.shared; app.setActivationPolicy(.regular)
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 720, height: 480), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.title = "CablePeek Animationen"; w.contentView = NSHostingView(rootView: Grid()); w.center()
        w.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true)
        app.run()
    }
}

/// `CablePeek --animations-video <dir>`: renders the preview grid offline to PNG frames (30 fps, 4 s), no window, no screen capture.
@MainActor enum AnimVideo {
    static func run(_ dir: String) {
        let base = Date(timeIntervalSince1970: 0)
        for f in 0..<120 {
            let now = base.addingTimeInterval(Double(f) / 30 - 0.2)
            let v = AnimPreview.Grid(since: base).environment(\.decorClock, now).environment(\.plainGlass, true)
            let r = ImageRenderer(content: v); r.scale = 2
            guard let img = r.nsImage, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:]) else { continue }
            try? png.write(to: URL(fileURLWithPath: dir).appendingPathComponent(String(format: "f%03d.png", f)))
        }
    }
}
