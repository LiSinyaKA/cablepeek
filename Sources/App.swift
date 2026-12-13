import SwiftUI
import AppKit
import IOKit
import ServiceManagement

struct Card: View {
    let p: PortState; let settled: Bool; let left: Bool
    var interactive = false
    var decor: Decor = .none
    var since = Date()
    @State private var state = ""   // "", busy, ok, fail
    var volumes: [String] { p.devices.flatMap(\.volumes) }
    func eject() {
        state = "busy"; Eject.busy += 1
        Eject.run(volumes) { Eject.busy -= 1; state = $0 ? "ok" : "fail" }
    }
    @ViewBuilder var ejectPart: some View {
        if state == "busy" { ProgressView().controlSize(.small).frame(width: 28) }
        else if state == "ok" { Image(systemName: "checkmark").font(.system(size: 13, weight: .semibold)).frame(width: 28) }
        else {
            Button(action: eject) {
                Image(systemName: "eject.fill").font(.system(size: 12)).frame(width: 28, height: 28)
                    .background(Circle().fill(.primary.opacity(0.1))).contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help(L("Auswerfen: ", "Eject: ", "推出：") + volumes.joined(separator: ", "))
            .accessibilityLabel(L("Auswerfen", "Eject", "推出"))
        }
    }
    var line: String {
        switch state {
        case "busy": return L("Wird ausgeworfen …", "Ejecting …", "正在推出…")
        case "ok": return L("Ausgeworfen, Kabel kann raus", "Ejected, safe to unplug", "已推出，可以安全拔出")
        case "fail": return L("In Gebrauch, nicht ausgeworfen", "In use, not ejected", "设备正在使用，无法推出")
        default: return p.verdict ?? p.detail
        }
    }
    /// Charger without USB-PD: same lightning bolt, just orange.
    var slowCharge: Bool { p.main == nil && !p.isThunderbolt && p.charger?.pd == false }
    var slowScreen: Bool { p.main == nil && p.screen?.slow == true }
    var color: Color { p.slowStorage || slowCharge || slowScreen ? .orange : (p.speedText == nil ? .secondary : .green) }
    var body: some View {
        HStack(spacing: 11) {
            DecorIcon(decor: decor, since: since, color: color) {
                Image(systemName: p.sdMBs != nil ? "sdcard.fill" : p.slowStorage ? "exclamationmark" : (p.main == nil && p.screen != nil && !p.isThunderbolt) ? "display" : (p.speedText == nil ? "cable.connector" : "bolt.fill"))
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(color).frame(width: 18)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(p.speedText ?? (settled ? L("Keine Daten", "No data", "暂无数据") : L("Erkenne …", "Detecting …", "正在检测…")))
                    .font(.system(size: 15, weight: .semibold, design: .rounded)).monospacedDigit()
                if settled || p.speedText != nil {
                    Text(line).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
                    if p.verdict != nil && state.isEmpty { Text(p.detail).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1) }
                }
                // Hovered with several devices behind a hub or dock: each one with its own speed.
                if interactive && p.sdMBs == nil && p.listed.count > 1 {
                    VStack(alignment: .leading, spacing: 1) {
                        ForEach(Array(p.listed.prefix(6).enumerated()), id: \.offset) { _, d in
                            HStack(spacing: 6) {
                                Text(d.volumes.isEmpty ? d.name : d.volumes.joined(separator: ", ")).lineLimit(1)
                                Spacer(minLength: 8)
                                Text(PortState.fmt(d.bps)).monospacedDigit().foregroundStyle(d.bps < 1e9 && !d.volumes.isEmpty ? .orange : .secondary)
                            }
                        }
                        if p.listed.count > 6 {
                            let remaining = p.listed.count - 6
                            Text(L("und \(remaining) weitere", "and \(remaining) more", "另有 \(remaining) 台设备"))
                        }
                    }
                    .font(.system(size: 11)).foregroundStyle(.secondary)
                    .frame(maxWidth: 280).padding(.top, 4)
                }
            }
            if interactive && !volumes.isEmpty { ejectPart }
        }
        .padding(.horizontal, 15).padding(.vertical, 10)
        // Seasonal particles sit behind the text, on the glass.
        .background(DecorLayer(decor: decor, since: since).clipShape(RoundedRectangle(cornerRadius: 20)))
        .modifier(Glass())
        .fixedSize()
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: left ? .leading : .trailing)
    }
}
/// Small glass indicator on the edge: shows where you can hover. Clicks pass through.
struct Hint: View {
    var body: some View {
        Group {
            if #available(macOS 26, *) { Capsule().fill(.white.opacity(0.08)).glassEffect(.regular, in: .capsule) }
            else { Capsule().fill(.ultraThinMaterial) }
        }
        // Outlined in light and dark so it stays visible on any background.
        .overlay(Capsule().strokeBorder(.white.opacity(0.45), lineWidth: 0.5).padding(0.5))
        .overlay(Capsule().strokeBorder(.black.opacity(0.22), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.25), radius: 1.5)
        .frame(width: 6, height: 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
/// First click takes effect immediately without bringing the app to the foreground.
final class CardHost: NSHostingView<Card> { override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true } }
struct Glass: ViewModifier {
    @Environment(\.plainGlass) var plain
    func body(content: Content) -> some View {
        if plain { content.background(Color(white: 0.16).opacity(0.92), in: RoundedRectangle(cornerRadius: 20)).environment(\.colorScheme, .dark) }
        else if #available(macOS 26, *) { content.glassEffect(.regular, in: .rect(cornerRadius: 20)) }
        else { content.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20)) }
    }
}

