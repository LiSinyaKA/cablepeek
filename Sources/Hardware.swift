import Foundation
import IOKit
import AppKit

private let preferredLanguage = Locale.Language(identifier: Locale.preferredLanguages.first ?? "en")

func L(_ de: String, _ en: String, _ zhHans: String) -> String {
    switch preferredLanguage.languageCode?.identifier {
    case "de": return de
    case "zh" where preferredLanguage.script?.identifier == "Hans": return zhHans
    case let c? where Extra.langs.contains(c): return Extra.translate(en, c)
    default: return en
    }
}

struct Cable {
    var speed: String; var bps: Double; var watts: Int
    var active = false
    /// Rough length in metres from the passive cable's signal latency (about 1 m per 10 ns); nil if unknown.
    var metres: Int?
    var vendorID: UInt16?
    /// Extra chip details for the menu, e.g. "passive, about 1 m".
    var extra: String {
        var parts = [active ? L("aktiv", "active", "有源") : L("passiv", "passive", "无源")]
        if let m = metres { parts.append(m > 7 ? L("über 7 m", "over 7 m", "超过 7 米") : L("etwa \(m) m", "about \(m) m", "约 \(m) 米")) }
        return parts.joined(separator: L(", ", ", ", "，"))
    }
}
/// Negotiated charging contract (USB-PD) and the charger's total power offering.
struct Charger { var watts: Int; var volts: Double; var maxWatts: Int; var pd: Bool }
/// External display: current refresh rate and the best one it offers at the same resolution.
struct Screen: Equatable {
    var name: String; var w: Int; var h: Int; var hz: Int; var best: Int
    /// Set lower than the display can do at this resolution.
    var slow: Bool { best > hz + 1 }
    var advice: String {
        L("Kann \(best) Hz. In Systemeinstellungen > Displays umstellen", "Can do \(best) Hz. Change it in System Settings > Displays",
          "可达 \(best) Hz，请在“系统设置 > 显示器”中更改")
    }
}
struct Device: Equatable { var name: String; var bps: Double; var volumes: [String]; var loc: UInt32; var hub = false }
struct PortState {
    var number: Int
    var active = false
    var uuid = ""
    var location = ""   // e.g. left-back, left-front, right; empty = unknown
    var magsafe = false
    /// SD slot: bus speed of the negotiated card mode in MB/s and the mode itself (e.g. SDR104).
    var sdMBs: Double?
    /// Thunderbolt: negotiated link speed to the first device and its name.
    var tbBps: Double?
    var tbName = ""
    var sdMode = ""
    var place: String {
        if magsafe { return "MagSafe" }
        if sdMBs != nil || location == "sd" { return L("SD-Karte", "SD card", "SD 卡") }
        if location.isEmpty { return L("Port \(number)", "Port \(number)", "端口 \(number)") }
        let t = ["left": L("links", "left", "左侧"), "right": L("rechts", "right", "右侧"),
                 "back": L("hinten", "back", "后方"), "front": L("vorne", "front", "前方"),
                 "middle": L("Mitte", "middle", "中部")]
        let s = location.split(separator: "-").map { t[String($0)] ?? String($0) }.joined(separator: L(" ", " ", ""))
        return s.prefix(1).uppercased() + s.dropFirst()
    }
    var transports: [String] = []
    var cable: Cable?
    var charger: Charger?
    var devices: [Device] = []
    var screen: Screen?
    var chargeText: String? {
        charger.map { c in
            let v = c.volts.rounded() == c.volts ? "\(Int(c.volts)) V" : String(format: "%.1f V", c.volts)
            return "\(c.watts) W · \(v)"
        }
    }

    var isThunderbolt: Bool { transports.contains("CIO") }
    /// The fastest device connected directly to the port counts; hubs often have slower peripherals behind them.
    var main: Device? {
        let storage = devices.filter { !$0.volumes.isEmpty }
        return (storage.isEmpty ? devices : storage).min { a, b in
            storage.isEmpty ? a.bps > b.bps : a.bps < b.bps
        }
    }
    /// Everything behind a hub or dock, without the hubs themselves, in plug order.
    var listed: [Device] { devices.filter { !$0.hub }.sorted { $0.loc < $1.loc } }
    var slowStorage: Bool { sdMBs == nil && (main.map { !$0.volumes.isEmpty && $0.bps < 1e9 }) ?? false }
    var speedText: String? {
        if let s = sdMBs { return "\(Int(s.rounded())) MB/s" }
        if let m = main { return Self.fmt(m.bps) }
        if let s = screen, !isThunderbolt { return "\(s.hz) Hz" }
        if isThunderbolt { return tbBps.map(Self.fmt) ?? "Thunderbolt" }
        if let c = charger { return "\(c.watts) W" }
        return nil
    }
    static func fmt(_ bps: Double) -> String {
        bps >= 1e9 ? "\(Int((bps / 1e9).rounded())) Gb/s" : "\(Int((bps / 1e6).rounded())) Mb/s"
    }
    /// Approximate maximum speeds in MB/s after protocol overhead.
    static func realMBs(_ bps: Double) -> Double {
        switch bps { case 2e10...: return 2000; case 1e10...: return 1000; case 5e9...: return 430
        case 4e8...: return 40; default: return bps / 8e6 * 0.7 }
    }
    static func copyTime(_ bps: Double) -> String { duration(100_000 / realMBs(bps)) }
    static func duration(_ s: Double) -> String {
        if s < 90 { return "\(Int(s)) \(L("s", "s", "秒"))" }
        if s < 5400 { return "\(Int((s / 60).rounded())) \(L("min", "min", "分钟"))" }
        return String(format: "%.1f %@", s / 3600, L("h", "h", "小时"))
    }
    var detail: String {
        // SD: bus limit minus about 10% for protocol overhead; the card itself may be slower.
        if let s = sdMBs, let m = main {
            let who = m.volumes.isEmpty ? m.name : m.volumes.joined(separator: ", ")
            let time = Self.duration(100_000 / (s * 0.9))
            return L("SD-Karte · \(who) · 100 GB ab \(time)", "SD card · \(who) · 100 GB in about \(time)",
                     "SD 卡 · \(who) · 传输 100 GB 约需 \(time)")
        }
        let charging = charger.map { L(" · lädt mit \($0.watts) W", " · charging at \($0.watts) W", " · 充电功率 \($0.watts) W") } ?? ""
        if let m = main {
            let who = m.volumes.isEmpty ? m.name : m.volumes.joined(separator: ", ")
            if m.volumes.isEmpty { return who + charging }
            let time = Self.copyTime(m.bps)
            return L("\(who) · 100 GB ab \(time)", "\(who) · 100 GB in about \(time)", "\(who) · 传输 100 GB 约需 \(time)") + charging
        }
        if let s = screen, !isThunderbolt { return "\(s.name) · \(s.w) × \(s.h)" + charging }
        if isThunderbolt, tbBps != nil { return "Thunderbolt" + (tbName.isEmpty ? "" : " · \(tbName)") + charging }
        if isThunderbolt { return L("Thunderbolt / USB4 verbunden", "Thunderbolt / USB4 connected", "已连接 Thunderbolt / USB4") + charging }
        // As with devices, show only the name; voltage and the charger's maximum are in the menu.
        // MagSafe is only the cable; behind it is a regular USB-C charger, either PD or a slower one.
        if let c = charger {
            let kind = c.pd ? L("PD-Netzteil", "PD charger", "PD 充电器") : L("Langsames Netzteil", "Slow charger", "低速充电器")
            if let w = cableLimit { return kind + L(" · Kabel begrenzt auf \(w) W", " · cable limits it to \(w) W", " · 线缆将功率限制在 \(w) W") }
            return magsafe ? "MagSafe · " + kind : kind
        }
        if let c = cable {
            return L("Nur Kabel oder Strom · Kabel bis \(c.speed)", "Cable or power only · cable up to \(c.speed)",
                     "仅连接线缆或电源 · 线缆最高支持 \(c.speed)")
        }
        return L("Kein Datengerät erkannt", "No data device detected", "未检测到数据设备")
    }
    /// The cable's chip allows less power than the charger offers, and the contract sits at that limit.
    var cableLimit: Int? {
        guard !magsafe, let c = charger, let cb = cable, c.maxWatts > cb.watts, c.watts >= cb.watts - 2 else { return nil }
        return cb.watts
    }
    var verdict: String? {
        if main == nil, let s = screen, s.slow { return s.advice }
        guard slowStorage, let m = main else { return nil }
        if let c = cable, c.bps <= m.bps { return L("Das Kabel kann nur USB 2", "This cable is USB 2 only", "此线缆仅支持 USB 2") }
        if let c = cable, c.bps > 1e9 {
            return L("Kabel kann mehr. Stecker oder Gerät prüfen", "Cable can do more. Check plug or device", "线缆支持更高速率，请检查插头或设备")
        }
        return L("Bremse: Kabel, Stecker oder Gerät", "Bottleneck: cable, plug or device", "可能的瓶颈：线缆、插头或设备")
    }
}