@MainActor final class Overlay {
    private var panels: [Int: NSPanel] = [:]
    /// When each card appeared, so its animation plays once and is not restarted by updates.
    private var born: [Int: Date] = [:]
    /// Christmas hat and snow from 1 to 26 December, see Anim.swift.
    static var decor: Decor { Decor.forToday() }
    private var timers: [Int: Timer] = [:]
    private var hints: [Int: NSPanel] = [:]
    static var hintsOn: Bool {
        get { UserDefaults.standard.object(forKey: "edgeHints") as? Bool ?? true }   // Default: on
        set { UserDefaults.standard.set(newValue, forKey: "edgeHints") }
    }
    private var lastPorts: [PortState] = []
    var anyVisible: Bool { !panels.isEmpty }
    /// Hint for each occupied port when its card is not open.
    func syncHints(_ ports: [PortState]) {
        lastPorts = ports
        var want: Set<Int> = []
        for p in ports where Self.hintsOn && p.active && panels[p.number] == nil {
            guard let f = Self.frame(p), let s = Self.screen() else { continue }
            want.insert(p.number)
            let r = NSRect(x: Self.left(p) ? s.frame.minX : s.frame.maxX - 14, y: f.midY - 26, width: 14, height: 52)
            let w = hints[p.number] ?? {
                let w = NSPanel(contentRect: r, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
                w.isOpaque = false; w.backgroundColor = .clear; w.hasShadow = false
                w.level = .statusBar; w.ignoresMouseEvents = true; w.hidesOnDeactivate = false
                // No .fullScreenAuxiliary: markers stay off full-screen apps such as videos and slides.
                w.collectionBehavior = [.canJoinAllSpaces, .stationary]
                w.contentView = NSHostingView(rootView: Hint())
                hints[p.number] = w; return w
            }()
            if w.frame != r { w.setFrame(r, display: true) }
            w.orderFrontRegardless()
        }
        for (n, w) in hints where !want.contains(n) { w.orderOut(nil); hints[n] = nil }
    }
    /// Cached: looked up on every mouse move otherwise. Cleared when displays change.
    private static var cachedScreen: NSScreen??
    static func screenChanged() { cachedScreen = nil }
    static func screen() -> NSScreen? {
        if let c = cachedScreen { return c }
        let s = findScreen(); cachedScreen = .some(s); return s
    }
    private static func findScreen() -> NSScreen? {
        NSScreen.screens.first {
            guard let id = $0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { return false }
            return CGDisplayIsBuiltin(id.uint32Value) != 0
        } ?? NSScreen.main
    }
    static let size = NSSize(width: 420, height: 200)
    static func left(_ p: PortState) -> Bool { !p.location.hasPrefix("right") && p.location != "sd" }
    static func frame(_ p: PortState) -> NSRect? {
        guard let s = screen() else { return nil }
        let l = p.location
        // The ports are at the back of the case, so at the bottom of the screen near the hinge.
        // If the location is unknown, stack by number to avoid overlap.
        // The SD slot is at the front right, so lower than the right USB-C port.
        let dy: CGFloat = l == "sd" ? 20 : l == "magsafe" ? 230 : l.hasSuffix("back") ? 150 : l.hasSuffix("front") ? 70 : l == "left" || l == "right" ? 110 : 70 + 80 * CGFloat(p.number - 1)
        // The window is taller than the card so a device list fits; keep its centre where it was.
        return NSRect(origin: NSPoint(x: left(p) ? s.frame.minX : s.frame.maxX - size.width, y: s.frame.minY + dy - (size.height - 100) / 2), size: size)
    }
    /// Narrow strip along the edge that reveals the display.
    static func edge(_ p: PortState) -> NSRect? {
        guard let f = frame(p) else { return nil }
        return NSRect(x: left(p) ? f.minX - 1 : f.maxX - 5, y: f.midY - 35, width: 6, height: 70)
    }
    /// Visible card (excluding the empty part of the window).
    func card(_ p: PortState) -> NSRect? {
        guard let f = Self.frame(p), let w = panels[p.number] else { return nil }
        let fit = (w.contentView as? NSHostingView<Card>)?.fittingSize ?? NSSize(width: 300, height: 108)
        let cw = min(f.width, fit.width), ch = max(80, min(f.height, fit.height))
        return NSRect(x: Self.left(p) ? f.minX - 1 : f.maxX - cw, y: f.midY - ch / 2, width: cw + 1, height: ch)
    }
    func visible(_ n: Int) -> Bool { panels[n] != nil }
    func hideSoon(_ n: Int, _ t: Double) {
        timers[n]?.invalidate()
        timers[n] = Timer.scheduledTimer(withTimeInterval: t, repeats: false) { _ in MainActor.assumeIsolated { self.hide(n) } }
    }
    func show(_ p: PortState, settled: Bool, seconds: Double = 4, interactive: Bool = false) {
        guard let target = Self.frame(p) else { return }
        let left = Self.left(p), size = Self.size
        let end = target.origin
        let fresh = panels[p.number] == nil
        let w = panels[p.number] ?? {
            let w = NSPanel(contentRect: NSRect(origin: end, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            w.isOpaque = false; w.backgroundColor = .clear; w.hasShadow = false
            w.level = .statusBar; w.ignoresMouseEvents = true; w.hidesOnDeactivate = false
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            panels[p.number] = w; return w
        }()
        // Clickable only while hovered (eject); otherwise clicks pass through.
        w.ignoresMouseEvents = !interactive
        if fresh { born[p.number] = Date() }
        w.contentView = CardHost(rootView: Card(p: p, settled: settled, left: left, interactive: interactive,
                                                decor: Self.decor, since: born[p.number] ?? Date()))
        if fresh {
            w.setFrame(NSRect(origin: NSPoint(x: end.x + (left ? -24 : 24), y: end.y), size: size), display: true)
            w.alphaValue = 0
        }
        w.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { c in
            c.duration = 0.3; c.timingFunction = CAMediaTimingFunction(name: .easeOut)
            w.animator().alphaValue = 1
            w.animator().setFrame(NSRect(origin: end, size: size), display: true)
        }
        timers[p.number]?.invalidate()
        let n = p.number
        timers[n] = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { _ in
            MainActor.assumeIsolated { self.hide(n) }
        }
        if fresh { syncHints(lastPorts) }
    }
    func hide(_ n: Int) {
        timers[n]?.invalidate()
        guard let w = panels.removeValue(forKey: n) else { return }
        syncHints(lastPorts)
        NSAnimationContext.runAnimationGroup({ c in c.duration = 0.35; w.animator().alphaValue = 0 },
                                             completionHandler: { MainActor.assumeIsolated { w.orderOut(nil) } })
    }
}

@MainActor final class Delegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var item: NSStatusItem!
    let overlay = Overlay()
    var ports: [PortState] = []
    var connectedAt: [Int: Date] = [:]
    var shown: [Int: String] = [:]
    var pending = false
    var notify: IONotificationPortRef?
    var iters: [io_iterator_t] = []

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu(); menu.delegate = self; item.menu = menu
        ports = Hardware.scan(); icon()
        if UserDefaults.standard.object(forKey: "firstRun") == nil { UserDefaults.standard.set(Date(), forKey: "firstRun") }
        listen()
        // Tracks only the mouse position; does not intercept events.
        NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged]) { [weak self] _ in
            MainActor.assumeIsolated { self?.mouse(NSEvent.mouseLocation) }
        }
        // Drives appearing or leaving change the names and the warning; rescan right away.
        let ws = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didMountNotification, NSWorkspace.didUnmountNotification, NSWorkspace.didRenameVolumeNotification] {
            ws.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.soon() } }
        }
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { Overlay.screenChanged(); self?.soon() }
        }
        schedule()
        Update.start { [weak self] in self?.held.isEmpty ?? true && Eject.busy == 0 }
        if CommandLine.arguments.contains("--demo") { showAll() }
        if CommandLine.arguments.contains("--demo-hover") { for p in ports where p.active { overlay.show(p, settled: true, seconds: 8, interactive: true) } }
    }
    func listen() {
        notify = IONotificationPortCreate(kIOMainPortDefault)
        CFRunLoopAddSource(CFRunLoopGetMain(), IONotificationPortGetRunLoopSource(notify!).takeUnretainedValue(), .commonModes)
        let cb: IOServiceMatchingCallback = { ctx, it in
            while case let e = IOIteratorNext(it), e != 0 { IOObjectRelease(e) }
            MainActor.assumeIsolated { Unmanaged<Delegate>.fromOpaque(ctx!).takeUnretainedValue().soon() }
        }
        // IOMedia: SD cards and drives; IOThunderboltSwitch: Thunderbolt devices.
        for c in ["IOUSBHostDevice", "IOPortTransportComponentCCUSBPDSOPp", "IOPortTransportState", "IOPortFeaturePowerSource",
                  "IOMedia", "IOThunderboltSwitch"] {
            for k in [kIOFirstMatchNotification, kIOTerminatedNotification] {
                var it: io_iterator_t = 0
                guard IOServiceAddMatchingNotification(notify, k, IOServiceMatching(c), cb, Unmanaged.passUnretained(self).toOpaque(), &it) == KERN_SUCCESS else { continue }
                while case let e = IOIteratorNext(it), e != 0 { IOObjectRelease(e) }
                iters.append(it)
            }
        }
    }
    /// Fast while a port is settling after a plug-in, slow fallback otherwise; IOKit and mount
    /// notifications trigger a scan immediately, so the slow timer only catches missed changes.
    var tick: Timer?
    func schedule() {
        let interval: TimeInterval = connectedAt.isEmpty ? 5 : 1
        if let t = tick, t.isValid, t.timeInterval == interval { return }
        tick?.invalidate()
        let t = Timer(timeInterval: interval, repeats: true) { _ in MainActor.assumeIsolated { self.refresh() } }
        t.tolerance = interval * 0.3; RunLoop.main.add(t, forMode: .common); tick = t
    }
    func soon() {
        if pending { return }; pending = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { MainActor.assumeIsolated { self.pending = false; self.refresh() } }
    }
    func refresh() {
        let now = Hardware.scan()
        for var p in now {
            let old = ports.first { $0.number == p.number }
            if !p.active { if connectedAt.removeValue(forKey: p.number) != nil || old?.active == true { overlay.hide(p.number); shown[p.number] = nil; held.remove(p.number) }; continue }
            if old?.active != true || old?.uuid != p.uuid { connectedAt[p.number] = Date(); shown[p.number] = nil; plugged() }
            // Keep updating for 8 s after plugging in, then only in the menu.
            guard let t = connectedAt[p.number] else { continue }
            let age = Date().timeIntervalSince(t)
            let settled = age > 3
            // Type-C is briefly selected first (5 V, 15 W); USB-PD follows after ~0.5 s. Don't show it until then;
            // pure 5 V chargers still appear after the settling period.
            if !settled, p.charger?.pd == false { p.charger = nil }
            let key = "\(p.speedText ?? "")|\(p.verdict ?? "")|\(p.detail)|\(settled || p.speedText != nil)"
            if shown[p.number] != key, !held.contains(p.number) { shown[p.number] = key; overlay.show(p, settled: settled) }
            if age > 8 { connectedAt[p.number] = nil }
        }
        ports = now; icon(); overlay.syncHints(ports); schedule()
    }
    func icon() {
        let slow = ports.contains { $0.active && $0.slowStorage }
        // Custom icon: USB-C port. Slow = small dot, not a warning triangle.
        // Width only includes the dot area when the dot is shown (#10: empty space on the right).
        let img = NSImage(size: NSSize(width: slow ? 24 : 19, height: 16), flipped: false) { _ in
            NSColor.black.set()
            let port = NSBezierPath(roundedRect: NSRect(x: 1, y: 4, width: 17, height: 8), xRadius: 4, yRadius: 4)
            port.lineWidth = 1.5; port.stroke()
            NSBezierPath(roundedRect: NSRect(x: 5, y: 7.1, width: 9, height: 1.8), xRadius: 0.9, yRadius: 0.9).fill()
            if slow { NSBezierPath(ovalIn: NSRect(x: 19, y: 10.5, width: 4.5, height: 4.5)).fill() }
            return true
        }
        img.isTemplate = true
        img.accessibilityDescription = slow ? L("CablePeek: langsame Verbindung", "CablePeek: slow connection", "CablePeek：低速连接") : "CablePeek"
        item.button?.image = img
    }
    var dwell: (port: Int, timer: Timer)?
    var held: Set<Int> = []
    var poll: Timer?
    func mouse(_ m: NSPoint) {
        // Most moves are nowhere near an edge or a card: nothing to do.
        if held.isEmpty, dwell == nil, !overlay.anyVisible {
            guard let s = Overlay.screen()?.frame, m.x <= s.minX + 8 || m.x >= s.maxX - 8 else { return }
        }
        var over: Int?
        for p in ports where p.active {
            let n = p.number
            if overlay.visible(n), overlay.card(p)?.contains(m) == true {
                if !held.contains(n) { held.insert(n); overlay.show(p, settled: true, seconds: 600, interactive: true) } else { overlay.hideSoon(n, 600) }
            } else if held.remove(n) != nil, overlay.visible(n) { overlay.hideSoon(n, 0.4) }
            if !overlay.visible(n), Overlay.edge(p)?.contains(m) == true { over = n }
        }
        if held.isEmpty { poll?.invalidate(); poll = nil }
        else if poll == nil {
            poll = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { _ in
                MainActor.assumeIsolated { self.mouse(NSEvent.mouseLocation) }
            }
        }
        if over == dwell?.port { return }
        dwell?.timer.invalidate(); dwell = nil
        guard let n = over else { return }
        // Wait briefly so simply passing by doesn't trigger anything.
        dwell = (n, Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
            MainActor.assumeIsolated {
                self.dwell = nil
                guard let p = Hardware.scan().first(where: { $0.number == n && $0.active }),
                      Overlay.edge(p)?.contains(NSEvent.mouseLocation) == true else { return }
                self.held.insert(n)
                self.overlay.show(p, settled: true, seconds: 600, interactive: true)
                self.mouse(NSEvent.mouseLocation)
            }
        })
    }
    @objc func showAll() { for p in Hardware.scan() where p.active { overlay.show(p, settled: true, seconds: 8) } }
    @objc func edgeHints() { Overlay.hintsOn.toggle(); overlay.syncHints(ports) }
    @objc func login() {
        do { if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() } else { try SMAppService.mainApp.register() } }
        catch { NSAlert(error: error).runModal() }
    }
    // Asks once for a coffee, never again. Best moment: right after CablePeek found something slow
    // (cable, charger, display), from the second day on. Otherwise after a week and a few plug-ins.
    func plugged() {
        let d = UserDefaults.standard
        if d.bool(forKey: "coffeeAsked") { return }
        if d.object(forKey: "firstRun") == nil { d.set(Date(), forKey: "firstRun") }
        d.set(d.integer(forKey: "plugs") + 1, forKey: "plugs")
        guard let first = d.object(forKey: "firstRun") as? Date else { return }
        let days = Date().timeIntervalSince(first) / 86400
        // Wait until the card has settled, then look whether it showed a problem.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { MainActor.assumeIsolated {
            if d.bool(forKey: "coffeeAsked") { return }
            let helped = Hardware.scan().contains { p in
                p.active && (p.verdict != nil || p.cableLimit != nil || (p.main == nil && !p.isThunderbolt && p.charger?.pd == false))
            }
            guard (helped && days > 1) || (days > 7 && d.integer(forKey: "plugs") >= 5) else { return }
            d.set(true, forKey: "coffeeAsked")
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { MainActor.assumeIsolated { self.askCoffee(helped: helped) } }
        } }
    }
    func askCoffee(helped: Bool) {
        let a = NSAlert()
        a.messageText = helped
            ? L("Schön, dass CablePeek das gefunden hat.", "Glad CablePeek caught that.", "很高兴 CablePeek 帮你发现了问题。")
            : L("Du nutzt CablePeek seit einer Woche.", "You've been using CablePeek for a week.", "你已使用 CablePeek 一周。")
        a.informativeText = L("CablePeek ist kostenlos, ohne Werbung und ohne Tracking. Wenn es dir hilft, kannst du mir einen Kaffee spendieren. Ich frage nur dieses eine Mal.",
                              "CablePeek is free, with no ads and no tracking. If it helps, you can buy me a coffee. I'll only ask this once.",
                              "CablePeek 免费，没有广告，也不追踪。如果它帮到了你，可以请我喝杯咖啡。我只问这一次。")
        a.addButton(withTitle: L("Kaffee spendieren", "Buy me a coffee", "请我喝杯咖啡"))
        a.addButton(withTitle: L("Nein danke", "No thanks", "不用了，谢谢"))
        NSApp.activate(ignoringOtherApps: true)
        if a.runModal() == .alertFirstButtonReturn { coffee() }
    }
    /// Text for bug reports: same as --dump, plus app, macOS and Mac model. No serials, no file names beyond volume names.
    static func diagnostics() -> String {
        var size = 0; sysctlbyname("hw.model", nil, &size, nil, 0)
        var m = [CChar](repeating: 0, count: max(size, 1)); sysctlbyname("hw.model", &m, &size, nil, 0)
        let model = String(decoding: m.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
        let screens = NSScreen.screens.map { "\(Int($0.frame.width))x\(Int($0.frame.height))" }.joined(separator: ", ")
        var out = "CablePeek \(Update.current) · macOS \(ProcessInfo.processInfo.operatingSystemVersionString) · \(model) · screens \(screens)\n"
        for p in Hardware.scan() {
            let at: String = Overlay.edge(p).map { "\(Int($0.midX)),\(Int($0.midY))" } ?? "-"
            let cable: String = p.cable.map { c in
                "\(c.speed) \(c.watts)W \(c.active ? "active" : "passive")" + (c.metres.map { " ~\($0)m" } ?? "") + (c.vendorID.map { String(format: " vid %04x", $0) } ?? "")
            } ?? "no chip"
            let charge: String = p.charger.map { "\(p.chargeText ?? "") (max \($0.maxWatts) W)" } ?? "no charge"
            let tb: String = (p.tbBps.map { "| TB \(PortState.fmt($0)) \(p.tbName)" } ?? "") + (p.screen.map { " | screen \($0.w)x\($0.h) \($0.hz)/\($0.best) Hz" } ?? "")
            let parts: [String] = [p.place, "#\(p.number)", at, p.active ? "active" : "empty", p.speedText ?? "-", "|", p.detail, "|", p.verdict ?? "-", "|", cable, "|", charge, "|", p.transports.joined(separator: ","), tb]
            out += parts.joined(separator: " ") + "\n"
            for d in p.devices { out += "    \(String(format: "%08x", d.loc))\(d.hub ? " hub" : "") \(d.name) \(PortState.fmt(d.bps))\n" }
        }
        return out
    }
    @objc func copyDiagnostics() {
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(Self.diagnostics(), forType: .string)
        let a = NSAlert(); a.messageText = L("Diagnose kopiert", "Diagnostics copied", "已复制诊断信息")
        a.informativeText = L("Füge sie in ein GitHub-Issue ein. Sie enthält die Ports, Gerätenamen und dein Mac-Modell, keine Seriennummern.",
                              "Paste it into a GitHub issue. It contains the ports, device names and your Mac model, no serial numbers.",
                              "请将诊断信息粘贴到 GitHub Issue 中。内容包括端口、设备名称和 Mac 型号，不含序列号。")
        a.addButton(withTitle: L("Issue öffnen", "Open issue", "打开 GitHub Issue"))
        a.addButton(withTitle: L("OK", "OK", "好"))
        NSApp.activate(ignoringOtherApps: true)
        if a.runModal() == .alertFirstButtonReturn { NSWorkspace.shared.open(URL(string: "https://github.com/diegobruegger-prog/cablepeek/issues/new")!) }
    }
    @objc func coffee() { NSWorkspace.shared.open(URL(string: "https://buymeacoffee.com/diegoespresso")!) }
    @objc func autoUpdate() { Update.enabled.toggle() }
    @objc func updates() {
        Task {
            let a = NSAlert()
            do {
                if try await Update.run(idle: { self.held.isEmpty && Eject.busy == 0 }) { return }
                a.messageText = L("CablePeek \(Update.current) ist aktuell.", "CablePeek \(Update.current) is up to date.", "CablePeek \(Update.current) 已是最新版本。")
            } catch {
                a.messageText = L("Update nicht möglich.", "Could not update.", "无法更新。")
                a.informativeText = L("Du kannst die neueste Version von der Website laden.", "You can get the latest version from the website.",
                                      "你可以从网站下载最新版本。")
                a.addButton(withTitle: L("Seite öffnen", "Open page", "打开网页"))
                a.addButton(withTitle: L("Abbrechen", "Cancel", "取消"))
                NSApp.activate(ignoringOtherApps: true)
                if a.runModal() == .alertFirstButtonReturn { NSWorkspace.shared.open(Update.page) }
                return
            }
            NSApp.activate(ignoringOtherApps: true); a.runModal()
        }
    }
    func menuNeedsUpdate(_ m: NSMenu) {
        m.removeAllItems()
        ports = Hardware.scan(); icon()
        let separator = L(": ", ": ", "：")
        for p in ports {
            let status = p.active ? (p.speedText ?? L("keine Daten", "no data", "暂无数据")) : L("frei", "empty", "未连接")
            let i = NSMenuItem(title: "\(p.place)\(separator)\(status)", action: nil, keyEquivalent: "")
            if p.active {
                let sub = NSMenu()
                for d in p.devices {
                    let volumes = d.volumes.isEmpty ? "" : " (\(d.volumes.joined(separator: ", ")))"
                    let speed = p.sdMBs != nil ? "\(p.speedText!) (\(p.sdMode))" : PortState.fmt(d.bps)
                    sub.addItem(withTitle: "\(d.name)\(volumes)\(separator)\(speed)", action: nil, keyEquivalent: "")
                }
                if let c = p.charger, let charge = p.chargeText {
                    let limit = c.maxWatts > c.watts ? L(", Netzteil bis \(c.maxWatts) W", ", charger up to \(c.maxWatts) W",
                                                         "，充电器最高 \(c.maxWatts) W") : ""
                    sub.addItem(withTitle: L("Laden", "Charging", "充电功率") + separator + charge + limit, action: nil, keyEquivalent: "")
                }
                if p.sdMBs == nil {
                    let chip = p.cable.map { L("Kabelchip", "Cable chip", "线缆芯片") + separator + "\($0.speed), \($0.watts) W, \($0.extra)" }
                    sub.addItem(withTitle: chip ?? L("Kein Kabelchip gefunden", "No cable chip found", "未检测到线缆芯片"), action: nil, keyEquivalent: "")
                }
                if let v = p.verdict { sub.addItem(withTitle: v, action: nil, keyEquivalent: "") }
                i.submenu = sub
            }
            m.addItem(i)
        }
        // External displays, also those on HDMI: refresh rate, and a hint when it is set lower than possible.
        for sc in Hardware.screens() {
            let i = NSMenuItem(title: "\(sc.name)\(separator)\(sc.hz) Hz", action: nil, keyEquivalent: "")
            let sub = NSMenu()
            sub.addItem(withTitle: "\(sc.w) × \(sc.h) · \(sc.hz) Hz", action: nil, keyEquivalent: "")
            if sc.slow { sub.addItem(withTitle: sc.advice, action: nil, keyEquivalent: "") }
            i.submenu = sub; m.addItem(i)
        }
        m.addItem(.separator())
        m.addItem(withTitle: L("Anzeigen", "Show now", "显示连接卡片"), action: #selector(showAll), keyEquivalent: "").target = self
        let l = m.addItem(withTitle: L("Beim Anmelden starten", "Launch at login", "登录时启动"), action: #selector(login), keyEquivalent: ""); l.target = self
        l.state = SMAppService.mainApp.status == .enabled ? .on : .off
        let u = m.addItem(withTitle: L("Automatische Updates", "Automatic updates", "自动更新"), action: #selector(autoUpdate), keyEquivalent: ""); u.target = self
        u.state = Update.enabled ? .on : .off
        let h = m.addItem(withTitle: L("Markierung am Rand zeigen", "Show edge markers", "显示屏幕边缘标记"), action: #selector(edgeHints), keyEquivalent: ""); h.target = self
        h.state = Overlay.hintsOn ? .on : .off
        let check = L("Nach Updates suchen (du hast \(Update.current))", "Check for updates (you have \(Update.current))",
                      "检查更新（当前版本 \(Update.current)）")
        m.addItem(withTitle: check, action: #selector(updates), keyEquivalent: "").target = self
        m.addItem(withTitle: L("Diagnose kopieren", "Copy diagnostics", "复制诊断信息"), action: #selector(copyDiagnostics), keyEquivalent: "").target = self
        m.addItem(withTitle: L("Kaffee spendieren", "Buy me a coffee", "请我喝杯咖啡"), action: #selector(coffee), keyEquivalent: "").target = self
        m.addItem(withTitle: L("Beenden", "Quit", "退出"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }
}

@main struct Main {
    @MainActor static func main() {
        if let i = CommandLine.arguments.firstIndex(of: "--animations-video"), i + 1 < CommandLine.arguments.count { AnimVideo.run(CommandLine.arguments[i + 1]); return }
        if CommandLine.arguments.contains("--dump") {
            print(Delegate.diagnostics(), terminator: "")
            return
        }
        let d = Delegate(); NSApplication.shared.delegate = d
        NSApplication.shared.setActivationPolicy(.accessory)
        withExtendedLifetime(d) { NSApplication.shared.run() }
    }
}