enum Hardware {
    static let magsafeBase = 100
    static func prop(_ e: io_registry_entry_t, _ k: String) -> Any? {
        IORegistryEntryCreateCFProperty(e, k as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
    }
    static func each(_ cls: String, _ f: (io_registry_entry_t) -> Void) {
        var it: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching(cls), &it) == KERN_SUCCESS else { return }
        defer { IOObjectRelease(it) }
        while case let e = IOIteratorNext(it), e != 0 { f(e); IOObjectRelease(e) }
    }
    static func decode(_ vdos: [Data], type: Int) -> Cable? {
        guard vdos.count > 3, type == 3 || type == 4, vdos[3].count >= 4 else { return nil }
        let v = vdos[3].prefix(4).enumerated().reduce(UInt32(0)) { $0 | UInt32($1.element) << (8 * UInt32($1.offset)) }
        let speeds: [(String, Double)] = [("480 Mb/s", 4.8e8), ("5 Gb/s", 5e9), ("10 Gb/s (USB4: 20)", 1e10), ("40 Gb/s", 4e10), ("80 Gb/s", 8e10)]
        let i = Int(v & 7); guard i < speeds.count else { return nil }
        let amps = (v >> 5) & 3 == 2 ? 5 : 3
        let maxV = (v >> 9) & 3
        // Cable VDO bits 16..13: latency. For passive cables 1 = under 10 ns (~1 m) … 7 = 60-70 ns, 8 = over 70 ns.
        let latency = Int((v >> 13) & 0xF)
        let header = vdos[0].count >= 2 ? UInt16(vdos[0][vdos[0].startIndex]) | UInt16(vdos[0][vdos[0].startIndex + 1]) << 8 : nil
        return Cable(speed: speeds[i].0, bps: speeds[i].1, watts: amps == 5 && maxV == 3 ? 240 : amps * 20,
                     active: type == 4, metres: type == 3 && (1...8).contains(latency) ? latency : nil,
                     vendorID: header.flatMap { $0 == 0 ? nil : $0 })
    }
    static func mounts() -> [String: String] {
        var p: UnsafeMutablePointer<statfs>?
        let n = getmntinfo(&p, MNT_NOWAIT)
        var r: [String: String] = [:]
        for i in 0..<Int(n) {
            var s = p![i]
            let from = withUnsafeBytes(of: &s.f_mntfromname) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
            let on = withUnsafeBytes(of: &s.f_mntonname) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
            if on.hasPrefix("/Volumes/") { r[(from as NSString).lastPathComponent] = (on as NSString).lastPathComponent }
        }
        return r
    }
    /// Only drives under this device; deeper USB devices (hubs) count as devices themselves.
    static func volumes(_ e: io_registry_entry_t, _ m: [String: String]) -> [String] {
        var out: [String] = []
        func walk(_ e: io_registry_entry_t) {
            var it: io_iterator_t = 0
            guard IORegistryEntryGetChildIterator(e, kIOServicePlane, &it) == KERN_SUCCESS else { return }
            defer { IOObjectRelease(it) }
            while case let c = IOIteratorNext(it), c != 0 {
                if IOObjectConformsTo(c, "IOUSBHostDevice") == 0 {
                    if IOObjectConformsTo(c, "IOMedia") != 0, let b = prop(c, "BSD Name") as? String, let v = m[b], !out.contains(v) { out.append(v) }
                    walk(c)
                }
                IOObjectRelease(c)
            }
        }
        walk(e); return out
    }
    /// Apple stores the enclosure position in the port's parent node.
    static func location(_ e: io_registry_entry_t) -> String {
        let o = IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents)
        guard let d = IORegistryEntrySearchCFProperty(e, kIOServicePlane, "port-location" as CFString, kCFAllocatorDefault, o) as? Data else { return "" }
        return String(decoding: d.prefix { $0 != 0 }, as: UTF8.self).lowercased()
    }
    static let sdBase = 200
    /// Built-in SD slot. Old card values remain when no card is present, so read only while connected.
    static func sd(_ e: io_registry_entry_t, _ ports: inout [Int: PortState]) {
        let n = sdBase + ((prop(e, "PortNumber") as? NSNumber)?.intValue ?? 1)
        var p = PortState(number: n)
        p.location = "sd"
        p.active = (prop(e, "ConnectionActive") as? Bool ?? false) && (prop(e, "Card Present") as? Bool ?? false)
        p.uuid = prop(e, "ConnectionUUID") as? String ?? ""
        if p.active, let mhz = (prop(e, "Calculated Clock Frequency (MHz)") as? NSNumber)?.doubleValue, mhz > 0 {
            let width = (prop(e, "Bus Width") as? NSNumber)?.doubleValue ?? 4
            let mode = (prop(e, "Speed Mode") as? String ?? "").replacingOccurrences(of: "UHS: ", with: "")
            // MB/s = clock × data lines / 8; DDR transfers data twice per clock.
            let mbs = mhz * width / 8 * (mode.contains("DDR") ? 2 : 1)
            let info = prop(e, "Card Characteristics") as? [String: Any]
            let name = (info?["Product Name"] as? String).map { "SD \($0)" } ?? L("SD-Karte", "SD card", "SD 卡")
            p.sdMBs = mbs; p.sdMode = mode
            p.devices = [Device(name: name, bps: mbs * 8e6, volumes: volumes(e, mounts()), loc: 0)]
        }
        ports[n] = p
    }
    /// Thunderbolt speed per port. Device switches (Depth 1) exist only when a device is connected;
    /// their upstream port knows the negotiated speed. Encoding follows the USB4 specification:
    /// Current Link Speed 0x8 = 10, 0x4 = 20, 0x2 = 40 Gb/s per lane; Width 2 = two lanes bonded.
    /// Not verified on real hardware (26.11.2026): unknown values fall back to "Thunderbolt".
    static func thunderbolt() -> [(socket: Int?, bps: Double, name: String)] {
        var r: [(socket: Int?, bps: Double, name: String)] = []
        each("IOThunderboltSwitch") { sw in
            guard (prop(sw, "Depth") as? NSNumber)?.intValue == 1,
                  let up = (prop(sw, "Upstream Port Number") as? NSNumber)?.intValue else { return }
            var it: io_iterator_t = 0
            guard IORegistryEntryGetChildIterator(sw, kIOServicePlane, &it) == KERN_SUCCESS else { return }
            defer { IOObjectRelease(it) }
            while case let c = IOIteratorNext(it), c != 0 {
                defer { IOObjectRelease(c) }
                // Lane adapters come in pairs (1+2, 3+4). macOS may hide the upstream one and report the
                // bonded link on its partner, e.g. ThinkPad Thunderbolt 3 Dock: no port 1, port 2 = 20 Gb/s x2.
                guard IOObjectConformsTo(c, "IOThunderboltPort") != 0, let pn = (prop(c, "Port Number") as? NSNumber)?.intValue,
                      (pn + 1) / 2 == (up + 1) / 2,
                      let sp = (prop(c, "Current Link Speed") as? NSNumber)?.intValue,
                      let w = (prop(c, "Current Link Width") as? NSNumber)?.intValue, w == 1 || w == 2 else { continue }
                let lane: Double = [0x8: 10e9, 0x4: 20e9, 0x2: 40e9][sp] ?? 0
                guard lane > 0 else { continue }
                let o = IOOptionBits(kIORegistryIterateRecursively | kIORegistryIterateParents)
                let socket = (IORegistryEntrySearchCFProperty(sw, kIOServicePlane, "Socket ID" as CFString, kCFAllocatorDefault, o) as? String).flatMap { Int($0) }
                let name = [prop(sw, "Device Vendor Name") as? String, prop(sw, "Device Model Name") as? String].compactMap { $0 }.joined(separator: " ")
                r.append((socket, lane * Double(w), name))
                break   // one entry per device, even if both lanes of the pair report the link
            }
        }
        return r
    }
    /// locationID = bus byte, then one nibble per hub port. a is above d if its path is a prefix of d's.
    static func above(_ a: UInt32, _ d: UInt32) -> Bool {
        guard a >> 24 == d >> 24 else { return false }
        var depth = 0
        while depth < 6, (a >> (20 - 4 * UInt32(depth))) & 0xF != 0 { depth += 1 }
        guard depth > 0 else { return false }
        let mask: UInt32 = 0xFF00_0000 | (0x00FF_FFFF & ~(0x00FF_FFFF >> (4 * UInt32(depth))))
        return a & mask == d & mask && (d >> (20 - 4 * UInt32(depth))) & 0xF != 0
    }
    /// External displays (no built-in, no mirrors) with current and best refresh rate at the same resolution.
    static func screens() -> [Screen] {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16); var n: UInt32 = 0
        guard CGGetOnlineDisplayList(16, &ids, &n) == .success else { return [] }
        return ids.prefix(Int(n)).compactMap { id in
            guard CGDisplayIsBuiltin(id) == 0, CGDisplayMirrorsDisplay(id) == kCGNullDirectDisplay,
                  let m = CGDisplayCopyDisplayMode(id) else { return nil }
            let hz = Int(m.refreshRate.rounded()); guard hz > 0 else { return nil }
            let modes = CGDisplayCopyAllDisplayModes(id, [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary) as? [CGDisplayMode] ?? []
            let best = modes.filter { $0.pixelWidth == m.pixelWidth && $0.pixelHeight == m.pixelHeight }.map { Int($0.refreshRate.rounded()) }.max() ?? hz
            let name = NSScreen.screens.first { ($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value == id }?.localizedName
            return Screen(name: name ?? L("Bildschirm", "Display", "显示器"), w: m.pixelWidth, h: m.pixelHeight, hz: hz, best: max(best, hz))
        }
    }
    static func scan() -> [PortState] {
        var ports: [Int: PortState] = [:]
        each("IOPort") { e in
            if let d = prop(e, "Description") as? String, d.hasPrefix("Port-SD") { sd(e, &ports); return }
            guard let d = prop(e, "Description") as? String, d.hasPrefix("Port-USB-C@") || d.hasPrefix("Port-MagSafe"),
                  let n = (prop(e, "PortNumber") as? NSNumber)?.intValue else { return }
            // MagSafe numbers start at 1; use a separate range to avoid collisions with USB-C.
            let mag = d.hasPrefix("Port-MagSafe")
            var p = PortState(number: mag ? magsafeBase + n : n)
            p.magsafe = mag
            p.active = prop(e, "ConnectionActive") as? Bool ?? false
            p.uuid = prop(e, "ConnectionUUID") as? String ?? ""
            p.transports = prop(e, "TransportsActive") as? [String] ?? []
            // MagSafe has no port-location; it is always at the far back on the left.
            p.location = mag ? "magsafe" : location(e)
            ports[p.number] = p
        }
        each("IOPortTransportComponentCCUSBPDSOPp") { e in
            guard (prop(e, "ParentPortTypeDescription") as? String) == "USB-C",
                  let n = (prop(e, "ParentPortNumber") as? NSNumber)?.intValue,
                  let md = prop(e, "Metadata") as? [String: Any], let v = md["VDOs"] as? [Data] else { return }
            ports[n]?.cable = decode(v, type: (md["Product Type"] as? NSNumber)?.intValue ?? 0)
        }
        // Charging power: count only sources with a negotiated contract; the highest wins.
        // The source is read under its "Power In" parent: on newer Macs (e.g. Mac17,9, macOS 27) it is not a
        // registered service and carries no port properties of its own, so a class match never finds it.
        func source(_ e: io_registry_entry_t, _ type: String, _ pn: Int?) {
            guard type == "USB-C" || type.hasPrefix("MagSafe"), let pn,
                  let win = prop(e, "WinningPowerSourceOption") as? [String: Any],
                  let mw = (win["Max Power (mW)"] as? NSNumber)?.intValue, mw > 0 else { return }
            let n = type.hasPrefix("MagSafe") ? magsafeBase + pn : pn
            let mv = (win["Voltage (mV)"] as? NSNumber)?.doubleValue ?? 0
            let opts = prop(e, "PowerSourceOptions") as? [[String: Any]] ?? []
            let best = opts.compactMap { ($0["Max Power (mW)"] as? NSNumber)?.intValue }.max() ?? mw
            var nm = [CChar](repeating: 0, count: 128); IORegistryEntryGetName(e, &nm)
            // The entry name counts only where the property is missing, so Macs that have it behave as before.
            let pd = (prop(e, "PowerSourceName") as? String).map { $0 == "USB-PD" } ?? String(cString: nm).hasPrefix("USB-PD")
            let c = Charger(watts: Int((Double(mw) / 1000).rounded()), volts: (mv / 100).rounded() / 10, maxWatts: Int((Double(max(best, mw)) / 1000).rounded()), pd: pd)
            // The last contract remains after unplugging, so only use it while the port is active.
            if ports[n]?.active == true, (ports[n]?.charger?.watts ?? 0) < c.watts { ports[n]?.charger = c }
        }
        each("IOPortFeaturePowerSource") { e in
            source(e, prop(e, "ParentPortTypeDescription") as? String ?? "", (prop(e, "ParentPortNumber") as? NSNumber)?.intValue)
        }
        each("IOPortFeaturePowerIn") { pin in
            let type = prop(pin, "ParentPortTypeDescription") as? String ?? "", pn = (prop(pin, "ParentPortNumber") as? NSNumber)?.intValue
            var it: io_iterator_t = 0
            guard IORegistryEntryGetChildIterator(pin, kIOServicePlane, &it) == KERN_SUCCESS else { return }
            defer { IOObjectRelease(it) }
            while case let c = IOIteratorNext(it), c != 0 {
                if IOObjectConformsTo(c, "IOPortFeaturePowerSource") != 0 { source(c, type, pn) }
                IOObjectRelease(c)
            }
        }
        var bus: [UInt32: Int] = [:]
        each("AppleUSBHostPort") { e in
            guard let l = (prop(e, "locationID") as? NSNumber)?.uint32Value else { return }
            if let d = prop(e, "usb-c-port-number") as? Data, let n = d.first { bus[l >> 24] = Int(n); return }
            // Newer Macs (e.g. Mac17,9) lack this value but provide the path to the port: …/Port-USB-C@2
            if let path = prop(e, "UsbIOPort") as? String, let r = path.range(of: "/Port-USB-C@", options: .backwards),
               let n = Int(path[r.upperBound...]) { bus[l >> 24] = n }
        }
        let m = mounts()
        each("IOUSBHostDevice") { e in
            guard let l = (prop(e, "locationID") as? NSNumber)?.uint32Value, let n = bus[l >> 24],
                  let s = (prop(e, "UsbLinkSpeed") as? NSNumber)?.doubleValue else { return }
            let name = prop(e, "USB Product Name") as? String ?? L("USB-Gerät", "USB device", "USB 设备")
            let hub = (prop(e, "bDeviceClass") as? NSNumber)?.intValue == 9
            ports[n]?.devices.append(Device(name: name, bps: s, volumes: volumes(e, m), loc: l, hub: hub))
        }
        // Behind a hub, a device is never faster than the links between it and the Mac.
        for (n, p) in ports where p.devices.count > 1 {
            ports[n]?.devices = p.devices.map { d in
                var d = d
                for a in p.devices where a.loc != d.loc && Self.above(a.loc, d.loc) { d.bps = min(d.bps, a.bps) }
                return d
            }
        }
        // One Thunderbolt device: unambiguous. For multiple devices, assign only by socket number.
        let tb = thunderbolt(), tbPorts = ports.values.filter { $0.isThunderbolt }.map(\.number)
        for t in tb {
            guard let n = tb.count == 1 && tbPorts.count == 1 ? tbPorts.first : t.socket.flatMap({ tbPorts.contains($0) ? $0 : nil }) else { continue }
            ports[n]?.tbBps = t.bps; ports[n]?.tbName = t.name
        }
        // External display: only when it is clear which port it is on (one display, one port with DisplayPort,
        // or one Thunderbolt port without drives). HDMI displays stay in the menu only.
        let ext = screens()
        if ext.count == 1 {
            let active = ports.values.filter { $0.active && !$0.magsafe && $0.sdMBs == nil }
            let dp = active.filter { $0.transports.contains("DisplayPort") }
            let tbFree = active.filter { $0.isThunderbolt && $0.devices.allSatisfy { $0.volumes.isEmpty } }
            if let n = (dp.count == 1 ? dp : dp.isEmpty && tbFree.count == 1 ? tbFree : []).first?.number { ports[n]?.screen = ext[0] }
        }
        // MagSafe first: it is at the far back on the left, before the USB-C ports.
        return ports.values.sorted { ($0.magsafe ? 0 : 1, $0.number) < ($1.magsafe ? 0 : 1, $1.number) }
    }
}
