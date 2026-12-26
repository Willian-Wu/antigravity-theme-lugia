import AppKit
import Combine
import Foundation
import SwiftUI

// MARK: - Core Enums & Models

enum PetSpecies: String, CaseIterable {
    case lugia
    case greninja

    var displayName: String {
        switch self {
        case .lugia: return "洛奇亚"
        case .greninja: return "甲贺忍蛙"
        }
    }

    var menuLabel: String {
        switch self {
        case .lugia: return "洛奇亚 · 银海之神"
        case .greninja: return "甲贺忍蛙 · 水影忍者"
        }
    }

    var other: PetSpecies {
        switch self {
        case .lugia: return .greninja
        case .greninja: return .lugia
        }
    }

    var switchActionTitle: String {
        "一键切宠 → 换为\(other.displayName)"
    }

    var arrivalWhisper: String {
        switch self {
        case .lugia: return "去吧！洛奇亚 · 银海之神 ✨"
        case .greninja: return "去吧！甲贺忍蛙 · 水影参上 💧"
        }
    }

    var actionCastWhisper: String {
        switch self {
        case .lugia: return "气旋攻击 · AEROBLAST！"
        case .greninja: return "水手里剑 · WATER SHURIKEN！"
        }
    }

    var patrolStartWhisper: String {
        switch self {
        case .lugia: return "银翼巡航 · 凌空翱翔 ✨"
        case .greninja: return "水影疾行 · 巡视桌面 💧"
        }
    }

    var petWhispers: [String] {
        switch self {
        case .lugia:
            return [
                "摸摸洛奇亚 ~",
                "洛奇亚 · 银翼护航 ✨",
                "深海之神心情大好！",
                "银翼为你拂去 Bug ~",
                "海风清澈，灵感上线 ✨",
                "咕噜噜 ~ 银光闪耀！",
            ]
        case .greninja:
            return [
                "甲贺忍蛙 · 忍务达成 ✨",
                "水影瞬身，Bug 全清！",
                "摸摸忍蛙 ~",
                "水手里剑待命 💧",
                "忍影护航，代码如风 🌸",
                "结印完成，状态拉满 ✨",
            ]
        }
    }

    func stateDisplayName(_ state: PetState) -> String {
        switch (self, state) {
        case (.lugia, .idle): return "优雅待机"
        case (.lugia, .action): return "气旋攻击"
        case (.lugia, .happy): return "开心欢呼"
        case (.lugia, .sleep): return "闭眼栖息"
        case (.greninja, .idle): return "忍影待命"
        case (.greninja, .action): return "水手里剑"
        case (.greninja, .happy): return "忍务达成"
        case (.greninja, .sleep): return "冥想小憩"
        }
    }

    func spriteFilename(for state: PetState) -> String {
        switch (self, state) {
        case (.lugia, .idle): return "lugia_idle.png"
        case (.lugia, .action): return "lugia_aeroblast.png"
        case (.lugia, .happy): return "lugia_happy.png"
        case (.lugia, .sleep): return "lugia_sleep.png"
        case (.greninja, .idle): return "greninja_idle.png"
        case (.greninja, .action): return "greninja_shuriken.png"
        case (.greninja, .happy): return "greninja_happy.png"
        case (.greninja, .sleep): return "greninja_sleep.png"
        }
    }

    func hookWhisper(event: String?, tool: String?, fallbackMessage: String?) -> String? {
        guard let event, !event.isEmpty else {
            return fallbackMessage
        }
        let t = (tool ?? "").lowercased()
        switch event {
        case "PreToolUse":
            switch self {
            case .lugia:
                if t.contains("command") || t.contains("shell") || t.contains("bash") || t.contains("terminal") {
                    return "气旋加速 · 执行命令中…"
                }
                if t.contains("edit") || t.contains("write") || t.contains("replace") {
                    return "银翼执笔 · 编写代码中…"
                }
                if t.contains("read") || t.contains("view") || t.contains("grep") || t.contains("find") || t.contains("search") {
                    return "深海洞察 · 检索线索中…"
                }
                if t.contains("browser") {
                    return "苍穹巡航 · 检视页面中…"
                }
                return "气旋攻击 · 正在施法中…"

            case .greninja:
                if t.contains("command") || t.contains("shell") || t.contains("bash") || t.contains("terminal") {
                    return "水影瞬身 · 执行命令中…"
                }
                if t.contains("edit") || t.contains("write") || t.contains("replace") {
                    return "忍刃精雕 · 编写代码中…"
                }
                if t.contains("read") || t.contains("view") || t.contains("grep") || t.contains("find") || t.contains("search") {
                    return "忍眼侦察 · 检索线索中…"
                }
                if t.contains("browser") {
                    return "影分身术 · 巡视页面中…"
                }
                return "水手里剑 · 疾风结印中 💧"
            }

        case "PostInvocation":
            return self == .lugia ? "气旋攻击完成 ✨" : "甲贺忍蛙 · 忍务达成 ✨"

        case "SessionStart":
            return self == .lugia ? "洛奇亚 · 银翼护航 ✨" : "甲贺忍蛙 · 水影护航 💧"

        case "Stop":
            return fallbackMessage ?? (self == .lugia ? "任务圆满完成 ✨" : "忍务圆满达成 ✨")

        default:
            return fallbackMessage
        }
    }
}

enum PetState: String, CaseIterable {
    case idle
    case action = "aeroblast"
    case happy
    case sleep

    static func parseHookState(_ raw: String) -> PetState? {
        switch raw.lowercased() {
        case "idle": return .idle
        case "aeroblast", "shuriken", "action": return .action
        case "happy": return .happy
        case "sleep": return .sleep
        default: return nil
        }
    }
}

enum PetSizePreset: Int, CaseIterable {
    case mini = 150
    case standard = 210
    case collector = 270

    var displayName: String {
        switch self {
        case .mini: return "迷你 (150px)"
        case .standard: return "标准 (210px)"
        case .collector: return "典藏大图 (270px)"
        }
    }

    var spriteSide: CGFloat {
        CGFloat(rawValue)
    }

    /// Generous transparent VFX margin so wings, aura, vortex rings, sparkles, and whisper pill never clip.
    var panelSize: CGSize {
        let s = spriteSide
        return CGSize(width: s + 132, height: s + 148)
    }
}

enum DisplayMode: String, CaseIterable {
    case alwaysOnTop = "always"
    case antigravityOnly = "antigravity"

    var displayName: String {
        switch self {
        case .alwaysOnTop: return "全桌面始终置顶"
        case .antigravityOnly: return "仅在 Antigravity 前台显示"
        }
    }
}

enum PatrolMode: String, CaseIterable {
    case stationary = "stationary"
    case autoCruise = "autoCruise"
    case followCursor = "followCursor"

    var displayName: String {
        switch self {
        case .stationary: return "定点停留"
        case .autoCruise: return "自由巡航（推荐）"
        case .followCursor: return "跟随鼠标巡游"
        }
    }
}

struct HookStatePayload: Decodable {
    let state: String?
    let species: String?
    let message: String?
    let event: String?
    let tool: String?
    let updatedAt: Double?
}

// MARK: - Articulated Rig Models

struct LugiaRigConfig: Decodable {
    let farWingPivot: [Double]
    let nearWingPivot: [Double]
    let farWingRangeDeg: [Double]?
    let nearWingRangeDeg: [Double]?

    var farPivot: UnitPoint {
        UnitPoint(
            x: farWingPivot.count >= 2 ? farWingPivot[0] : 0.42,
            y: farWingPivot.count >= 2 ? farWingPivot[1] : 0.44
        )
    }

    var nearPivot: UnitPoint {
        UnitPoint(
            x: nearWingPivot.count >= 2 ? nearWingPivot[0] : 0.56,
            y: nearWingPivot.count >= 2 ? nearWingPivot[1] : 0.44
        )
    }

    var farMinDeg: Double { farWingRangeDeg?.first ?? -24.0 }
    var farMaxDeg: Double { farWingRangeDeg?.last ?? 20.0 }
    var nearMinDeg: Double { nearWingRangeDeg?.first ?? -28.0 }
    var nearMaxDeg: Double { nearWingRangeDeg?.last ?? 22.0 }
}

struct LugiaRigAssets {
    let body: NSImage
    let wingFar: NSImage
    let wingNear: NSImage
    let blink: NSImage?
    let config: LugiaRigConfig
}

struct GreninjaRigConfig: Decodable {
    let scarfPivot: [Double]
    let scarfRangeDeg: [Double]?

    var pivot: UnitPoint {
        UnitPoint(
            x: scarfPivot.count >= 2 ? scarfPivot[0] : 0.52,
            y: scarfPivot.count >= 2 ? scarfPivot[1] : 0.36
        )
    }

    var minDeg: Double { scarfRangeDeg?.first ?? -10.0 }
    var maxDeg: Double { scarfRangeDeg?.last ?? 12.0 }
}

struct GreninjaRigAssets {
    let body: NSImage
    let scarf: NSImage
    let blink: NSImage?
    let config: GreninjaRigConfig
}

enum AntigravityWindowHelper {
    /// Strict Antigravity identity matcher (never false-matches VS Code / Cursor / Slack / generic Electron apps).
    static func isAntigravityIdentity(bundleId: String?, localizedName: String?) -> Bool {
        let bid = (bundleId ?? "").lowercased()
        let name = (localizedName ?? "").lowercased()
        return bid == "com.google.antigravity"
            || bid.contains("antigravity")
            || name == "antigravity"
    }

    static func isAntigravityFrontmost() -> Bool {
        guard let app = NSWorkspace.shared.frontmostApplication, !app.isHidden else { return false }
        let bid = (app.bundleIdentifier ?? "").lowercased()
        let myBid = (Bundle.main.bundleIdentifier ?? "").lowercased()
        if !myBid.isEmpty && bid == myBid {
            return true
        }
        return isAntigravityIdentity(bundleId: app.bundleIdentifier, localizedName: app.localizedName)
    }

    /// Returns the largest on-screen normal window (`layer == 0`, `>= 300x200`) of running Antigravity converted to Cocoa bottom-left screen coordinates.
    static func antigravityWindowBoundsCocoa() -> NSRect? {
        var agyPids = Set<Int>()
        for app in NSWorkspace.shared.runningApplications where !app.isHidden && !app.isTerminated {
            if isAntigravityIdentity(bundleId: app.bundleIdentifier, localizedName: app.localizedName) {
                agyPids.insert(Int(app.processIdentifier))
            }
        }
        guard !agyPids.isEmpty else { return nil }

        guard let infoList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return nil
        }

        let primaryHeight = NSScreen.screens.first?.frame.height ?? 900.0
        var bestRect: NSRect?
        var bestArea: CGFloat = 0

        for entry in infoList {
            guard let ownerPid = entry[kCGWindowOwnerPID as String] as? Int,
                  agyPids.contains(ownerPid) else {
                continue
            }
            let layer = entry[kCGWindowLayer as String] as? Int ?? -1
            guard layer == 0 else { continue }
            let alpha = entry[kCGWindowAlpha as String] as? Double ?? 1.0
            guard alpha > 0.05 else { continue }
            guard let boundsDict = entry[kCGWindowBounds as String] as? [String: Any],
                  let x = boundsDict["X"] as? Double,
                  let y = boundsDict["Y"] as? Double,
                  let w = boundsDict["Width"] as? Double,
                  let h = boundsDict["Height"] as? Double,
                  w >= 300, h >= 200 else {
                continue
            }

            let area = CGFloat(w * h)
            if area > bestArea {
                bestArea = area
                let cocoaY = primaryHeight - CGFloat(y + h)
                bestRect = NSRect(x: CGFloat(x), y: cocoaY, width: CGFloat(w), height: CGFloat(h))
            }
        }

        return bestRect
    }
}

// MARK: - UserDefaults Keys

private enum PrefKey {
    static let posX = "lugiaPet.posX"
    static let posY = "lugiaPet.posY"
    static let sizePreset = "lugiaPet.sizePreset"
    static let isFlipped = "lugiaPet.isFlipped"
    static let displayMode = "lugiaPet.displayMode"
    static let showToast = "lugiaPet.showToast"
    static let species = "lugiaPet.species"
    static let patrolMode = "lugiaPet.patrolMode"
}

// MARK: - Continuous 60fps Motion & Blink Clock (Zero SwiftUI Re-Publish Overhead)

final class PetMotionClock {
    private var lastTime: TimeInterval = 0
    private var wingPhase: Double = 0
    private var scarfPhase: Double = 0
    private var flightBlend: Double = 0

    // Natural eye-blink state machine (140ms blink every 3.4–5.8s + occasional double-blink)
    private var nextBlinkTime: TimeInterval = 0
    private var blinkEndTime: TimeInterval = 0
    private var queuedDoubleBlinkTime: TimeInterval?

    struct Snapshot {
        let wingPhase: Double
        let scarfPhase: Double
        let flightBlend: Double
        let blinkOpacity: Double
    }

    func sample(now: TimeInterval, targetFlightEnergy: Double, canBlink: Bool) -> Snapshot {
        if lastTime == 0 {
            lastTime = now
            nextBlinkTime = now + Double.random(in: 2.6...4.5)
        }
        let dt = min(0.05, max(0.0, now - lastTime))
        lastTime = now

        // Smooth C1-continuous blend between calm hover and vigorous flight/dash
        let blendRate = targetFlightEnergy > flightBlend ? 5.5 : 3.2
        flightBlend += (targetFlightEnergy - flightBlend) * min(1.0, dt * blendRate)

        // Lugia wingbeat frequency: ~0.95 Hz serene glide -> ~2.15 Hz vigorous cruise
        let wingHz = 0.95 + flightBlend * 1.20
        wingPhase += dt * wingHz * (.pi * 2.0)
        if wingPhase > .pi * 2000 { wingPhase.formTruncatingRemainder(dividingBy: .pi * 2.0) }

        // Greninja tongue-scarf breeze frequency: ~1.15 Hz calm -> ~2.85 Hz dash
        let scarfHz = 1.15 + flightBlend * 1.70
        scarfPhase += dt * scarfHz * (.pi * 2.0)
        if scarfPhase > .pi * 2000 { scarfPhase.formTruncatingRemainder(dividingBy: .pi * 2.0) }

        // Blink scheduler
        var blinkOpacity = 0.0
        if canBlink {
            if let dbl = queuedDoubleBlinkTime, now >= dbl {
                queuedDoubleBlinkTime = nil
                blinkEndTime = now + 0.125
            } else if now >= nextBlinkTime {
                blinkEndTime = now + 0.14
                if Double.random(in: 0...1) < 0.22 {
                    queuedDoubleBlinkTime = now + 0.27
                }
                nextBlinkTime = now + Double.random(in: 3.4...5.8)
            }

            if now < blinkEndTime {
                let remaining = blinkEndTime - now
                // Soft 20ms ramp in/out for crisp anime blink
                let fade = min(1.0, min(remaining / 0.022, (0.14 - remaining) / 0.022))
                blinkOpacity = max(0.0, min(1.0, fade))
            }
        } else {
            blinkEndTime = 0
            queuedDoubleBlinkTime = nil
            if now >= nextBlinkTime {
                nextBlinkTime = now + Double.random(in: 2.0...4.0)
            }
        }

        return Snapshot(
            wingPhase: wingPhase,
            scarfPhase: scarfPhase,
            flightBlend: flightBlend,
            blinkOpacity: blinkOpacity
        )
    }
}

// MARK: - Pet Store

final class LugiaPetStore: ObservableObject {
    @Published var species: PetSpecies {
        didSet {
            UserDefaults.standard.set(species.rawValue, forKey: PrefKey.species)
            onSpeciesChanged?()
        }
    }
    @Published var state: PetState = .idle
    @Published var previousState: PetState?
    @Published var stateTransitionTime: Date = .distantPast

    @Published var spritesBySpecies: [PetSpecies: [PetState: NSImage]] = [:]
    @Published var lugiaRig: LugiaRigAssets?
    @Published var greninjaRig: GreninjaRigAssets?

    @Published var sizePreset: PetSizePreset {
        didSet {
            UserDefaults.standard.set(sizePreset.rawValue, forKey: PrefKey.sizePreset)
            onLayoutChanged?()
        }
    }
    @Published var isFlipped: Bool {
        didSet {
            UserDefaults.standard.set(isFlipped, forKey: PrefKey.isFlipped)
        }
    }
    @Published var displayMode: DisplayMode {
        didSet {
            UserDefaults.standard.set(displayMode.rawValue, forKey: PrefKey.displayMode)
            onDisplayModeChanged?()
        }
    }
    @Published var patrolMode: PatrolMode {
        didSet {
            UserDefaults.standard.set(patrolMode.rawValue, forKey: PrefKey.patrolMode)
            onPatrolModeChanged?()
        }
    }
    @Published var showToast: Bool {
        didSet {
            UserDefaults.standard.set(showToast, forKey: PrefKey.showToast)
            if !showToast {
                toastMessage = nil
            }
        }
    }

    @Published var toastMessage: String?
    @Published var isHovered: Bool = false
    @Published var isDockVisible: Bool = false
    @Published var isGrabbed: Bool = false
    @Published var dragTiltDegrees: Double = 0
    @Published var isAnimationPaused: Bool = false

    // Patrol live motion telemetry
    @Published var isPatrolling: Bool = false
    @Published var patrolEnergy: Double = 0.0
    @Published var patrolBankDegrees: Double = 0.0
    @Published var patrolHopY: CGFloat = 0.0

    // VFX burst & Pokéball swap timestamps
    @Published var petBurstTime: Date = .distantPast
    @Published var actionBurstTime: Date = .distantPast
    @Published var swapStartTime: Date = .distantPast
    @Published var isSwapping: Bool = false

    let motionClock = PetMotionClock()

    var onLayoutChanged: (() -> Void)?
    var onDisplayModeChanged: (() -> Void)?
    var onSpeciesChanged: (() -> Void)?
    var onPatrolModeChanged: (() -> Void)?
    var onStateChanged: (() -> Void)?
    var onManualCruiseRequested: (() -> Void)?

    private let hookStatePath = "/tmp/lugia-pet-state.json"
    private let autoSleepSeconds: TimeInterval = 180.0
    private let swapDuration: TimeInterval = 0.46

    private var whisperCursor: Int = 0
    private var lastActivityDate: Date = Date()
    private var lastHookModDate: Date?
    private var lastHookInode: UInt64?
    private var lastHookTimestampMs: Double = 0
    private var isManualPinnedState: Bool = false
    private var isPanelVisible: Bool = true
    private var isScreenAsleep: Bool = false

    private var revertWorkItem: DispatchWorkItem?
    private var toastWorkItem: DispatchWorkItem?
    private var swapMidWorkItem: DispatchWorkItem?
    private var swapEndWorkItem: DispatchWorkItem?
    private var pendingTargetSpecies: PetSpecies?
    private var hookPollTimer: Timer?
    private var lifecycleTimer: Timer?
    private var assetRetryTimer: Timer?
    private var workspaceObservers: [NSObjectProtocol] = []

    private lazy var spritesDirectory: URL = {
        let fm = FileManager.default
        var candidates: [URL] = []
        if let root = Bundle.main.object(forInfoDictionaryKey: "LugiaPluginRoot") as? String, !root.isEmpty {
            candidates.append(URL(fileURLWithPath: root).appendingPathComponent("pet/sprites"))
        }
        candidates.append(
            Bundle.main.bundleURL
                .deletingLastPathComponent()
                .appendingPathComponent("sprites")
        )
        candidates.append(
            fm.homeDirectoryForCurrentUser
                .appendingPathComponent(".gemini/config/plugins/pokemon-atelier/pet/sprites")
        )
        for url in candidates {
            if fm.fileExists(atPath: url.path) {
                return url
            }
        }
        return candidates.last!
    }()

    init() {
        let defaults = UserDefaults.standard
        let savedSpecies = defaults.string(forKey: PrefKey.species) ?? PetSpecies.lugia.rawValue
        self.species = PetSpecies(rawValue: savedSpecies) ?? .lugia

        let savedSize = defaults.integer(forKey: PrefKey.sizePreset)
        self.sizePreset = PetSizePreset(rawValue: savedSize) ?? .standard

        self.isFlipped = defaults.bool(forKey: PrefKey.isFlipped)

        let savedMode = defaults.string(forKey: PrefKey.displayMode) ?? DisplayMode.antigravityOnly.rawValue
        self.displayMode = DisplayMode(rawValue: savedMode) ?? .antigravityOnly

        let savedPatrol = defaults.string(forKey: PrefKey.patrolMode) ?? PatrolMode.autoCruise.rawValue
        self.patrolMode = PatrolMode(rawValue: savedPatrol) ?? .autoCruise

        if defaults.object(forKey: PrefKey.showToast) == nil {
            self.showToast = false
        } else {
            self.showToast = defaults.bool(forKey: PrefKey.showToast)
        }

        loadAllAssets()
    }

    func start() {
        registerObservers()
        seedExistingHookTimestamp()
        startTimers()
        let welcome = species == .lugia ? "洛奇亚 · 银翼护航 ✨" : "甲贺忍蛙 · 水影护航 💧"
        showWhisper(welcome, duration: 3.0)
    }

    func stop() {
        revertWorkItem?.cancel()
        toastWorkItem?.cancel()
        swapMidWorkItem?.cancel()
        swapEndWorkItem?.cancel()
        hookPollTimer?.invalidate()
        lifecycleTimer?.invalidate()
        assetRetryTimer?.invalidate()
        hookPollTimer = nil
        lifecycleTimer = nil
        assetRetryTimer = nil
        for obs in workspaceObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
        }
        workspaceObservers.removeAll()
    }

    func setPanelVisible(_ visible: Bool) {
        isPanelVisible = visible
        syncAnimationPause()
    }

    func currentSprites() -> [PetState: NSImage] {
        spritesBySpecies[species] ?? [:]
    }

    // MARK: - Asset & Rig Loading

    private func loadImage(_ filename: String) -> NSImage? {
        let url = spritesDirectory.appendingPathComponent(filename)
        guard FileManager.default.fileExists(atPath: url.path),
              let img = NSImage(contentsOf: url) else {
            return nil
        }
        img.cacheMode = .always
        return img
    }

    func loadAllAssets() {
        var allSprites: [PetSpecies: [PetState: NSImage]] = [:]
        var loadedSpriteCount = 0

        for sp in PetSpecies.allCases {
            var dict: [PetState: NSImage] = [:]
            for st in PetState.allCases {
                if let img = loadImage(sp.spriteFilename(for: st)) {
                    dict[st] = img
                    loadedSpriteCount += 1
                }
            }
            allSprites[sp] = dict
        }
        spritesBySpecies = allSprites

        // Load Lugia articulated wing-flap & blink rig
        if let body = loadImage("lugia_body.png"),
           let far = loadImage("lugia_wing_far.png"),
           let near = loadImage("lugia_wing_near.png") {
            let blink = loadImage("lugia_blink.png")
            let cfgURL = spritesDirectory.appendingPathComponent("lugia_rig.json")
            let cfg: LugiaRigConfig
            if let data = try? Data(contentsOf: cfgURL),
               let parsed = try? JSONDecoder().decode(LugiaRigConfig.self, from: data) {
                cfg = parsed
            } else {
                cfg = LugiaRigConfig(
                    farWingPivot: [0.42, 0.44],
                    nearWingPivot: [0.56, 0.44],
                    farWingRangeDeg: [-24, 20],
                    nearWingRangeDeg: [-28, 22]
                )
            }
            lugiaRig = LugiaRigAssets(body: body, wingFar: far, wingNear: near, blink: blink, config: cfg)
        }

        // Load Greninja flowing scarf & blink rig
        if let body = loadImage("greninja_body.png"),
           let scarf = loadImage("greninja_scarf.png") {
            let blink = loadImage("greninja_blink.png")
            let cfgURL = spritesDirectory.appendingPathComponent("greninja_rig.json")
            let cfg: GreninjaRigConfig
            if let data = try? Data(contentsOf: cfgURL),
               let parsed = try? JSONDecoder().decode(GreninjaRigConfig.self, from: data) {
                cfg = parsed
            } else {
                cfg = GreninjaRigConfig(scarfPivot: [0.52, 0.36], scarfRangeDeg: [-10, 12])
            }
            greninjaRig = GreninjaRigAssets(body: body, scarf: scarf, blink: blink, config: cfg)
        }

        let allReady = loadedSpriteCount == PetSpecies.allCases.count * PetState.allCases.count
            && lugiaRig != nil
            && greninjaRig != nil
        if allReady {
            assetRetryTimer?.invalidate()
            assetRetryTimer = nil
        }
    }

    // MARK: - One-Click Pet Switching (Pokéball Recall / Release VFX)

    func toggleSpecies() {
        let base = pendingTargetSpecies ?? species
        switchSpecies(to: base.other)
    }

    func switchSpecies(to target: PetSpecies) {
        guard target != species || pendingTargetSpecies != nil else {
            noteUserActivity()
            return
        }
        loadAllAssets()
        revertWorkItem?.cancel()
        swapMidWorkItem?.cancel()
        swapEndWorkItem?.cancel()
        lastActivityDate = Date()
        isManualPinnedState = false

        pendingTargetSpecies = target
        swapStartTime = Date()
        isSwapping = true

        // Midpoint (~210ms): recall completes, release new Pokémon!
        let midItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.pendingTargetSpecies = nil
            self.species = target
            self.previousState = nil
            self.state = .idle
            self.petBurstTime = Date()
            self.showWhisper(target.arrivalWhisper, duration: 2.8)
            self.onStateChanged?()
        }
        swapMidWorkItem = midItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.21, execute: midItem)

        // Complete Pokéball burst at ~460ms
        let endItem = DispatchWorkItem { [weak self] in
            self?.isSwapping = false
        }
        swapEndWorkItem = endItem
        DispatchQueue.main.asyncAfter(deadline: .now() + swapDuration, execute: endItem)
    }

    // MARK: - User Interactions

    func setManualState(_ newState: PetState) {
        revertWorkItem?.cancel()
        lastActivityDate = Date()
        isManualPinnedState = (newState != .idle)
        transition(to: newState)

        switch newState {
        case .idle:
            showWhisper("\(species.stateDisplayName(.idle))中 ~", duration: 2.2)
        case .action:
            actionBurstTime = Date()
            showWhisper(species.actionCastWhisper, duration: 2.8)
        case .happy:
            petBurstTime = Date()
            let msg = species == .lugia ? "洛奇亚 · 银翼护航 ✨" : "甲贺忍蛙 · 忍务达成 ✨"
            showWhisper(msg, duration: 2.8)
        case .sleep:
            showWhisper("Zzz · \(species.stateDisplayName(.sleep))中…", duration: 2.2)
        }
    }

    func petCharacter() {
        revertWorkItem?.cancel()
        lastActivityDate = Date()
        isManualPinnedState = false
        petBurstTime = Date()
        transition(to: .happy)

        let whispers = species.petWhispers
        let msg = whispers[whisperCursor % whispers.count]
        whisperCursor += 1
        showWhisper(msg, duration: 2.8)
        scheduleRevertToIdle(after: 3.0)
    }

    func castSignatureAction() {
        revertWorkItem?.cancel()
        lastActivityDate = Date()
        isManualPinnedState = false
        actionBurstTime = Date()
        transition(to: .action)

        showWhisper(species.actionCastWhisper, duration: 2.8)
        scheduleRevertToIdle(after: 4.0)
    }

    func noteUserActivity() {
        lastActivityDate = Date()
        if state == .sleep && !isManualPinnedState {
            transition(to: .idle)
        }
    }

    func updateDragTilt(deltaX: CGFloat) {
        let clamped = max(-14.0, min(14.0, Double(deltaX) * 0.9))
        dragTiltDegrees = dragTiltDegrees * 0.65 + clamped * 0.35
    }

    func endDragTilt() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
            dragTiltDegrees = 0
        }
    }

    func showPatrolToast() {
        showWhisper(species.patrolStartWhisper, duration: 2.2)
    }

    // MARK: - Internal Transitions

    private func transition(to newState: PetState) {
        if state != newState {
            previousState = state
            stateTransitionTime = Date()
            state = newState
            onStateChanged?()
        }
    }

    private func scheduleRevertToIdle(after delay: TimeInterval) {
        revertWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.isManualPinnedState = false
            self.transition(to: .idle)
        }
        revertWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    func showWhisper(_ text: String, duration: TimeInterval = 2.8) {
        guard showToast else {
            if toastMessage != nil { toastMessage = nil }
            return
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        toastWorkItem?.cancel()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
            toastMessage = trimmed
        }

        let item = DispatchWorkItem { [weak self] in
            withAnimation(.easeOut(duration: 0.4)) {
                self?.toastMessage = nil
            }
        }
        toastWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: item)
    }

    // MARK: - Timers & System Observers

    private func registerObservers() {
        let ws = NSWorkspace.shared.notificationCenter
        workspaceObservers.append(ws.addObserver(
            forName: NSWorkspace.screensDidSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isScreenAsleep = true
            self?.syncAnimationPause()
            self?.hookPollTimer?.invalidate()
            self?.hookPollTimer = nil
        })
        workspaceObservers.append(ws.addObserver(
            forName: NSWorkspace.screensDidWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isScreenAsleep = false
            self?.syncAnimationPause()
            self?.startHookPollTimer()
        })
    }

    private func syncAnimationPause() {
        let shouldPause = !isPanelVisible || isScreenAsleep
        if isAnimationPaused != shouldPause {
            isAnimationPaused = shouldPause
        }
    }

    private func startTimers() {
        startHookPollTimer()

        lifecycleTimer?.invalidate()
        let life = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkAutoSleep()
        }
        life.tolerance = 0.25
        lifecycleTimer = life

        let expectedSprites = PetSpecies.allCases.count * PetState.allCases.count
        let curCount = spritesBySpecies.values.reduce(0) { $0 + $1.count }
        if curCount < expectedSprites || lugiaRig == nil || greninjaRig == nil {
            assetRetryTimer?.invalidate()
            assetRetryTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
                self?.loadAllAssets()
            }
        }
    }

    private func startHookPollTimer() {
        hookPollTimer?.invalidate()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            self?.pollHookStateFile()
        }
        timer.tolerance = 0.06
        hookPollTimer = timer
    }

    private func checkAutoSleep() {
        guard state == .idle, !isManualPinnedState, !isPatrolling else { return }
        if Date().timeIntervalSince(lastActivityDate) >= autoSleepSeconds {
            transition(to: .sleep)
        }
    }

    // MARK: - Hook State File Bridge

    private func seedExistingHookTimestamp() {
        let fm = FileManager.default
        guard fm.fileExists(atPath: hookStatePath),
              let attrs = try? fm.attributesOfItem(atPath: hookStatePath),
              let modDate = attrs[.modificationDate] as? Date else {
            return
        }
        lastHookModDate = modDate
        lastHookInode = (attrs[.systemFileNumber] as? NSNumber)?.uint64Value
        if let data = try? Data(contentsOf: URL(fileURLWithPath: hookStatePath)),
           let payload = try? JSONDecoder().decode(HookStatePayload.self, from: data) {
            let nowMs = Date().timeIntervalSince1970 * 1000.0
            let ts = payload.updatedAt ?? (modDate.timeIntervalSince1970 * 1000.0)
            if nowMs - ts > 12_000 {
                lastHookTimestampMs = ts
            }
        }
    }

    private func pollHookStateFile() {
        let fm = FileManager.default
        guard let attrs = try? fm.attributesOfItem(atPath: hookStatePath),
              let modDate = attrs[.modificationDate] as? Date else {
            return
        }
        let inode = (attrs[.systemFileNumber] as? NSNumber)?.uint64Value
        if let prevDate = lastHookModDate, modDate == prevDate, inode == lastHookInode {
            return
        }
        lastHookModDate = modDate
        lastHookInode = inode

        guard let data = try? Data(contentsOf: URL(fileURLWithPath: hookStatePath)),
              let payload = try? JSONDecoder().decode(HookStatePayload.self, from: data) else {
            return
        }

        let ts = payload.updatedAt ?? (modDate.timeIntervalSince1970 * 1000.0)
        guard ts > lastHookTimestampMs else { return }
        lastHookTimestampMs = ts

        applyHookEvent(payload)
    }

    private func applyHookEvent(_ payload: HookStatePayload) {
        lastActivityDate = Date()
        isManualPinnedState = false

        // Support IPC / CLI species switching via {"species": "toggle" | "lugia" | "greninja", "updatedAt": ...}
        if let rawSpecies = payload.species?.lowercased(), !rawSpecies.isEmpty {
            switch rawSpecies {
            case "toggle":
                toggleSpecies()
            case "lugia":
                switchSpecies(to: .lugia)
            case "greninja":
                switchSpecies(to: .greninja)
            default:
                break
            }
            if payload.state == nil {
                return
            }
        }

        guard let rawState = payload.state,
              let targetState = PetState.parseHookState(rawState) else { return }

        let whisper = species.hookWhisper(
            event: payload.event,
            tool: payload.tool,
            fallbackMessage: payload.message
        )

        switch targetState {
        case .action:
            actionBurstTime = Date()
            transition(to: .action)
            if let msg = whisper, !msg.isEmpty {
                showWhisper(msg, duration: 2.8)
            }
            scheduleRevertToIdle(after: 6.0)

        case .happy:
            petBurstTime = Date()
            transition(to: .happy)
            let msg = (whisper?.isEmpty == false) ? whisper! : (species == .lugia ? "气旋攻击完成 ✨" : "甲贺忍蛙 · 忍务达成 ✨")
            showWhisper(msg, duration: 3.0)
            scheduleRevertToIdle(after: 4.0)

        case .idle:
            revertWorkItem?.cancel()
            transition(to: .idle)
            if let msg = whisper, !msg.isEmpty {
                showWhisper(msg, duration: 2.4)
            }

        case .sleep:
            revertWorkItem?.cancel()
            transition(to: .sleep)
        }
    }
}

// MARK: - SwiftUI Living 2D Articulated Pet & VFX View

struct LugiaPetView: View {
    @ObservedObject var store: LugiaPetStore

    /// Full 60fps during flight/patrol/swap/action/happy/hover/drag; silky 30fps calm hover & 15fps sleep.
    private var frameInterval: TimeInterval {
        if store.isPatrolling || store.isSwapping || store.isGrabbed || store.isHovered
            || store.state == .action || store.state == .happy {
            return 1.0 / 60.0
        }
        if store.state == .sleep {
            return 1.0 / 15.0
        }
        return 1.0 / 30.0
    }

    var body: some View {
        let panelSize = store.sizePreset.panelSize
        let spriteSide = store.sizePreset.spriteSide

        ZStack {
            TimelineView(.animation(minimumInterval: frameInterval, paused: store.isAnimationPaused)) { context in
                let now = context.date
                let t = now.timeIntervalSinceReferenceDate
                let clockSnap = store.motionClock.sample(
                    now: t,
                    targetFlightEnergy: store.patrolEnergy,
                    canBlink: store.state == .idle && !store.isSwapping
                )
                let physics = computeMotion(t: t, now: now, clock: clockSnap)
                let swapFx = computeSwapTransform(now: now)

                ZStack {
                    // Layer 1a: 100% GPU-rendered soft shadow & breathing radial aura
                    gpuBackAura(panelSize: panelSize, spriteSide: spriteSide, t: t, floatY: physics.floatY)

                    // Layer 1b: Action / Click back vortex rings (Aeroblast or Water Shuriken)
                    if store.state == .action || store.state == .happy {
                        Canvas { ctx, size in
                            drawBackRings(ctx: &ctx, size: size, t: t, now: now, spriteSide: spriteSide, floatY: physics.floatY)
                        }
                    }

                    // Layer 2: Articulated Live2D Rig (Lugia wing-flap / Greninja scarf-flow + blink) or Pose Sprite
                    characterLayer(side: spriteSide, now: now, clock: clockSnap)
                        .scaleEffect(
                            x: (store.isFlipped ? -1.0 : 1.0) * physics.scaleX * swapFx.scale,
                            y: physics.scaleY * swapFx.scale,
                            anchor: .center
                        )
                        .opacity(swapFx.opacity)
                        .rotationEffect(.degrees(physics.tiltDeg))
                        .position(x: panelSize.width * 0.5, y: panelSize.height * 0.57)
                        .offset(y: physics.floatY)

                    // Layer 3: Foreground VFX (motes / sakura / water slashes / patrol slipstream / Zzz / Pokéball swap)
                    Canvas { ctx, size in
                        drawFrontVFX(ctx: &ctx, size: size, t: t, now: now, spriteSide: spriteSide, floatY: physics.floatY, clock: clockSnap)
                        if swapFx.active {
                            drawPokeballSwapVFX(ctx: &ctx, size: size, progress: swapFx.progress, spriteSide: spriteSide, floatY: physics.floatY)
                        }
                    }
                }
                .frame(width: panelSize.width, height: panelSize.height)
            }

            // Frosted Glass Whisper Pill outside TimelineView (quick-action dock is native AppKit NSVisualEffectView + NSButtons)
            VStack(spacing: 0) {
                if store.showToast, let msg = store.toastMessage {
                    whisperPill(text: msg)
                        .padding(.top, 8)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.92)),
                            removal: .opacity.combined(with: .scale(scale: 0.96))
                        ))
                }
                Spacer(minLength: 0)
            }
            .frame(width: panelSize.width, height: panelSize.height)
        }
        .frame(width: panelSize.width, height: panelSize.height)
        .background(Color.clear)
    }

    // MARK: - Character Layer (Articulated Live2D Rig + Pose Crossfade)

    @ViewBuilder
    private func characterLayer(side: CGFloat, now: Date, clock: PetMotionClock.Snapshot) -> some View {
        let sprites = store.currentSprites()
        let fadeElapsed = now.timeIntervalSince(store.stateTransitionTime)
        let isCrossfading = store.previousState != nil
            && store.previousState != store.state
            && fadeElapsed >= 0
            && fadeElapsed < 0.28
        let p = isCrossfading ? (fadeElapsed / 0.28) : 1.0
        let smooth = p * p * (3.0 - 2.0 * p)

        if sprites.isEmpty && store.lugiaRig == nil && store.greninjaRig == nil {
            fallbackEmblem(side: side)
        } else {
            ZStack {
                if isCrossfading, let prev = store.previousState {
                    poseView(for: prev, side: side, sprites: sprites, clock: clock)
                        .opacity(1.0 - smooth)
                }
                poseView(for: store.state, side: side, sprites: sprites, clock: clock)
                    .opacity(smooth)
            }
            .frame(width: side, height: side)
        }
    }

    @ViewBuilder
    private func poseView(
        for pose: PetState,
        side: CGFloat,
        sprites: [PetState: NSImage],
        clock: PetMotionClock.Snapshot
    ) -> some View {
        if pose == .idle {
            switch store.species {
            case .lugia:
                if let rig = store.lugiaRig {
                    lugiaArticulatedView(rig: rig, side: side, clock: clock)
                } else if let img = sprites[.idle] {
                    staticSprite(img, side: side)
                } else {
                    fallbackEmblem(side: side)
                }

            case .greninja:
                if let rig = store.greninjaRig {
                    greninjaArticulatedView(rig: rig, side: side, clock: clock)
                } else if let img = sprites[.idle] {
                    staticSprite(img, side: side)
                } else {
                    fallbackEmblem(side: side)
                }
            }
        } else if let img = sprites[pose] {
            staticSprite(img, side: side)
        } else if let fallback = sprites[.idle] {
            staticSprite(fallback, side: side)
        } else {
            fallbackEmblem(side: side)
        }
    }

    /// Asymmetric aerodynamic wing-stroke waveform: crisp energetic downstroke + graceful buoyant upstroke.
    private func asymmetricWingWave(_ phase: Double) -> Double {
        let raw = sin(phase) - 0.24 * sin(2.0 * phase)
        return max(-1.0, min(1.0, raw / 1.13))
    }

    @ViewBuilder
    private func lugiaArticulatedView(rig: LugiaRigAssets, side: CGFloat, clock: PetMotionClock.Snapshot) -> some View {
        let cfg = rig.config
        let amplitude = 0.58 + 0.42 * clock.flightBlend

        // Far wing (extends left from shoulder: +deg = UP, -deg = DOWN)
        let farNorm = asymmetricWingWave(clock.wingPhase) * amplitude
        let farMid = (cfg.farMinDeg + cfg.farMaxDeg) * 0.5
        let farHalf = (cfg.farMaxDeg - cfg.farMinDeg) * 0.5
        let farAngle = farMid + farNorm * farHalf
        let farForeshortenY = CGFloat(1.0 - 0.085 * abs(farNorm))

        // Near wing (extends right from shoulder: -deg = UP, +deg = DOWN — opposite rotational sign so BOTH wings beat UP/DOWN together!)
        let nearNorm = asymmetricWingWave(clock.wingPhase + 0.25) * amplitude
        let nearMid = (cfg.nearMinDeg + cfg.nearMaxDeg) * 0.5
        let nearHalf = (cfg.nearMaxDeg - cfg.nearMinDeg) * 0.5
        let nearAngle = nearMid - nearNorm * nearHalf
        let nearForeshortenY = CGFloat(1.0 - 0.095 * abs(nearNorm))

        ZStack {
            // 1. Far wing behind body
            staticSprite(rig.wingFar, side: side)
                .scaleEffect(x: 1.0, y: farForeshortenY, anchor: cfg.farPivot)
                .rotationEffect(.degrees(farAngle), anchor: cfg.farPivot)

            // 2. Core body
            staticSprite(rig.body, side: side)

            // 3. Natural eye blink overlay
            if clock.blinkOpacity > 0.01, let blinkImg = rig.blink {
                staticSprite(blinkImg, side: side)
                    .opacity(clock.blinkOpacity)
            }

            // 4. Near wing in front
            staticSprite(rig.wingNear, side: side)
                .scaleEffect(x: 1.0, y: nearForeshortenY, anchor: cfg.nearPivot)
                .rotationEffect(.degrees(nearAngle), anchor: cfg.nearPivot)
        }
        .frame(width: side, height: side)
    }

    @ViewBuilder
    private func greninjaArticulatedView(rig: GreninjaRigAssets, side: CGFloat, clock: PetMotionClock.Snapshot) -> some View {
        let cfg = rig.config
        let amplitude = 0.62 + 0.38 * clock.flightBlend
        let wave = (sin(clock.scarfPhase) * 0.72 + sin(clock.scarfPhase * 2.15 + 0.8) * 0.28) * amplitude
        let midDeg = (cfg.minDeg + cfg.maxDeg) * 0.5
        let halfDeg = (cfg.maxDeg - cfg.minDeg) * 0.5
        let scarfAngle = midDeg + wave * halfDeg
        let stretchX = CGFloat(1.0 + (0.028 + 0.042 * clock.flightBlend) * sin(clock.scarfPhase * 1.4))

        ZStack {
            // 1. Trailing flowing pink tongue-scarf behind shoulder contour
            staticSprite(rig.scarf, side: side)
                .scaleEffect(x: stretchX, y: 1.0, anchor: cfg.pivot)
                .rotationEffect(.degrees(scarfAngle), anchor: cfg.pivot)

            // 2. Core Greninja shinobi body
            staticSprite(rig.body, side: side)

            // 3. Natural ninja eye blink overlay
            if clock.blinkOpacity > 0.01, let blinkImg = rig.blink {
                staticSprite(blinkImg, side: side)
                    .opacity(clock.blinkOpacity)
            }
        }
        .frame(width: side, height: side)
    }

    private func staticSprite(_ img: NSImage, side: CGFloat) -> some View {
        Image(nsImage: img)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: side, height: side)
    }

    // MARK: - GPU Back Aura

    @ViewBuilder
    private func gpuBackAura(panelSize: CGSize, spriteSide: CGFloat, t: TimeInterval, floatY: CGFloat) -> some View {
        let shadowScale = CGFloat(max(0.72, 1.0 - Double(floatY) * 0.012))
        let shadowColor: Color = {
            if store.state == .action {
                return Color(red: 0.06, green: 0.86, blue: 1.0)
            }
            return store.species == .lugia
                ? Color(red: 0.18, green: 0.34, blue: 0.62)
                : Color(red: 0.10, green: 0.28, blue: 0.52)
        }()

        // Soft ambient floating shadow below character
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [shadowColor.opacity(store.state == .action ? 0.26 : 0.16), .clear],
                    center: .center,
                    startRadius: 2,
                    endRadius: spriteSide * 0.27
                )
            )
            .frame(width: spriteSide * 0.54, height: spriteSide * 0.12)
            .scaleEffect(shadowScale)
            .position(x: panelSize.width * 0.5, y: panelSize.height * 0.57 + spriteSide * 0.45)

        // Species + state luminous breathing aura behind character
        let auraInfo: (colors: [Color], diameter: CGFloat, opacity: Double) = {
            let boost = store.isHovered ? 0.10 : 0.0
            switch (store.species, store.state) {
            case (.lugia, .idle):
                return (
                    [Color(red: 0.72, green: 0.94, blue: 1.0), Color(red: 0.48, green: 0.78, blue: 1.0).opacity(0.45), .clear],
                    spriteSide * 1.08,
                    0.16 + boost + 0.06 * sin(t * 1.9)
                )
            case (.lugia, .action):
                return (
                    [Color(red: 0.85, green: 0.99, blue: 1.0), Color(red: 0.05, green: 0.86, blue: 1.0), Color(red: 0.08, green: 0.48, blue: 0.95).opacity(0.45), .clear],
                    spriteSide * 1.30,
                    0.34 + 0.10 * sin(t * 7.5)
                )
            case (.lugia, .happy):
                return (
                    [Color(red: 1.0, green: 0.95, blue: 0.72), Color(red: 0.65, green: 0.93, blue: 1.0).opacity(0.65), .clear],
                    spriteSide * 1.16,
                    0.22 + 0.08 * sin(t * 4.2)
                )
            case (.lugia, .sleep):
                return (
                    [Color(red: 0.54, green: 0.72, blue: 1.0), Color(red: 0.24, green: 0.38, blue: 0.72).opacity(0.4), .clear],
                    spriteSide * 1.00,
                    0.12 + 0.05 * sin(t * 0.95)
                )

            case (.greninja, .idle):
                return (
                    [Color(red: 0.32, green: 0.88, blue: 1.0), Color(red: 0.16, green: 0.44, blue: 0.88).opacity(0.48), .clear],
                    spriteSide * 1.06,
                    0.17 + boost + 0.05 * sin(t * 2.2)
                )
            case (.greninja, .action):
                return (
                    [Color(red: 0.82, green: 1.0, blue: 1.0), Color(red: 0.0, green: 0.90, blue: 1.0), Color(red: 0.06, green: 0.42, blue: 0.96).opacity(0.5), .clear],
                    spriteSide * 1.32,
                    0.36 + 0.10 * sin(t * 8.2)
                )
            case (.greninja, .happy):
                return (
                    [Color(red: 1.0, green: 0.74, blue: 0.88), Color(red: 0.46, green: 0.92, blue: 1.0).opacity(0.65), .clear],
                    spriteSide * 1.16,
                    0.24 + 0.07 * sin(t * 4.4)
                )
            case (.greninja, .sleep):
                return (
                    [Color(red: 0.38, green: 0.68, blue: 0.98), Color(red: 0.14, green: 0.28, blue: 0.62).opacity(0.4), .clear],
                    spriteSide * 1.00,
                    0.12 + 0.04 * sin(t * 0.95)
                )
            }
        }()

        Circle()
            .fill(
                RadialGradient(
                    colors: auraInfo.colors,
                    center: .center,
                    startRadius: spriteSide * 0.06,
                    endRadius: auraInfo.diameter * 0.5
                )
            )
            .frame(width: auraInfo.diameter, height: auraInfo.diameter)
            .opacity(auraInfo.opacity)
            .position(x: panelSize.width * 0.5, y: panelSize.height * 0.57)
            .offset(y: floatY)
    }

    private var accentGlowColor: Color {
        switch (store.species, store.state) {
        case (_, .action): return Color(red: 0.08, green: 0.90, blue: 1.0)
        case (.lugia, .idle): return Color(red: 0.58, green: 0.89, blue: 1.0)
        case (.lugia, .happy): return Color(red: 1.0, green: 0.92, blue: 0.62)
        case (.lugia, .sleep): return Color(red: 0.45, green: 0.64, blue: 0.96)
        case (.greninja, .idle): return Color(red: 0.25, green: 0.88, blue: 1.0)
        case (.greninja, .happy): return Color(red: 1.0, green: 0.68, blue: 0.84)
        case (.greninja, .sleep): return Color(red: 0.40, green: 0.72, blue: 0.98)
        }
    }

    // MARK: - Motion Physics & Pokéball Swap Transform

    private struct MotionState {
        let floatY: CGFloat
        let tiltDeg: Double
        let scaleX: CGFloat
        let scaleY: CGFloat
    }

    private struct SwapTransform {
        let active: Bool
        let progress: Double
        let scale: CGFloat
        let opacity: Double
    }

    private func computeSwapTransform(now: Date) -> SwapTransform {
        let dt = now.timeIntervalSince(store.swapStartTime)
        let duration = 0.46
        guard dt >= 0 && dt < duration else {
            return SwapTransform(active: false, progress: 1.0, scale: 1.0, opacity: 1.0)
        }
        let p = dt / duration
        let mid = 0.46
        if p < mid {
            // Recall shrink into Pokéball light
            let k = p / mid
            let ease = k * k
            return SwapTransform(
                active: true,
                progress: p,
                scale: CGFloat(1.0 - ease * 0.86),
                opacity: max(0.0, 1.0 - ease * 1.15)
            )
        } else {
            // Release spring-pop out of Pokéball light
            let k = (p - mid) / (1.0 - mid)
            let overshoot = 1.0 + sin(k * .pi) * 0.14 * (1.0 - k * 0.4)
            let scale = 0.22 + (1.0 - 0.22) * (1.0 - pow(1.0 - k, 3.0)) * overshoot
            return SwapTransform(
                active: true,
                progress: p,
                scale: CGFloat(scale),
                opacity: min(1.0, k * 2.2)
            )
        }
    }

    private func computeMotion(t: TimeInterval, now: Date, clock: PetMotionClock.Snapshot) -> MotionState {
        var floatY: Double = 0
        var tilt: Double = 0
        var breatheY: Double = 0
        var breatheX: Double = 0

        switch (store.species, store.state) {
        case (.lugia, .idle):
            // Synchronized aerodynamic body lift: body surges upward (-y) right on each powerful downstroke!
            let wingLift = cos(clock.wingPhase - 0.55) * (4.6 + clock.flightBlend * 5.2)
            let secondaryDrift = sin(t * 0.92) * 2.2 * (1.0 - clock.flightBlend * 0.5)
            floatY = wingLift + secondaryDrift
            tilt = sin(t * 1.32 + 0.5) * (2.4 - clock.flightBlend * 0.8)
            breatheY = sin(clock.wingPhase) * 0.015
            breatheX = -breatheY * 0.45

        case (.greninja, .idle):
            // Agile shinobi poise breathing + dynamic leaping arc when patrolling
            floatY = sin(t * 2.4) * 3.4 * (1.0 - clock.flightBlend * 0.6) - Double(store.patrolHopY)
            tilt = sin(t * 1.65) * 1.5
            breatheY = sin(t * 2.4) * 0.020
            breatheX = -breatheY * 0.42

        case (_, .action):
            floatY = sin(t * 5.2) * 5.2 + cos(t * 10.5) * 1.2
            tilt = sin(t * 4.4) * 3.2 + (store.isFlipped ? 3.2 : -3.2)
            breatheY = sin(t * 5.8) * 0.024
            breatheX = sin(t * 5.8 + .pi * 0.5) * 0.014

        case (_, .happy):
            floatY = sin(t * 4.6) * 8.0
            tilt = sin(t * 4.8) * 4.6
            breatheY = sin(t * 4.6) * 0.022
            breatheX = -breatheY * 0.5

        case (_, .sleep):
            floatY = sin(t * 0.95) * (store.species == .lugia ? 3.8 : 2.2)
            tilt = sin(t * 0.68) * 1.2 + (store.isFlipped ? -2.0 : 2.0)
            breatheY = sin(t * 0.95) * 0.026
            breatheX = sin(t * 0.95) * 0.012
        }

        // Playful elastic bounce impulse on petting / swap arrival
        let petDt = now.timeIntervalSince(store.petBurstTime)
        if petDt >= 0 && petDt < 1.1 {
            let decay = exp(-petDt * 4.2)
            floatY -= abs(sin(petDt * 12.5)) * 15.0 * decay
            let squash = sin(petDt * 16.0) * 0.075 * decay
            breatheY += squash
            breatheX -= squash * 0.65
        }

        // Crisp launch recoil on Aeroblast / Water Shuriken cast
        let actDt = now.timeIntervalSince(store.actionBurstTime)
        if actDt >= 0 && actDt < 0.7 {
            let decay = exp(-actDt * 5.0)
            let pulse = sin(actDt * 14.0) * 0.06 * decay
            breatheX += pulse
            breatheY += pulse
        }

        // Hover & grab tactile lift
        if store.isGrabbed {
            floatY -= 5.0
            breatheX += 0.025
            breatheY += 0.025
        } else if store.isHovered {
            floatY -= 2.5
            breatheX += 0.012
            breatheY += 0.012
        }

        tilt += store.dragTiltDegrees + store.patrolBankDegrees

        return MotionState(
            floatY: CGFloat(floatY),
            tiltDeg: tilt,
            scaleX: CGFloat(1.0 + breatheX),
            scaleY: CGFloat(1.0 + breatheY)
        )
    }

    // MARK: - Canvas Back Rings (Aeroblast / Water Shuriken / Happy Pulse)

    private func drawBackRings(
        ctx: inout GraphicsContext,
        size: CGSize,
        t: TimeInterval,
        now: Date,
        spriteSide: CGFloat,
        floatY: CGFloat
    ) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.57 + floatY)

        switch store.state {
        case .action:
            if store.species == .lugia {
                // Lugia: Rotating concentric icy-cyan Aeroblast energy rings
                for ringIndex in 0..<3 {
                    let phase = (t * 0.95 + Double(ringIndex) * 0.33).truncatingRemainder(dividingBy: 1.0)
                    let r = spriteSide * (0.34 + CGFloat(phase) * 0.31)
                    let alpha = sin(phase * .pi) * 0.58
                    let spin = t * (ringIndex % 2 == 0 ? 2.4 : -1.9) + Double(ringIndex) * 1.1

                    var arc = Path()
                    arc.addArc(
                        center: center,
                        radius: r,
                        startAngle: .radians(spin),
                        endAngle: .radians(spin + .pi * 1.42),
                        clockwise: false
                    )
                    ctx.stroke(
                        arc,
                        with: .color(Color(red: 0.45, green: 0.95, blue: 1.0).opacity(alpha)),
                        style: StrokeStyle(lineWidth: 2.4 - CGFloat(phase) * 1.1, lineCap: .round)
                    )
                }
            } else {
                // Greninja: Spinning glowing 4-pointed cyan Water Shuriken vortex rings!
                for ringIndex in 0..<2 {
                    let r = spriteSide * (ringIndex == 0 ? 0.56 : 0.44)
                    let spin = t * (ringIndex == 0 ? 4.8 : -3.4)
                    let alpha = ringIndex == 0 ? 0.52 : 0.38
                    drawShurikenRing(ctx: &ctx, center: center, radius: r, rotation: spin, alpha: alpha)
                }
            }

            // Shared crisp cyan shockwave on fresh action cast
            let actDt = now.timeIntervalSince(store.actionBurstTime)
            if actDt >= 0 && actDt < 0.9 {
                let p = actDt / 0.9
                let r = spriteSide * (0.26 + CGFloat(p) * 0.42)
                let ringRect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                ctx.stroke(
                    Path(ellipseIn: ringRect),
                    with: .color(Color(red: 0.72, green: 0.98, blue: 1.0).opacity((1.0 - p) * 0.74)),
                    lineWidth: CGFloat(3.5 * (1.0 - p))
                )
            }

        case .happy:
            let petDt = now.timeIntervalSince(store.petBurstTime)
            if petDt >= 0 && petDt < 0.75 {
                let p = petDt / 0.75
                let r = spriteSide * (0.28 + CGFloat(p) * 0.34)
                let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                let ringColor = store.species == .lugia
                    ? Color(red: 1.0, green: 0.93, blue: 0.65)
                    : Color(red: 1.0, green: 0.72, blue: 0.86)
                ctx.stroke(
                    Path(ellipseIn: rect),
                    with: .color(ringColor.opacity((1.0 - p) * 0.65)),
                    lineWidth: CGFloat(2.6 * (1.0 - p))
                )
            }

        case .idle, .sleep:
            break
        }
    }

    // MARK: - Canvas Front VFX (Species-Tuned + Patrol Trail)

    private func drawFrontVFX(
        ctx: inout GraphicsContext,
        size: CGSize,
        t: TimeInterval,
        now: Date,
        spriteSide: CGFloat,
        floatY: CGFloat,
        clock: PetMotionClock.Snapshot
    ) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.57 + floatY)

        // Dynamic trailing wind / water-mist slipstream during cruising patrol!
        if clock.flightBlend > 0.08 {
            drawPatrolSlipstream(ctx: &ctx, center: center, t: t, spriteSide: spriteSide, energy: clock.flightBlend)
        }

        switch (store.species, store.state) {
        case (.lugia, .idle):
            for i in 0..<8 {
                let fi = Double(i)
                let angle = t * (0.34 + fi * 0.04) + fi * (.pi * 2.0 / 8.0)
                let rx = spriteSide * CGFloat(0.42 + 0.12 * sin(t * 0.7 + fi))
                let ry = spriteSide * CGFloat(0.36 + 0.10 * cos(t * 0.6 + fi * 1.3))
                let px = center.x + CGFloat(cos(angle)) * rx
                let py = center.y + CGFloat(sin(angle)) * ry - CGFloat((t * 8.0 + fi * 13.0).truncatingRemainder(dividingBy: 18.0)) * 0.4
                let twinkle = 0.28 + 0.52 * (0.5 + 0.5 * sin(t * 2.6 + fi * 1.9))
                let moteSize = CGFloat(2.4 + 1.8 * (0.5 + 0.5 * sin(t * 1.8 + fi)))
                drawGlowingDot(ctx: &ctx, at: CGPoint(x: px, y: py), radius: moteSize, color: i % 2 == 0 ? Color(red: 0.76, green: 0.96, blue: 1.0) : .white, alpha: twinkle)
            }

        case (.greninja, .idle):
            // Drifting cyan water droplets + faint pale sakura petals
            for i in 0..<6 {
                let fi = Double(i)
                let cycle = (t * 0.42 + fi * 0.18).truncatingRemainder(dividingBy: 1.0)
                let angle = fi * (.pi * 2.0 / 6.0) + sin(t * 1.1 + fi) * 0.3
                let dist = spriteSide * CGFloat(0.38 + 0.12 * sin(fi * 2.1))
                let px = center.x + CGFloat(cos(angle)) * dist
                let py = center.y + CGFloat(sin(angle)) * dist * 0.75 - CGFloat(cycle) * spriteSide * 0.18
                let alpha = sin(cycle * .pi) * 0.72
                drawWaterDroplet(ctx: &ctx, center: CGPoint(x: px, y: py), size: CGFloat(4.2 + (i % 2 == 0 ? 1.4 : 0)), alpha: alpha)
            }
            for i in 0..<5 {
                let fi = Double(i)
                let cycle = (t * 0.26 + fi * 0.21).truncatingRemainder(dividingBy: 1.0)
                let windDir: CGFloat = store.isFlipped ? -1.0 : 1.0
                let startX = center.x - windDir * spriteSide * 0.44
                let px = startX + windDir * CGFloat(cycle) * spriteSide * 0.92
                let py = center.y - spriteSide * 0.34 + CGFloat(cycle) * spriteSide * 0.62 + CGFloat(sin(t * 2.5 + fi * 1.7) * 9.0)
                let alpha = sin(cycle * .pi) * 0.65
                drawSakuraPetal(ctx: &ctx, center: CGPoint(x: px, y: py), size: CGFloat(5.2 + Double(i % 2)), angle: t * 1.8 + fi * 1.3, alpha: alpha)
            }

        case (.lugia, .action):
            // Sweeping Aeroblast wind-ribbon arcs + high-energy icy-cyan sparks
            for i in 0..<4 {
                let fi = Double(i)
                let speed = 2.8 + fi * 0.45
                let baseAngle = t * speed + fi * (.pi * 0.5)
                let rX = spriteSide * CGFloat(0.46 + 0.08 * sin(t * 3.0 + fi))
                let rY = spriteSide * CGFloat(0.24 + 0.06 * cos(t * 2.6 + fi))
                let yOffset = CGFloat(sin(fi * 1.7)) * spriteSide * 0.16

                var ribbon = Path()
                let steps = 16
                for s in 0...steps {
                    let frac = Double(s) / Double(steps)
                    let a = baseAngle + frac * 1.55
                    let x = center.x + CGFloat(cos(a)) * rX
                    let y = center.y + yOffset + CGFloat(sin(a)) * rY
                    if s == 0 { ribbon.move(to: CGPoint(x: x, y: y)) } else { ribbon.addLine(to: CGPoint(x: x, y: y)) }
                }
                let alpha = 0.38 + 0.32 * (0.5 + 0.5 * sin(t * 6.0 + fi * 1.5))
                ctx.stroke(
                    ribbon,
                    with: .color(Color(red: 0.58, green: 0.97, blue: 1.0).opacity(alpha)),
                    style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round)
                )
            }
            for i in 0..<16 {
                let fi = Double(i)
                let cycle = (t * 1.25 + fi * 0.19).truncatingRemainder(dividingBy: 1.0)
                let angle = t * (2.6 + (fi.truncatingRemainder(dividingBy: 3.0)) * 0.55) + fi * 0.78
                let dist = spriteSide * CGFloat(0.24 + cycle * 0.36)
                let px = center.x + CGFloat(cos(angle)) * dist
                let py = center.y + CGFloat(sin(angle)) * dist * 0.78
                let alpha = sin(cycle * .pi) * 0.92
                let starR = CGFloat(3.2 + (i % 3 == 0 ? 2.4 : 0.8))
                let col = i % 3 == 0 ? Color.white : Color(red: 0.25, green: 0.93, blue: 1.0)
                drawFourPointStar(ctx: &ctx, center: CGPoint(x: px, y: py), radius: starR, color: col, alpha: alpha)
            }

        case (.greninja, .action):
            // Sharp radial water-slash crescent arcs + orbiting cyan shuriken sparks!
            for i in 0..<5 {
                let fi = Double(i)
                let slashCycle = (t * 2.1 + fi * 0.2).truncatingRemainder(dividingBy: 1.0)
                let baseA = fi * (.pi * 2.0 / 5.0) + t * 3.8
                let radius = spriteSide * CGFloat(0.36 + slashCycle * 0.26)
                let alpha = sin(slashCycle * .pi) * 0.85

                var slash = Path()
                slash.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .radians(baseA),
                    endAngle: .radians(baseA + 0.82),
                    clockwise: false
                )
                ctx.stroke(
                    slash,
                    with: .color(Color(red: 0.45, green: 0.98, blue: 1.0).opacity(alpha)),
                    style: StrokeStyle(lineWidth: CGFloat(3.2 * (1.0 - slashCycle * 0.45)), lineCap: .round)
                )
            }
            for i in 0..<14 {
                let fi = Double(i)
                let cycle = (t * 1.45 + fi * 0.17).truncatingRemainder(dividingBy: 1.0)
                let a = t * 3.6 + fi * (.pi * 2.0 / 14.0)
                let dist = spriteSide * CGFloat(0.26 + cycle * 0.34)
                let px = center.x + CGFloat(cos(a)) * dist
                let py = center.y + CGFloat(sin(a)) * dist * 0.85
                let alpha = sin(cycle * .pi) * 0.95
                let col = i % 3 == 0 ? Color.white : Color(red: 0.15, green: 0.94, blue: 1.0)
                drawFourPointStar(ctx: &ctx, center: CGPoint(x: px, y: py), radius: CGFloat(3.6 + (i % 2 == 0 ? 1.8 : 0.4)), color: col, alpha: alpha)
            }

        case (.lugia, .happy):
            for i in 0..<12 {
                let fi = Double(i)
                let cycle = (t * 0.58 + fi * 0.17).truncatingRemainder(dividingBy: 1.0)
                let angle = fi * (.pi * 2.0 / 12.0) + sin(t * 1.6 + fi) * 0.25
                let spread = spriteSide * CGFloat(0.36 + 0.18 * sin(fi * 2.3))
                let px = center.x + CGFloat(cos(angle)) * spread
                let py = center.y + CGFloat(sin(angle)) * spread * 0.75 - CGFloat(cycle) * spriteSide * 0.24
                let alpha = sin(cycle * .pi) * 0.92
                let starR = CGFloat(3.6 + 2.6 * (0.5 + 0.5 * sin(t * 5.2 + fi * 1.7)))
                let col = i % 2 == 0
                    ? Color(red: 1.0, green: 0.93, blue: 0.58)
                    : Color(red: 0.78, green: 0.96, blue: 1.0)
                drawFourPointStar(ctx: &ctx, center: CGPoint(x: px, y: py), radius: starR, color: col, alpha: alpha)
            }
            drawHappyBurst(ctx: &ctx, center: center, now: now, spriteSide: spriteSide, isSakura: false)

        case (.greninja, .happy):
            // Joyful fluttering sakura petal swirl + cyan water-mist glints!
            for i in 0..<12 {
                let fi = Double(i)
                let cycle = (t * 0.55 + fi * 0.16).truncatingRemainder(dividingBy: 1.0)
                let angle = fi * (.pi * 2.0 / 12.0) + sin(t * 1.8 + fi) * 0.35
                let spread = spriteSide * CGFloat(0.34 + 0.18 * sin(fi * 2.1))
                let px = center.x + CGFloat(cos(angle)) * spread
                let py = center.y + CGFloat(sin(angle)) * spread * 0.78 - CGFloat(cycle) * spriteSide * 0.26
                let alpha = sin(cycle * .pi) * 0.92
                if i % 3 == 0 {
                    drawFourPointStar(ctx: &ctx, center: CGPoint(x: px, y: py), radius: 4.0, color: Color(red: 0.60, green: 0.96, blue: 1.0), alpha: alpha)
                } else {
                    drawSakuraPetal(ctx: &ctx, center: CGPoint(x: px, y: py), size: 6.4, angle: t * 2.6 + fi * 1.4, alpha: alpha)
                }
            }
            drawHappyBurst(ctx: &ctx, center: center, now: now, spriteSide: spriteSide, isSakura: true)

        case (_, .sleep):
            // Peaceful rising translucent Zzz bubbles from character's head (left-facing when unflipped)
            let headDir: CGFloat = store.isFlipped ? 1.0 : -1.0
            let origin = CGPoint(x: center.x + headDir * spriteSide * 0.22, y: center.y - spriteSide * 0.22)
            let glyphs: [(String, CGFloat)] = [("Z", 15), ("z", 12), ("z", 9.5)]
            for i in 0..<3 {
                let fi = Double(i)
                let cycle = (t * 0.32 + fi * 0.333).truncatingRemainder(dividingBy: 1.0)
                let xDrift = headDir * CGFloat(cycle * 22.0) + CGFloat(sin(cycle * .pi * 2.0 + fi) * 5.0)
                let yRise = -CGFloat(cycle) * spriteSide * 0.34
                let alpha = sin(cycle * .pi) * 0.85
                let scale = 0.72 + cycle * 0.45

                let (label, fontSize) = glyphs[i]
                let text = Text(label)
                    .font(.system(size: fontSize * CGFloat(scale), weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.82, green: 0.93, blue: 1.0).opacity(alpha))
                let resolved = ctx.resolve(text)
                ctx.draw(resolved, at: CGPoint(x: origin.x + xDrift, y: origin.y + yRise), anchor: .center)
            }
        }
    }

    private func drawPatrolSlipstream(ctx: inout GraphicsContext, center: CGPoint, t: TimeInterval, spriteSide: CGFloat, energy: Double) {
        // Trail streams behind the travel direction: facing left (!isFlipped) -> streams to +X; facing right -> streams to -X
        let trailDir: CGFloat = store.isFlipped ? -1.0 : 1.0
        for i in 0..<4 {
            let fi = Double(i)
            let cycle = (t * 2.4 + fi * 0.25).truncatingRemainder(dividingBy: 1.0)
            let yOff = CGFloat((fi - 1.5) * Double(spriteSide) * 0.14)
            let startX = center.x + trailDir * spriteSide * CGFloat(0.20 + cycle * 0.14)
            let len = spriteSide * CGFloat(0.24 + (1.0 - cycle) * 0.14)

            var streak = Path()
            streak.move(to: CGPoint(x: startX, y: center.y + yOff))
            streak.addQuadCurve(
                to: CGPoint(x: startX + trailDir * len, y: center.y + yOff + CGFloat(sin(t * 6.0 + fi) * 5.0)),
                control: CGPoint(x: startX + trailDir * len * 0.5, y: center.y + yOff - 4.0)
            )
            let alpha = sin(cycle * .pi) * 0.55 * energy
            let col = store.species == .lugia
                ? Color(red: 0.76, green: 0.96, blue: 1.0)
                : Color(red: 0.28, green: 0.92, blue: 1.0)
            ctx.stroke(
                streak,
                with: .color(col.opacity(alpha)),
                style: StrokeStyle(lineWidth: store.species == .lugia ? 2.0 : 2.4, lineCap: .round)
            )
        }
        if store.species == .greninja {
            // Trailing water-mist droplets behind leaping Greninja
            for i in 0..<5 {
                let fi = Double(i)
                let cycle = (t * 2.8 + fi * 0.2).truncatingRemainder(dividingBy: 1.0)
                let px = center.x + trailDir * spriteSide * CGFloat(0.24 + cycle * 0.36)
                let py = center.y + CGFloat(sin(fi * 2.3) * Double(spriteSide) * 0.22) + CGFloat(cycle * 8.0)
                drawWaterDroplet(ctx: &ctx, center: CGPoint(x: px, y: py), size: 4.5, alpha: sin(cycle * .pi) * 0.78 * energy)
            }
        }
    }

    private func drawHappyBurst(ctx: inout GraphicsContext, center: CGPoint, now: Date, spriteSide: CGFloat, isSakura: Bool) {
        let petDt = now.timeIntervalSince(store.petBurstTime)
        guard petDt >= 0 && petDt < 0.95 else { return }
        let p = petDt / 0.95
        let ease = 1.0 - pow(1.0 - p, 3.0)
        for i in 0..<10 {
            let fi = Double(i)
            let a = fi * (.pi * 2.0 / 10.0) + 0.3
            let dist = spriteSide * CGFloat(0.18 + ease * 0.42)
            let px = center.x + CGFloat(cos(a)) * dist
            let py = center.y + CGFloat(sin(a)) * dist - CGFloat(ease * 16.0)
            let alpha = (1.0 - p) * 0.95
            if isSakura && i % 2 == 0 {
                drawSakuraPetal(ctx: &ctx, center: CGPoint(x: px, y: py), size: CGFloat(6.8 * (1.0 - p * 0.25)), angle: a + p * 3.0, alpha: alpha)
            } else {
                let col = isSakura
                    ? Color(red: 0.56, green: 0.95, blue: 1.0)
                    : (i % 2 == 0 ? Color(red: 1.0, green: 0.90, blue: 0.45) : Color.white)
                drawFourPointStar(ctx: &ctx, center: CGPoint(x: px, y: py), radius: CGFloat(5.5 * (1.0 - p * 0.35)), color: col, alpha: alpha)
            }
        }
    }

    /// Red-White-Gold Pokéball recall/release swap burst VFX (~460ms).
    private func drawPokeballSwapVFX(
        ctx: inout GraphicsContext,
        size: CGSize,
        progress p: Double,
        spriteSide: CGFloat,
        floatY: CGFloat
    ) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.57 + floatY)
        let peak = sin(p * .pi) // Peaks right at the 50% swap midpoint

        // Central luminous white-gold Pokéball energy core flash
        let coreR = spriteSide * CGFloat(0.16 + peak * 0.34)
        let coreRect = CGRect(x: center.x - coreR, y: center.y - coreR, width: coreR * 2, height: coreR * 2)
        ctx.fill(
            Path(ellipseIn: coreRect),
            with: .radialGradient(
                Gradient(colors: [
                    Color.white.opacity(peak * 0.95),
                    Color(red: 1.0, green: 0.88, blue: 0.45).opacity(peak * 0.75),
                    Color(red: 1.0, green: 0.28, blue: 0.34).opacity(peak * 0.35),
                    .clear,
                ]),
                center: center,
                startRadius: 2,
                endRadius: coreR
            )
        )

        // Iconic Pokéball split-color expanding ring (crimson red top arc, pearlescent white bottom arc, gold rim)
        let ringR = spriteSide * CGFloat(0.14 + p * 0.48)
        let ringAlpha = (1.0 - pow(abs(p - 0.52) * 1.9, 2.0))
        if ringAlpha > 0.02 {
            var topArc = Path()
            topArc.addArc(center: center, radius: ringR, startAngle: .degrees(185), endAngle: .degrees(355), clockwise: false)
            ctx.stroke(
                topArc,
                with: .color(Color(red: 1.0, green: 0.24, blue: 0.32).opacity(ringAlpha * 0.95)),
                style: StrokeStyle(lineWidth: 4.2, lineCap: .round)
            )

            var bottomArc = Path()
            bottomArc.addArc(center: center, radius: ringR, startAngle: .degrees(5), endAngle: .degrees(175), clockwise: false)
            ctx.stroke(
                bottomArc,
                with: .color(Color.white.opacity(ringAlpha * 0.95)),
                style: StrokeStyle(lineWidth: 4.2, lineCap: .round)
            )

            // Golden inner aura ring
            let innerR = ringR * 0.72
            let innerRect = CGRect(x: center.x - innerR, y: center.y - innerR, width: innerR * 2, height: innerR * 2)
            ctx.stroke(
                Path(ellipseIn: innerRect),
                with: .color(Color(red: 1.0, green: 0.86, blue: 0.42).opacity(ringAlpha * 0.85)),
                lineWidth: 2.0
            )
        }

        // Radiant gold/white/red release sparks radiating out from midpoint
        if p > 0.32 {
            let sp = (p - 0.32) / 0.68
            for i in 0..<12 {
                let fi = Double(i)
                let a = fi * (.pi * 2.0 / 12.0) + 0.15
                let dist = spriteSide * CGFloat(0.12 + sp * 0.48)
                let pt = CGPoint(x: center.x + CGFloat(cos(a)) * dist, y: center.y + CGFloat(sin(a)) * dist)
                let col: Color = (i % 3 == 0)
                    ? Color(red: 1.0, green: 0.28, blue: 0.36)
                    : (i % 3 == 1 ? Color(red: 1.0, green: 0.88, blue: 0.42) : .white)
                drawFourPointStar(ctx: &ctx, center: pt, radius: CGFloat(6.2 * (1.0 - sp * 0.5)), color: col, alpha: (1.0 - sp) * 0.95)
            }
        }
    }

    // MARK: - Vector Drawing Primitives

    private func drawShurikenRing(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, rotation: Double, alpha: Double) {
        let inner = radius * 0.48
        var star = Path()
        for i in 0..<8 {
            let a = rotation + Double(i) * (.pi / 4.0)
            let r = (i % 2 == 0) ? radius : inner
            let pt = CGPoint(x: center.x + CGFloat(cos(a)) * r, y: center.y + CGFloat(sin(a)) * r)
            if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
        }
        star.closeSubpath()
        ctx.stroke(
            star,
            with: .color(Color(red: 0.28, green: 0.95, blue: 1.0).opacity(alpha)),
            style: StrokeStyle(lineWidth: 2.2, lineJoin: .round)
        )
    }

    private func drawWaterDroplet(ctx: inout GraphicsContext, center: CGPoint, size: CGFloat, alpha: Double) {
        guard alpha > 0.02 else { return }
        var drop = Path()
        drop.move(to: CGPoint(x: center.x, y: center.y - size))
        drop.addCurve(
            to: CGPoint(x: center.x, y: center.y + size * 0.8),
            control1: CGPoint(x: center.x + size * 0.85, y: center.y + size * 0.1),
            control2: CGPoint(x: center.x + size * 0.65, y: center.y + size * 0.8)
        )
        drop.addCurve(
            to: CGPoint(x: center.x, y: center.y - size),
            control1: CGPoint(x: center.x - size * 0.65, y: center.y + size * 0.8),
            control2: CGPoint(x: center.x - size * 0.85, y: center.y + size * 0.1)
        )
        drop.closeSubpath()
        ctx.fill(drop, with: .color(Color(red: 0.35, green: 0.92, blue: 1.0).opacity(alpha)))
        ctx.fill(
            Path(ellipseIn: CGRect(x: center.x - size * 0.22, y: center.y - size * 0.1, width: size * 0.36, height: size * 0.36)),
            with: .color(Color.white.opacity(alpha * 0.9))
        )
    }

    private func drawSakuraPetal(ctx: inout GraphicsContext, center: CGPoint, size: CGFloat, angle: Double, alpha: Double) {
        guard alpha > 0.02 else { return }
        ctx.drawLayer { layerCtx in
            layerCtx.translateBy(x: center.x, y: center.y)
            layerCtx.rotate(by: .radians(angle))
            var petal = Path()
            petal.move(to: CGPoint(x: 0, y: -size * 0.75))
            petal.addQuadCurve(to: CGPoint(x: 0, y: size * 0.75), control: CGPoint(x: size * 0.72, y: 0))
            petal.addQuadCurve(to: CGPoint(x: 0, y: -size * 0.75), control: CGPoint(x: -size * 0.72, y: 0))
            petal.closeSubpath()
            layerCtx.fill(petal, with: .color(Color(red: 1.0, green: 0.76, blue: 0.88).opacity(alpha)))
            layerCtx.stroke(petal, with: .color(Color.white.opacity(alpha * 0.55)), lineWidth: 0.7)
        }
    }

    private func drawGlowingDot(ctx: inout GraphicsContext, at pt: CGPoint, radius: CGFloat, color: Color, alpha: Double) {
        let haloR = radius * 2.2
        let haloRect = CGRect(x: pt.x - haloR, y: pt.y - haloR, width: haloR * 2, height: haloR * 2)
        ctx.fill(Path(ellipseIn: haloRect), with: .color(color.opacity(alpha * 0.28)))
        let midR = radius * 1.25
        let midRect = CGRect(x: pt.x - midR, y: pt.y - midR, width: midR * 2, height: midR * 2)
        ctx.fill(Path(ellipseIn: midRect), with: .color(color.opacity(alpha * 0.55)))
        let coreRect = CGRect(x: pt.x - radius * 0.55, y: pt.y - radius * 0.55, width: radius * 1.1, height: radius * 1.1)
        ctx.fill(Path(ellipseIn: coreRect), with: .color(.white.opacity(alpha)))
    }

    private func drawFourPointStar(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color, alpha: Double) {
        guard alpha > 0.02 else { return }
        let inner = radius * 0.28
        var path = Path()
        for i in 0..<8 {
            let angle = Double(i) * (.pi / 4.0) - .pi / 2.0
            let r = (i % 2 == 0) ? radius : inner
            let pt = CGPoint(x: center.x + CGFloat(cos(angle)) * r, y: center.y + CGFloat(sin(angle)) * r)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        ctx.fill(path, with: .color(color.opacity(alpha)))
        let dotR = radius * 0.25
        ctx.fill(
            Path(ellipseIn: CGRect(x: center.x - dotR, y: center.y - dotR, width: dotR * 2, height: dotR * 2)),
            with: .color(Color.white.opacity(alpha))
        )
    }

    private func whisperPill(text: String) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(accentGlowColor)
                .frame(width: 6, height: 6)
            Text(text)
                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.94, green: 0.98, blue: 1.0))
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.06, green: 0.12, blue: 0.25).opacity(0.86),
                            Color(red: 0.10, green: 0.20, blue: 0.36).opacity(0.82),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            accentGlowColor.opacity(0.68),
                            Color(red: 0.38, green: 0.68, blue: 1.0).opacity(0.32),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color(red: 0.04, green: 0.12, blue: 0.28).opacity(0.45), radius: 10, x: 0, y: 4)
        .fixedSize()
    }

    private func fallbackEmblem(side: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color(red: 0.72, green: 0.90, blue: 1.0).opacity(0.85),
                            Color(red: 0.14, green: 0.32, blue: 0.62).opacity(0.75),
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: side * 0.35
                    )
                )
                .frame(width: side * 0.62, height: side * 0.62)
            VStack(spacing: 4) {
                Text(store.species.displayName)
                    .font(.system(size: max(14, side * 0.11), weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.08, green: 0.18, blue: 0.36))
                Text(store.species.stateDisplayName(store.state))
                    .font(.system(size: max(10, side * 0.065), weight: .medium))
                    .foregroundColor(Color(red: 0.14, green: 0.32, blue: 0.56))
            }
        }
    }
}

// MARK: - Native First-Mouse Dock Button (Guaranteed First-Click Delivery on Non-Activating Panel)

final class FirstMouseButton: NSButton {
    private var hoverTracking: NSTrackingArea?
    private var isPointerInside: Bool = false

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        isBordered = false
        bezelStyle = .regularSquare
        setButtonType(.momentaryChange)
        focusRingType = .none
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override var mouseDownCanMoveWindow: Bool {
        false
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = hoverTracking {
            removeTrackingArea(existing)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        hoverTracking = area
    }

    override func mouseEntered(with event: NSEvent) {
        isPointerInside = true
        updateHighlight(pressed: false)
    }

    override func mouseExited(with event: NSEvent) {
        isPointerInside = false
        updateHighlight(pressed: false)
    }

    override func mouseDown(with event: NSEvent) {
        updateHighlight(pressed: true)
        super.mouseDown(with: event)
        updateHighlight(pressed: false)
    }

    private func updateHighlight(pressed: Bool) {
        if pressed {
            layer?.backgroundColor = NSColor.white.withAlphaComponent(0.24).cgColor
        } else if isPointerInside {
            layer?.backgroundColor = NSColor.white.withAlphaComponent(0.14).cgColor
        } else {
            layer?.backgroundColor = NSColor.clear.cgColor
        }
    }

    func setStyledTitle(_ text: String, color: NSColor, fontSize: CGFloat = 11.5, weight: NSFont.Weight = .semibold) {
        title = text
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let font = NSFont.systemFont(ofSize: fontSize, weight: weight)
        attributedTitle = NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph,
            ]
        )
    }
}

// MARK: - Conflict-Free AppKit Mouse, Native NSVisualEffectView Dock & WindowServer Hit-Backed Container

final class PetInteractiveView: NSView {
    private let store: LugiaPetStore
    private let hostingView: NSHostingView<LugiaPetView>
    private let contextMenuProvider: () -> NSMenu
    private let onManualCruise: () -> Void
    private let onDragBegan: () -> Void
    private let onPositionCommitted: (NSPoint) -> Void

    // Real native AppKit frosted-glass dock capsule + 3 real NSButtons (mounted ABOVE hostingView)
    let dockContainer: NSVisualEffectView
    let dockSwapButton: FirstMouseButton
    let dockCruiseButton: FirstMouseButton
    let dockMenuButton: FirstMouseButton
    private let divider1: NSView
    private let divider2: NSView

    // Subtle 0.012-alpha WindowServer backing shape covering ONLY the pet silhouette (+ dock bridge when visible)
    // so macOS WindowServer never drops clicks through transparent air gaps while keeping outer area 100% click-through!
    private let hitBackingLayer = CAShapeLayer()

    private var dragStartMouseScreen: NSPoint = .zero
    private var dragStartWindowOrigin: NSPoint = .zero
    private var lastDragMouseX: CGFloat = 0
    private var mouseDownModifiers: NSEvent.ModifierFlags = []
    private var isDragging: Bool = false
    private var isMenuOpen: Bool = false
    private var activeContextMenu: NSMenu? = nil
    private var pendingSingleClick: DispatchWorkItem?
    private var dockHideWorkItem: DispatchWorkItem?
    private var hoverTrackingArea: NSTrackingArea?
    private var hoverPollTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    private let dragThreshold: CGFloat = 7.5
    private let dockWidth: CGFloat = 192.0
    private let dockHeight: CGFloat = 30.0
    private let dockBottomPadding: CGFloat = 18.0

    init(
        store: LugiaPetStore,
        hostingView: NSHostingView<LugiaPetView>,
        contextMenuProvider: @escaping () -> NSMenu,
        onManualCruise: @escaping () -> Void,
        onDragBegan: @escaping () -> Void,
        onPositionCommitted: @escaping (NSPoint) -> Void
    ) {
        self.store = store
        self.hostingView = hostingView
        self.contextMenuProvider = contextMenuProvider
        self.onManualCruise = onManualCruise
        self.onDragBegan = onDragBegan
        self.onPositionCommitted = onPositionCommitted

        self.dockContainer = NSVisualEffectView(frame: .zero)
        self.dockSwapButton = FirstMouseButton(frame: .zero)
        self.dockCruiseButton = FirstMouseButton(frame: .zero)
        self.dockMenuButton = FirstMouseButton(frame: .zero)
        self.divider1 = NSView(frame: .zero)
        self.divider2 = NSView(frame: .zero)

        super.init(frame: NSRect(origin: .zero, size: store.sizePreset.panelSize))

        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor

        // Layer 0: WindowServer-solid 0.012-alpha hit backing (invisible to user, impenetrable to click-through drops)
        hitBackingLayer.fillColor = NSColor(calibratedWhite: 0.0, alpha: 0.012).cgColor
        hitBackingLayer.strokeColor = nil
        layer?.addSublayer(hitBackingLayer)

        // Layer 1: SwiftUI Living 2D Pet & VFX
        hostingView.frame = bounds
        hostingView.autoresizingMask = [.width, .height]
        addSubview(hostingView)

        // Layer 2: Real native AppKit NSVisualEffectView capsule + 3 real NSButtons
        setupNativeDock()
        layoutDockAndHitBacking()

        // Keep swap button title reactively synced whenever species changes from ANY source!
        store.$species
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateDockTitles()
            }
            .store(in: &cancellables)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stopHoverPolling()
    }

    override var isOpaque: Bool { false }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func layout() {
        super.layout()
        hostingView.frame = bounds
        layoutDockAndHitBacking()
    }

    private func setupNativeDock() {
        dockContainer.material = .hudWindow
        dockContainer.blendingMode = .behindWindow
        dockContainer.state = .active
        dockContainer.appearance = NSAppearance(named: .darkAqua)
        dockContainer.wantsLayer = true
        dockContainer.layer?.cornerRadius = dockHeight * 0.5
        dockContainer.layer?.masksToBounds = true
        dockContainer.layer?.borderWidth = 1.0
        dockContainer.layer?.borderColor = NSColor(calibratedRed: 0.45, green: 0.92, blue: 1.0, alpha: 0.58).cgColor
        dockContainer.layer?.backgroundColor = NSColor(calibratedRed: 0.05, green: 0.10, blue: 0.22, alpha: 0.76).cgColor
        dockContainer.isHidden = true
        dockContainer.alphaValue = 0.0

        dockSwapButton.target = self
        dockSwapButton.action = #selector(handleDockSwap(_:))
        dockSwapButton.toolTip = "一键切换宠物（洛奇亚 ↔ 甲贺忍蛙）"

        dockCruiseButton.target = self
        dockCruiseButton.action = #selector(handleDockCruise(_:))
        dockCruiseButton.toolTip = "立刻巡航一圈"

        dockMenuButton.target = self
        dockMenuButton.action = #selector(handleDockMenu(_:))
        dockMenuButton.toolTip = "打开完整菜单"

        for div in [divider1, divider2] {
            div.wantsLayer = true
            div.layer?.backgroundColor = NSColor.white.withAlphaComponent(0.18).cgColor
        }

        dockContainer.addSubview(dockSwapButton)
        dockContainer.addSubview(divider1)
        dockContainer.addSubview(dockCruiseButton)
        dockContainer.addSubview(divider2)
        dockContainer.addSubview(dockMenuButton)
        addSubview(dockContainer)

        updateDockTitles()
    }

    func updateDockTitles() {
        let isLugia = (store.species == .lugia)
        let swapText = isLugia ? "⇄ 忍蛙" : "⇄ 洛奇亚"
        let swapColor = isLugia
            ? NSColor(calibratedRed: 0.45, green: 0.95, blue: 1.0, alpha: 1.0)
            : NSColor(calibratedRed: 1.0, green: 0.90, blue: 0.56, alpha: 1.0)
        dockSwapButton.setStyledTitle(swapText, color: swapColor, fontSize: 11.5, weight: .semibold)
        dockCruiseButton.setStyledTitle("✦ 巡航", color: NSColor(calibratedRed: 0.93, green: 0.97, blue: 1.0, alpha: 1.0), fontSize: 11.5, weight: .semibold)
        dockMenuButton.setStyledTitle("⋯", color: NSColor(calibratedRed: 0.93, green: 0.97, blue: 1.0, alpha: 1.0), fontSize: 13.0, weight: .bold)

        let borderCol = isLugia
            ? NSColor(calibratedRed: 0.45, green: 0.92, blue: 1.0, alpha: 0.58)
            : NSColor(calibratedRed: 1.0, green: 0.72, blue: 0.86, alpha: 0.58)
        dockContainer.layer?.borderColor = borderCol.cgColor
    }

    private var dockFrameRect: NSRect {
        NSRect(
            x: round((bounds.width - dockWidth) * 0.5),
            y: dockBottomPadding,
            width: dockWidth,
            height: dockHeight
        )
    }

    private var petEllipseRect: NSRect {
        let cx = bounds.width * 0.5
        let cy = bounds.height * 0.43
        let rx = store.sizePreset.spriteSide * 0.50
        let ry = store.sizePreset.spriteSide * 0.48
        return NSRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2)
    }

    private func layoutDockAndHitBacking() {
        dockContainer.frame = dockFrameRect
        dockSwapButton.frame = NSRect(x: 0, y: 0, width: 86, height: dockHeight)
        divider1.frame = NSRect(x: 86, y: 7, width: 1, height: 16)
        dockCruiseButton.frame = NSRect(x: 87, y: 0, width: 66, height: dockHeight)
        divider2.frame = NSRect(x: 153, y: 7, width: 1, height: 16)
        dockMenuButton.frame = NSRect(x: 154, y: 0, width: 38, height: dockHeight)

        updateHitBackingPath()
    }

    private func updateHitBackingPath() {
        let path = CGMutablePath()
        path.addEllipse(in: petEllipseRect)
        if !dockContainer.isHidden {
            let bridgeTop = petEllipseRect.minY + 18.0
            let df = dockFrameRect
            let bridgeRect = NSRect(
                x: df.minX - 6,
                y: df.minY - 4,
                width: df.width + 12,
                height: max(df.height + 8, bridgeTop - (df.minY - 4))
            )
            path.addRoundedRect(in: bridgeRect, cornerWidth: 15, cornerHeight: 15)
        }
        hitBackingLayer.frame = bounds
        hitBackingLayer.path = path
    }

    // MARK: - Rock-Solid 12Hz Global Mouse Hover Polling

    func startHoverPolling() {
        hoverPollTimer?.invalidate()
        let timer = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
            self?.evaluateGlobalMouseHover()
        }
        timer.tolerance = 0.02
        RunLoop.main.add(timer, forMode: .common)
        hoverPollTimer = timer
    }

    func stopHoverPolling() {
        hoverPollTimer?.invalidate()
        hoverPollTimer = nil
    }

    private func evaluateGlobalMouseHover() {
        guard let panel = window, panel.isVisible, !store.isAnimationPaused else {
            return
        }
        if isMenuOpen || isDragging {
            showDock(animated: true)
            return
        }

        let mouseScreen = NSEvent.mouseLocation
        let unifiedLocal = petEllipseRect.union(dockFrameRect.insetBy(dx: -8, dy: -8))
        let unifiedScreen = panel.convertToScreen(unifiedLocal)

        if unifiedScreen.contains(mouseScreen) {
            showDock(animated: true)
        } else if store.isDockVisible {
            scheduleHideDock()
        }
    }

    func setDockVisibleForTesting(_ visible: Bool) {
        dockHideWorkItem?.cancel()
        dockHideWorkItem = nil
        dockContainer.isHidden = !visible
        dockContainer.alphaValue = visible ? 1.0 : 0.0
        store.isHovered = visible
        store.isDockVisible = visible
        updateHitBackingPath()
        window?.invalidateShadow()
    }

    private func showDock(animated: Bool) {
        dockHideWorkItem?.cancel()
        dockHideWorkItem = nil
        store.isHovered = true
        guard dockContainer.isHidden || !store.isDockVisible || dockContainer.alphaValue < 0.99 else {
            return
        }
        store.isDockVisible = true
        dockContainer.isHidden = false
        updateHitBackingPath()
        window?.invalidateShadow()

        if animated {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.14
                dockContainer.animator().alphaValue = 1.0
            }
        } else {
            dockContainer.alphaValue = 1.0
        }
    }

    private func scheduleHideDock() {
        guard dockHideWorkItem == nil else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.dockHideWorkItem = nil
            guard !self.isMenuOpen, !self.isDragging else { return }
            if let panel = self.window {
                let unifiedLocal = self.petEllipseRect.union(self.dockFrameRect.insetBy(dx: -8, dy: -8))
                if panel.convertToScreen(unifiedLocal).contains(NSEvent.mouseLocation) {
                    return
                }
            }
            self.hideDockNow(animated: true)
        }
        dockHideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55, execute: work)
    }

    private func hideDockNow(animated: Bool) {
        dockHideWorkItem?.cancel()
        dockHideWorkItem = nil
        store.isHovered = false
        store.isDockVisible = false
        if animated {
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.18
                dockContainer.animator().alphaValue = 0.0
            }, completionHandler: { [weak self] in
                guard let self, !self.store.isDockVisible else { return }
                self.dockContainer.isHidden = true
                self.updateHitBackingPath()
                self.window?.invalidateShadow()
            })
        } else {
            dockContainer.alphaValue = 0.0
            dockContainer.isHidden = true
            updateHitBackingPath()
            window?.invalidateShadow()
        }
    }

    // MARK: - Native NSButton Actions

    @objc private func handleDockSwap(_ sender: Any?) {
        pendingSingleClick?.cancel()
        pendingSingleClick = nil
        store.toggleSpecies()
    }

    @objc private func handleDockCruise(_ sender: Any?) {
        pendingSingleClick?.cancel()
        pendingSingleClick = nil
        hideDockNow(animated: false)
        onManualCruise()
    }

    @objc private func handleDockMenu(_ sender: Any?) {
        let anchor = NSPoint(x: dockFrameRect.maxX - 19, y: dockFrameRect.maxY + 4)
        popContextMenu(at: anchor)
    }

    // MARK: - Clean Native Hit-Testing (NSButtons Native, Pet Body Interactive, Outer Corners Click-Through)

    override func hitTest(_ point: NSPoint) -> NSView? {
        let local = convert(point, from: superview)
        guard bounds.contains(local) else { return nil }

        // 1. Real native AppKit NSButtons inside visible dockContainer receive events directly!
        if !dockContainer.isHidden && dockContainer.frame.contains(local) {
            if let hit = dockContainer.hitTest(local) {
                return hit
            }
            return dockContainer
        }

        // 2. Pet silhouette ellipse routes to PetInteractiveView (drag / click / double-click / Shift+Click / right-click)
        let e = petEllipseRect
        let cx = e.midX
        let cy = e.midY
        let rx = max(1, e.width * 0.5)
        let ry = max(1, e.height * 0.5)
        let dx = (local.x - cx) / rx
        let dy = (local.y - cy) / ry
        if dx * dx + dy * dy <= 1.0 {
            return self
        }

        // 3. Outer transparent area (e.g., corner (2, 2)) passes clicks straight through!
        return nil
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let existing = hoverTrackingArea {
            removeTrackingArea(existing)
        }
        let unified = petEllipseRect.union(dockFrameRect.insetBy(dx: -8, dy: -8))
        let area = NSTrackingArea(
            rect: unified,
            options: [.mouseEnteredAndExited, .activeAlways],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        hoverTrackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        showDock(animated: true)
    }

    override func mouseExited(with event: NSEvent) {
        if !isMenuOpen && !isDragging {
            scheduleHideDock()
        }
    }

    override func mouseDown(with event: NSEvent) {
        guard let panel = window else { return }
        showDock(animated: true)
        let local = convert(event.locationInWindow, from: nil)
        mouseDownModifiers = event.modifierFlags.union(NSEvent.modifierFlags)

        // Control + Left Click = MacBook secondary context menu
        if mouseDownModifiers.contains(.control) {
            popContextMenu(at: local)
            return
        }

        onDragBegan()
        dragStartMouseScreen = NSEvent.mouseLocation
        dragStartWindowOrigin = panel.frame.origin
        lastDragMouseX = dragStartMouseScreen.x
        isDragging = false
        store.isGrabbed = true
        store.noteUserActivity()
    }

    override func mouseDragged(with event: NSEvent) {
        guard let panel = window else { return }
        let current = NSEvent.mouseLocation
        let dx = current.x - dragStartMouseScreen.x
        let dy = current.y - dragStartMouseScreen.y

        if !isDragging && hypot(dx, dy) >= dragThreshold {
            isDragging = true
            pendingSingleClick?.cancel()
            pendingSingleClick = nil
        }

        guard isDragging else { return }
        let deltaStepX = current.x - lastDragMouseX
        lastDragMouseX = current.x
        store.updateDragTilt(deltaX: deltaStepX)

        var nextOrigin = NSPoint(
            x: dragStartWindowOrigin.x + dx,
            y: dragStartWindowOrigin.y + dy
        )
        nextOrigin = clampedOrigin(nextOrigin, size: panel.frame.size)
        panel.setFrameOrigin(nextOrigin)
    }

    override func mouseUp(with event: NSEvent) {
        store.isGrabbed = false
        store.endDragTilt()

        if isDragging {
            isDragging = false
            if let origin = window?.frame.origin {
                onPositionCommitted(origin)
            }
            return
        }

        let mods = mouseDownModifiers.union(event.modifierFlags)
        // Direct shortcuts: Shift + Left Click OR Option + Left Click = instant 1-click pet swap!
        if mods.contains(.shift) || mods.contains(.option) {
            pendingSingleClick?.cancel()
            pendingSingleClick = nil
            store.toggleSpecies()
            return
        }

        // Distinguish single-click (pet) vs double-click (Aeroblast / Water Shuriken)
        if event.clickCount >= 2 {
            pendingSingleClick?.cancel()
            pendingSingleClick = nil
            store.castSignatureAction()
        } else if event.clickCount == 1 {
            pendingSingleClick?.cancel()
            let work = DispatchWorkItem { [weak self] in
                self?.pendingSingleClick = nil
                self?.store.petCharacter()
            }
            pendingSingleClick = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.23, execute: work)
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        let local = convert(event.locationInWindow, from: nil)
        popContextMenu(at: local)
    }

    private func popContextMenu(at localPoint: NSPoint) {
        pendingSingleClick?.cancel()
        pendingSingleClick = nil
        dockHideWorkItem?.cancel()
        dockHideWorkItem = nil
        store.noteUserActivity()

        let menu = contextMenuProvider()
        activeContextMenu = menu
        isMenuOpen = true
        menu.popUp(positioning: nil, at: localPoint, in: self)
        isMenuOpen = false
        activeContextMenu = nil

        evaluateGlobalMouseHover()
    }

    private func clampedOrigin(_ origin: NSPoint, size: NSSize) -> NSPoint {
        let screens = NSScreen.screens
        guard !screens.isEmpty else { return origin }
        var union = screens[0].visibleFrame
        for s in screens.dropFirst() {
            union = union.union(s.visibleFrame)
        }
        let minVisibleMargin: CGFloat = 64
        let minX = union.minX - size.width + minVisibleMargin
        let maxX = union.maxX - minVisibleMargin
        let minY = union.minY - size.height + minVisibleMargin
        let maxY = union.maxY - minVisibleMargin
        return NSPoint(
            x: max(minX, min(maxX, origin.x)),
            y: max(minY, min(maxY, origin.y))
        )
    }
}

// MARK: - Autonomous Desktop Patrol / Cruising Engine

final class PatrolController {
    private unowned let store: LugiaPetStore
    private unowned let panel: NSPanel
    private let onPositionSettled: (NSPoint) -> Void

    private var cruiseScheduler: Timer?
    private var cursorTracker: Timer?
    private var flightTimer: Timer?

    // Cubic Bézier flight state
    private var p0: NSPoint = .zero
    private var p1: NSPoint = .zero
    private var p2: NSPoint = .zero
    private var p3: NSPoint = .zero
    private var flightStart: TimeInterval = 0
    private var flightDuration: TimeInterval = 3.0
    private var lastFlightPoint: NSPoint = .zero
    private var isCursorFlight: Bool = false

    init(store: LugiaPetStore, panel: NSPanel, onPositionSettled: @escaping (NSPoint) -> Void) {
        self.store = store
        self.panel = panel
        self.onPositionSettled = onPositionSettled
    }

    func reconfigure() {
        stopTimers()
        cancelActiveFlight(resetVisuals: true)

        switch store.patrolMode {
        case .stationary:
            break
        case .autoCruise:
            scheduleNextAutoCruise(delay: Double.random(in: 14.0...20.0))
        case .followCursor:
            startCursorTracking()
        }
    }

    func stopAll() {
        stopTimers()
        cancelActiveFlight(resetVisuals: true)
    }

    func interruptForDrag() {
        cancelActiveFlight(resetVisuals: true)
        if store.patrolMode == .autoCruise {
            scheduleNextAutoCruise(delay: Double.random(in: 14.0...22.0))
        }
    }

    func pauseForHidden() {
        stopTimers()
        cancelActiveFlight(resetVisuals: true)
    }

    func resumeAfterShown() {
        reconfigure()
    }

    private func activePatrolBounds() -> NSRect {
        if store.displayMode == .antigravityOnly,
           let agy = AntigravityWindowHelper.antigravityWindowBoundsCocoa() {
            // Keep cleanly below Antigravity's titlebar while staying inside its window
            let topInset: CGFloat = min(28, max(0, agy.height - panel.frame.height - 16))
            return NSRect(x: agy.minX, y: agy.minY, width: agy.width, height: max(panel.frame.height, agy.height - topInset))
        }
        let screen = panel.screen ?? NSScreen.main ?? NSScreen.screens.first
        return screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
    }

    /// Manual 1-click "立刻巡航一圈" trigger — works in any mode!
    func triggerManualCruise() {
        store.noteUserActivity()
        cancelActiveFlight(resetVisuals: true)
        if let target = pickScenicPerimeterWaypoint(minDistance: 200) {
            store.showPatrolToast()
            startFlight(to: target, isCursorFollow: false)
        }
    }

    private func stopTimers() {
        cruiseScheduler?.invalidate()
        cruiseScheduler = nil
        cursorTracker?.invalidate()
        cursorTracker = nil
    }

    private func scheduleNextAutoCruise(delay: TimeInterval) {
        cruiseScheduler?.invalidate()
        let timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            self?.attemptAutoCruise()
        }
        timer.tolerance = 0.8
        cruiseScheduler = timer
    }

    private func attemptAutoCruise() {
        guard store.patrolMode == .autoCruise else { return }

        // Defer cleanly when sleeping, hidden, grabbed, hovered, dock open, casting action, or swapping
        guard panel.isVisible,
              !store.isAnimationPaused,
              !store.isGrabbed,
              !store.isHovered,
              !store.isDockVisible,
              !store.isSwapping,
              !store.isPatrolling,
              store.state == .idle else {
            scheduleNextAutoCruise(delay: Double.random(in: 5.0...9.0))
            return
        }

        if let target = pickScenicPerimeterWaypoint(minDistance: 220) {
            startFlight(to: target, isCursorFollow: false)
        } else {
            scheduleNextAutoCruise(delay: Double.random(in: 14.0...22.0))
        }
    }

    private func startCursorTracking() {
        cursorTracker?.invalidate()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.14, repeats: true) { [weak self] _ in
            self?.evaluateCursorFollow()
        }
        timer.tolerance = 0.04
        cursorTracker = timer
    }

    private func evaluateCursorFollow() {
        guard store.patrolMode == .followCursor,
              panel.isVisible,
              !store.isAnimationPaused,
              !store.isGrabbed,
              !store.isHovered,
              !store.isDockVisible,
              !store.isSwapping,
              store.state != .sleep else {
            return
        }

        let cursor = NSEvent.mouseLocation
        let frame = panel.frame
        let petCenter = NSPoint(x: frame.midX, y: frame.midY)
        let dx = cursor.x - petCenter.x
        let dy = cursor.y - petCenter.y
        let dist = hypot(dx, dy)

        // Only glide toward cursor when >220pt away; settle at respectful ~135pt offset (never covers cursor!)
        guard dist > 220 else { return }

        // Avoid restarting a flight if already flying toward a spot near the cursor
        if store.isPatrolling && isCursorFlight {
            let plannedCenter = NSPoint(x: p3.x + frame.width * 0.5, y: p3.y + frame.height * 0.5)
            if hypot(cursor.x - plannedCenter.x, cursor.y - plannedCenter.y) < 190 {
                return
            }
        }

        let nx = dx / max(1, dist)
        let ny = dy / max(1, dist)
        let standOff: CGFloat = 135.0
        let targetCenter = NSPoint(
            x: cursor.x - nx * standOff,
            y: cursor.y - ny * standOff + 24.0
        )
        let visible: NSRect
        if store.displayMode == .antigravityOnly,
           let agy = AntigravityWindowHelper.antigravityWindowBoundsCocoa() {
            visible = agy
        } else {
            let screen = screenContaining(point: cursor) ?? NSScreen.main ?? NSScreen.screens.first
            visible = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        }
        let maxOriginX = max(visible.minX + 6, visible.maxX - frame.width - 6)
        let maxOriginY = max(visible.minY + 6, visible.maxY - frame.height - 6)
        let clampedOrigin = NSPoint(
            x: max(visible.minX + 6, min(maxOriginX, targetCenter.x - frame.width * 0.5)),
            y: max(visible.minY + 6, min(maxOriginY, targetCenter.y - frame.height * 0.5))
        )
        startFlight(to: clampedOrigin, isCursorFollow: true)
    }

    /// Selects a scenic perimeter waypoint avoiding the central typing/reading work zone (strictly within Antigravity's window in antigravityOnly mode!).
    private func pickScenicPerimeterWaypoint(minDistance: CGFloat) -> NSPoint? {
        let frame = panel.frame
        let current = frame.origin
        let v = activePatrolBounds()

        let minX = v.minX + 6
        let minY = v.minY + 6
        let maxX = max(minX, v.maxX - frame.width - 6)
        let maxY = max(minY, v.maxY - frame.height - 6)
        let spanX = max(1, maxX - minX)
        let spanY = max(1, maxY - minY)

        let cornerYPad = min(40, spanY * 0.16)
        let edgeXPad = min(28, spanX * 0.12)

        let candidates: [NSPoint] = [
            // Upper-left sky perch
            NSPoint(x: minX + CGFloat.random(in: 0...(spanX * 0.20)), y: maxY - CGFloat.random(in: 0...cornerYPad)),
            // Upper-right sky perch
            NSPoint(x: maxX - CGFloat.random(in: 0...(spanX * 0.20)), y: maxY - CGFloat.random(in: 0...cornerYPad)),
            // Mid-left margin
            NSPoint(x: minX + CGFloat.random(in: 0...edgeXPad), y: minY + spanY * CGFloat.random(in: 0.28...0.68)),
            // Mid-right margin
            NSPoint(x: maxX - CGFloat.random(in: 0...edgeXPad), y: minY + spanY * CGFloat.random(in: 0.28...0.68)),
            // Bottom-left corner
            NSPoint(x: minX + CGFloat.random(in: 0...(spanX * 0.16)), y: minY + CGFloat.random(in: 0...cornerYPad)),
            // Bottom-right corner
            NSPoint(x: maxX - CGFloat.random(in: 0...(spanX * 0.16)), y: minY + CGFloat.random(in: 0...cornerYPad)),
        ]

        let effectiveMinDist = min(minDistance, max(80, hypot(spanX, spanY) * 0.25))
        let farEnough = candidates.filter { hypot($0.x - current.x, $0.y - current.y) >= effectiveMinDist }
        return (farEnough.isEmpty ? candidates : farEnough).randomElement()
    }

    private func startFlight(to targetOrigin: NSPoint, isCursorFollow: Bool) {
        flightTimer?.invalidate()
        flightTimer = nil

        let start = panel.frame.origin
        let dist = hypot(targetOrigin.x - start.x, targetOrigin.y - start.y)
        guard dist > 16 else { return }

        p0 = start
        p3 = targetOrigin
        isCursorFlight = isCursorFollow

        // Face travel direction cleanly (sprites face left when isFlipped == false)
        if abs(targetOrigin.x - start.x) > 14 {
            store.isFlipped = (targetOrigin.x > start.x)
        }

        // Build scenic curved cubic Bézier arc bounded cleanly inside activePatrolBounds()
        let midY = (start.y + targetOrigin.y) * 0.5
        let loft: CGFloat = store.species == .lugia
            ? min(130, max(45, dist * 0.22))
            : min(95, max(35, dist * 0.16))
        let v = activePatrolBounds()
        let minYBound = v.minY + 4
        let maxYBound = max(minYBound, v.maxY - panel.frame.height - 4)
        let arcY = (midY + loft <= maxYBound) ? loft : -loft * 0.65

        p1 = NSPoint(
            x: start.x + (targetOrigin.x - start.x) * 0.30,
            y: max(minYBound, min(maxYBound, start.y + (targetOrigin.y - start.y) * 0.25 + arcY))
        )
        p2 = NSPoint(
            x: start.x + (targetOrigin.x - start.x) * 0.72,
            y: max(minYBound, min(maxYBound, start.y + (targetOrigin.y - start.y) * 0.78 + arcY * 0.85))
        )

        flightStart = CACurrentMediaTime()
        if isCursorFollow {
            flightDuration = max(0.85, min(2.0, Double(dist) / 480.0))
        } else {
            flightDuration = max(2.4, min(3.8, Double(dist) / 310.0))
        }
        lastFlightPoint = start

        store.isPatrolling = true
        store.patrolEnergy = 0.25

        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            self?.stepFlight()
        }
        RunLoop.main.add(timer, forMode: .common)
        flightTimer = timer
    }

    private func stepFlight() {
        guard !store.isGrabbed, panel.isVisible, store.state != .sleep else {
            cancelActiveFlight(resetVisuals: true)
            return
        }

        let elapsed = CACurrentMediaTime() - flightStart
        let rawT = min(1.0, max(0.0, elapsed / flightDuration))
        // Quintic smootherstep for ultra-fluid launch and feather-soft landing
        let u = rawT * rawT * rawT * (rawT * (rawT * 6.0 - 15.0) + 10.0)

        let next = cubicBezier(p0: p0, p1: p1, p2: p2, p3: p3, t: CGFloat(u))
        let vx = next.x - lastFlightPoint.x
        lastFlightPoint = next

        panel.setFrameOrigin(next)

        // Smooth aerodynamic flight energy & banking tilt
        let energy = sin(rawT * .pi)
        store.patrolEnergy = energy
        let targetBank = max(-11.0, min(11.0, Double(vx) * 0.75))
        store.patrolBankDegrees = store.patrolBankDegrees * 0.78 + targetBank * 0.22

        // Agile shinobi twin-leap modulation for Greninja during patrol
        if store.species == .greninja {
            let hops = isCursorFlight ? 1.0 : 2.0
            store.patrolHopY = CGFloat(abs(sin(rawT * .pi * hops)) * 20.0 * energy)
        } else {
            store.patrolHopY = 0
        }

        if rawT >= 1.0 {
            let settled = p3
            cancelActiveFlight(resetVisuals: true)
            onPositionSettled(settled)
            if store.patrolMode == .autoCruise {
                scheduleNextAutoCruise(delay: Double.random(in: 14.0...22.0))
            }
        }
    }

    private func cancelActiveFlight(resetVisuals: Bool) {
        flightTimer?.invalidate()
        flightTimer = nil
        isCursorFlight = false
        if resetVisuals {
            store.isPatrolling = false
            store.patrolEnergy = 0.0
            store.patrolHopY = 0.0
            if abs(store.patrolBankDegrees) > 0.1 {
                withAnimation(.easeOut(duration: 0.25)) {
                    store.patrolBankDegrees = 0.0
                }
            } else {
                store.patrolBankDegrees = 0.0
            }
        }
    }

    private func cubicBezier(p0: NSPoint, p1: NSPoint, p2: NSPoint, p3: NSPoint, t: CGFloat) -> NSPoint {
        let mt = 1.0 - t
        let mt2 = mt * mt
        let t2 = t * t
        let x = mt2 * mt * p0.x + 3 * mt2 * t * p1.x + 3 * mt * t2 * p2.x + t2 * t * p3.x
        let y = mt2 * mt * p0.y + 3 * mt2 * t * p1.y + 3 * mt * t2 * p2.y + t2 * t * p3.y
        return NSPoint(x: x, y: y)
    }

    private func screenContaining(point: NSPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) }
    }
}

// MARK: - App Delegate

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let store = LugiaPetStore()
    private var panel: NSPanel!
    private var interactiveView: PetInteractiveView!
    private var patrolController: PatrolController!
    private var statusItem: NSStatusItem!
    private var isUserHidden: Bool = false
    private var workspaceObservers: [NSObjectProtocol] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        terminateDuplicateInstances()
        NSApp.setActivationPolicy(.accessory)

        setupPanel()
        setupPatrol()
        setupStatusBar()
        observeFrontmostApplication()

        store.onLayoutChanged = { [weak self] in
            self?.resizePanelPreservingCenter()
        }
        store.onDisplayModeChanged = { [weak self] in
            guard let self else { return }
            if self.store.displayMode == .antigravityOnly {
                self.clampInsideAntigravityIfNeeded(save: true)
            }
            self.updateVisibilityForCurrentMode(animated: true)
            self.patrolController.reconfigure()
        }
        store.onSpeciesChanged = { [weak self] in
            self?.updateStatusBarIcon()
            self?.interactiveView?.updateDockTitles()
        }
        store.onPatrolModeChanged = { [weak self] in
            self?.patrolController.reconfigure()
        }
        store.onManualCruiseRequested = { [weak self] in
            self?.patrolController.triggerManualCruise()
        }

        store.start()
        interactiveView.startHoverPolling()
        if store.displayMode == .antigravityOnly {
            clampInsideAntigravityIfNeeded(save: false)
        }
        updateVisibilityForCurrentMode(animated: false)
        if panel.isVisible {
            patrolController.reconfigure()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        interactiveView?.stopHoverPolling()
        patrolController?.stopAll()
        store.stop()
        for obs in workspaceObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
        }
        workspaceObservers.removeAll()
    }

    private func terminateDuplicateInstances() {
        guard let bundleId = Bundle.main.bundleIdentifier else { return }
        let myPid = ProcessInfo.processInfo.processIdentifier
        for app in NSRunningApplication.runningApplications(withBundleIdentifier: bundleId) {
            if app.processIdentifier != myPid {
                app.terminate()
            }
        }
    }

    // MARK: - Panel & Patrol Setup

    private func setupPanel() {
        let initialSize = store.sizePreset.panelSize
        let hostingView = NSHostingView(rootView: LugiaPetView(store: store))
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor

        interactiveView = PetInteractiveView(
            store: store,
            hostingView: hostingView,
            contextMenuProvider: { [weak self] in
                self?.buildMenu(includeHideToggle: false) ?? NSMenu()
            },
            onManualCruise: { [weak self] in
                self?.patrolController?.triggerManualCruise()
            },
            onDragBegan: { [weak self] in
                self?.patrolController?.interruptForDrag()
            },
            onPositionCommitted: { [weak self] origin in
                self?.savePanelOrigin(origin)
            }
        )

        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovableByWindowBackground = false
        panel.acceptsMouseMovedEvents = true
        panel.ignoresMouseEvents = false
        panel.contentView = interactiveView

        restoreOrDefaultPosition()
        panel.invalidateShadow()
    }

    private func setupPatrol() {
        patrolController = PatrolController(store: store, panel: panel) { [weak self] settledOrigin in
            self?.savePanelOrigin(settledOrigin)
        }
    }

    private func restoreOrDefaultPosition() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: PrefKey.posX) != nil,
           defaults.object(forKey: PrefKey.posY) != nil {
            let candidate = NSPoint(
                x: defaults.double(forKey: PrefKey.posX),
                y: defaults.double(forKey: PrefKey.posY)
            )
            let candidateRect = NSRect(origin: candidate, size: panel.frame.size)
            let isOnAnyScreen = NSScreen.screens.contains { screen in
                screen.visibleFrame.intersects(candidateRect.insetBy(dx: 40, dy: 40))
            }
            if isOnAnyScreen {
                panel.setFrameOrigin(candidate)
                return
            }
        }
        positionToBottomRight(save: false)
    }

    private func positionToBottomRight(save: Bool) {
        let targetBounds: NSRect
        if store.displayMode == .antigravityOnly,
           let agy = AntigravityWindowHelper.antigravityWindowBoundsCocoa() {
            targetBounds = agy
        } else {
            let screen = NSScreen.main ?? NSScreen.screens.first
            targetBounds = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        }
        let size = panel.frame.size
        let origin = NSPoint(
            x: max(targetBounds.minX + 6, targetBounds.maxX - size.width - 6),
            y: targetBounds.minY + 8
        )
        panel.setFrameOrigin(origin)
        if save {
            savePanelOrigin(origin)
        }
    }

    private func clampInsideAntigravityIfNeeded(save: Bool) {
        guard store.displayMode == .antigravityOnly,
              let agy = AntigravityWindowHelper.antigravityWindowBoundsCocoa() else {
            return
        }
        let frame = panel.frame
        let minX = agy.minX + 4
        let minY = agy.minY + 4
        let maxX = max(minX, agy.maxX - frame.width - 4)
        let maxY = max(minY, agy.maxY - frame.height - 20)

        let clamped = NSPoint(
            x: max(minX, min(maxX, frame.origin.x)),
            y: max(minY, min(maxY, frame.origin.y))
        )
        if hypot(clamped.x - frame.origin.x, clamped.y - frame.origin.y) > 2.0 {
            panel.setFrameOrigin(clamped)
            if save {
                savePanelOrigin(clamped)
            }
        }
    }

    private func savePanelOrigin(_ origin: NSPoint) {
        UserDefaults.standard.set(Double(origin.x), forKey: PrefKey.posX)
        UserDefaults.standard.set(Double(origin.y), forKey: PrefKey.posY)
    }

    private func resizePanelPreservingCenter() {
        let oldFrame = panel.frame
        let newSize = store.sizePreset.panelSize
        let center = NSPoint(x: oldFrame.midX, y: oldFrame.midY)
        let newOrigin = NSPoint(x: center.x - newSize.width * 0.5, y: center.y - newSize.height * 0.5)
        let newFrame = NSRect(origin: newOrigin, size: newSize)
        panel.setFrame(newFrame, display: true, animate: false)
        interactiveView.frame = NSRect(origin: .zero, size: newSize)
        interactiveView.needsLayout = true
        interactiveView.layoutSubtreeIfNeeded()
        panel.invalidateShadow()
        savePanelOrigin(newOrigin)
    }

    // MARK: - Antigravity-Only Follow & Window Scope

    private func observeFrontmostApplication() {
        let nc = NSWorkspace.shared.notificationCenter
        let names: [Notification.Name] = [
            NSWorkspace.didActivateApplicationNotification,
            NSWorkspace.didHideApplicationNotification,
            NSWorkspace.didUnhideApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
        ]
        for name in names {
            workspaceObservers.append(nc.addObserver(
                forName: name,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self else { return }
                if self.store.displayMode == .antigravityOnly && AntigravityWindowHelper.isAntigravityFrontmost() {
                    self.clampInsideAntigravityIfNeeded(save: false)
                }
                self.updateVisibilityForCurrentMode(animated: true)
            })
        }
    }

    private func updateVisibilityForCurrentMode(animated: Bool) {
        let shouldShow: Bool
        if isUserHidden {
            shouldShow = false
        } else {
            switch store.displayMode {
            case .alwaysOnTop:
                shouldShow = true
            case .antigravityOnly:
                shouldShow = AntigravityWindowHelper.isAntigravityFrontmost()
            }
        }
        setPanelShown(shouldShow, animated: animated)
    }

    private func setPanelShown(_ show: Bool, animated: Bool) {
        if show {
            let wasHidden = !panel.isVisible
            store.setPanelVisible(true)
            if wasHidden {
                panel.alphaValue = animated ? 0.0 : 1.0
                panel.orderFrontRegardless()
                panel.invalidateShadow()
                patrolController?.resumeAfterShown()
            }
            if animated {
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.22
                    panel.animator().alphaValue = 1.0
                }
            } else {
                panel.alphaValue = 1.0
            }
        } else {
            patrolController?.pauseForHidden()
            guard panel.isVisible else {
                store.setPanelVisible(false)
                return
            }
            if animated {
                NSAnimationContext.runAnimationGroup({ ctx in
                    ctx.duration = 0.20
                    panel.animator().alphaValue = 0.0
                }, completionHandler: { [weak self] in
                    guard let self else { return }
                    if self.panel.alphaValue <= 0.02 {
                        self.panel.orderOut(nil)
                        self.store.setPanelVisible(false)
                    }
                })
            } else {
                panel.alphaValue = 0.0
                panel.orderOut(nil)
                store.setPanelVisible(false)
            }
        }
    }

    // MARK: - Menu Bar Status Item & Dynamic Species Icons

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateStatusBarIcon()

        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
    }

    private func updateStatusBarIcon() {
        guard let button = statusItem?.button else { return }
        switch store.species {
        case .lugia:
            button.image = makeLugiaWingTemplateIcon()
            button.toolTip = "宝可梦悬浮桌宠 · 洛奇亚"
        case .greninja:
            button.image = makeGreninjaShurikenTemplateIcon()
            button.toolTip = "宝可梦悬浮桌宠 · 甲贺忍蛙"
        }
        button.imagePosition = .imageOnly
    }

    private func makeLugiaWingTemplateIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let img = NSImage(size: size, flipped: false) { _ in
            NSColor.black.setFill()
            let wing = NSBezierPath()
            wing.move(to: NSPoint(x: 2.0, y: 4.5))
            wing.curve(to: NSPoint(x: 15.8, y: 14.5), controlPoint1: NSPoint(x: 5.5, y: 11.8), controlPoint2: NSPoint(x: 11.0, y: 15.2))
            wing.curve(to: NSPoint(x: 13.6, y: 9.8), controlPoint1: NSPoint(x: 15.8, y: 12.2), controlPoint2: NSPoint(x: 14.9, y: 10.7))
            wing.line(to: NSPoint(x: 16.0, y: 9.2))
            wing.curve(to: NSPoint(x: 11.2, y: 6.4), controlPoint1: NSPoint(x: 14.6, y: 7.4), controlPoint2: NSPoint(x: 12.8, y: 6.7))
            wing.line(to: NSPoint(x: 13.4, y: 5.2))
            wing.curve(to: NSPoint(x: 2.0, y: 4.5), controlPoint1: NSPoint(x: 9.6, y: 3.4), controlPoint2: NSPoint(x: 5.0, y: 3.4))
            wing.close()
            wing.fill()

            let star = NSBezierPath()
            let cx: CGFloat = 5.4, cy: CGFloat = 13.8, r: CGFloat = 2.4, ir: CGFloat = 0.7
            star.move(to: NSPoint(x: cx, y: cy + r))
            star.line(to: NSPoint(x: cx + ir, y: cy + ir))
            star.line(to: NSPoint(x: cx + r, y: cy))
            star.line(to: NSPoint(x: cx + ir, y: cy - ir))
            star.line(to: NSPoint(x: cx, y: cy - r))
            star.line(to: NSPoint(x: cx - ir, y: cy - ir))
            star.line(to: NSPoint(x: cx - r, y: cy))
            star.line(to: NSPoint(x: cx - ir, y: cy + ir))
            star.close()
            star.fill()
            return true
        }
        img.isTemplate = true
        return img
    }

    private func makeGreninjaShurikenTemplateIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let img = NSImage(size: size, flipped: false) { _ in
            NSColor.black.setFill()
            let cx: CGFloat = 9.0, cy: CGFloat = 9.0
            let outerR: CGFloat = 7.6, innerR: CGFloat = 2.9
            let path = NSBezierPath()
            for i in 0..<8 {
                let a = CGFloat(i) * (.pi / 4.0) + (.pi / 10.0)
                let r = (i % 2 == 0) ? outerR : innerR
                let pt = NSPoint(x: cx + cos(a) * r, y: cy + sin(a) * r)
                if i == 0 { path.move(to: pt) } else { path.line(to: pt) }
            }
            path.close()
            // Punch crisp center shuriken ring hole using even-odd winding rule
            path.appendOval(in: NSRect(x: cx - 1.9, y: cy - 1.9, width: 3.8, height: 3.8))
            path.windingRule = .evenOdd
            path.fill()
            return true
        }
        img.isTemplate = true
        return img
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let fresh = buildMenu(includeHideToggle: true)
        for item in fresh.items {
            fresh.removeItem(item)
            menu.addItem(item)
        }
    }

    private func buildMenu(includeHideToggle: Bool) -> NSMenu {
        let menu = NSMenu()
        let sp = store.species

        let header = NSMenuItem(
            title: "\(sp.displayName)桌宠 · \(sp.stateDisplayName(store.state))",
            action: nil,
            keyEquivalent: ""
        )
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        // 1-Click Pet Swap (top action in BOTH right-click and Menu Bar!)
        let quickSwap = NSMenuItem(
            title: sp.switchActionTitle,
            action: #selector(toggleSpeciesAction),
            keyEquivalent: ""
        )
        quickSwap.target = self
        menu.addItem(quickSwap)

        let speciesParent = NSMenuItem(title: includeHideToggle ? "一键切换宠物" : "选择宠物", action: nil, keyEquivalent: "")
        let speciesMenu = NSMenu()
        for candidate in PetSpecies.allCases {
            let item = NSMenuItem(title: candidate.menuLabel, action: #selector(selectSpecies(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = candidate.rawValue
            item.state = (store.species == candidate) ? .on : .off
            speciesMenu.addItem(item)
        }
        speciesParent.submenu = speciesMenu
        menu.addItem(speciesParent)

        menu.addItem(.separator())

        if includeHideToggle {
            let toggleVis = NSMenuItem(
                title: isUserHidden ? "显示\(sp.displayName)" : "隐藏\(sp.displayName)",
                action: #selector(toggleVisibility),
                keyEquivalent: ""
            )
            toggleVis.target = self
            menu.addItem(toggleVis)
            menu.addItem(.separator())
        }

        // 切换状态
        let stateParent = NSMenuItem(title: "切换状态", action: nil, keyEquivalent: "")
        let stateMenu = NSMenu()
        for petState in PetState.allCases {
            let item = NSMenuItem(title: sp.stateDisplayName(petState), action: #selector(selectState(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = petState.rawValue
            item.state = (store.state == petState) ? .on : .off
            stateMenu.addItem(item)
        }
        stateParent.submenu = stateMenu
        menu.addItem(stateParent)

        // 桌面巡航模式 + 立刻巡航一圈
        let patrolParent = NSMenuItem(title: "桌面巡航模式", action: nil, keyEquivalent: "")
        let patrolMenu = NSMenu()
        for mode in PatrolMode.allCases {
            let item = NSMenuItem(title: mode.displayName, action: #selector(selectPatrolMode(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = mode.rawValue
            item.state = (store.patrolMode == mode) ? .on : .off
            patrolMenu.addItem(item)
        }
        patrolParent.submenu = patrolMenu
        menu.addItem(patrolParent)

        let cruiseNowItem = NSMenuItem(title: "立刻巡航一圈", action: #selector(cruiseNow), keyEquivalent: "")
        cruiseNowItem.target = self
        menu.addItem(cruiseNowItem)

        menu.addItem(.separator())

        // 大小调节
        let sizeParent = NSMenuItem(title: "大小调节", action: nil, keyEquivalent: "")
        let sizeMenu = NSMenu()
        for preset in PetSizePreset.allCases {
            let item = NSMenuItem(title: preset.displayName, action: #selector(selectSize(_:)), keyEquivalent: "")
            item.target = self
            item.tag = preset.rawValue
            item.state = (store.sizePreset == preset) ? .on : .off
            sizeMenu.addItem(item)
        }
        sizeParent.submenu = sizeMenu
        menu.addItem(sizeParent)

        // 水平翻转
        let flipItem = NSMenuItem(
            title: store.isFlipped ? "水平翻转（当前：朝右）" : "水平翻转（当前：朝左）",
            action: #selector(toggleFlip),
            keyEquivalent: ""
        )
        flipItem.target = self
        flipItem.state = store.isFlipped ? .on : .off
        menu.addItem(flipItem)

        // 显示模式
        let modeParent = NSMenuItem(title: "显示模式", action: nil, keyEquivalent: "")
        let modeMenu = NSMenu()
        for mode in DisplayMode.allCases {
            let item = NSMenuItem(title: mode.displayName, action: #selector(selectDisplayMode(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = mode.rawValue
            item.state = (store.displayMode == mode) ? .on : .off
            modeMenu.addItem(item)
        }
        modeParent.submenu = modeMenu
        menu.addItem(modeParent)

        // 提示气泡开关
        let toastItem = NSMenuItem(
            title: store.showToast ? "提示气泡：开启" : "提示气泡：关闭",
            action: #selector(toggleToast),
            keyEquivalent: ""
        )
        toastItem.target = self
        toastItem.state = store.showToast ? .on : .off
        menu.addItem(toastItem)

        menu.addItem(.separator())

        // 重置位置到右下角
        let resetItem = NSMenuItem(title: "重置位置到右下角", action: #selector(resetPosition), keyEquivalent: "")
        resetItem.target = self
        menu.addItem(resetItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "退出宝可梦桌宠", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        return menu
    }

    // MARK: - Menu Actions

    @objc private func toggleSpeciesAction() {
        if isUserHidden {
            isUserHidden = false
            updateVisibilityForCurrentMode(animated: true)
        }
        store.toggleSpecies()
    }

    @objc private func selectSpecies(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let target = PetSpecies(rawValue: raw) else { return }
        if isUserHidden {
            isUserHidden = false
            updateVisibilityForCurrentMode(animated: true)
        }
        store.switchSpecies(to: target)
    }

    @objc private func toggleVisibility() {
        isUserHidden.toggle()
        updateVisibilityForCurrentMode(animated: true)
    }

    @objc private func selectState(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let newState = PetState(rawValue: raw) else { return }
        if isUserHidden {
            isUserHidden = false
            updateVisibilityForCurrentMode(animated: true)
        }
        if newState == .sleep {
            patrolController.interruptForDrag()
        }
        store.setManualState(newState)
    }

    @objc private func selectPatrolMode(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let mode = PatrolMode(rawValue: raw) else { return }
        store.patrolMode = mode
        if mode == .autoCruise {
            store.showWhisper("已开启自由巡航 ✨", duration: 2.0)
        } else if mode == .followCursor {
            store.showWhisper("已开启跟随鼠标巡游 ✨", duration: 2.0)
        } else {
            store.showWhisper("已切换为定点停留 ~", duration: 2.0)
        }
    }

    @objc private func cruiseNow() {
        if isUserHidden {
            isUserHidden = false
            updateVisibilityForCurrentMode(animated: true)
        }
        patrolController.triggerManualCruise()
    }

    @objc private func selectSize(_ sender: NSMenuItem) {
        guard let preset = PetSizePreset(rawValue: sender.tag) else { return }
        store.sizePreset = preset
    }

    @objc private func toggleFlip() {
        store.isFlipped.toggle()
    }

    @objc private func selectDisplayMode(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String,
              let mode = DisplayMode(rawValue: raw) else { return }
        store.displayMode = mode
        if mode == .alwaysOnTop && isUserHidden {
            isUserHidden = false
            updateVisibilityForCurrentMode(animated: true)
        }
    }

    @objc private func toggleToast() {
        store.showToast.toggle()
    }

    @objc private func resetPosition() {
        patrolController.interruptForDrag()
        if isUserHidden {
            isUserHidden = false
        }
        positionToBottomRight(save: true)
        updateVisibilityForCurrentMode(animated: true)
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}

// MARK: - Synchronous Self-Test Harness (--self-test)

func runSelfTestAndExit() -> Never {
    let defaults = UserDefaults.standard
    let savedSpecies = defaults.object(forKey: PrefKey.species)
    func restoreDefaults() {
        if let saved = savedSpecies {
            defaults.set(saved, forKey: PrefKey.species)
        } else {
            defaults.removeObject(forKey: PrefKey.species)
        }
    }

    _ = NSApplication.shared
    NSApp.setActivationPolicy(.prohibited)

    defaults.set(PetSpecies.lugia.rawValue, forKey: PrefKey.species)
    let store = LugiaPetStore()
    var cruiseTriggered = false

    let initialSize = store.sizePreset.panelSize
    let hostingView = NSHostingView(rootView: LugiaPetView(store: store))
    let interactiveView = PetInteractiveView(
        store: store,
        hostingView: hostingView,
        contextMenuProvider: { NSMenu() },
        onManualCruise: { cruiseTriggered = true },
        onDragBegan: {},
        onPositionCommitted: { _ in }
    )

    let panel = NSPanel(
        contentRect: NSRect(origin: NSPoint(x: -4000, y: -4000), size: initialSize),
        styleMask: [.borderless, .nonactivatingPanel],
        backing: .buffered,
        defer: false
    )
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = false
    panel.contentView = interactiveView
    interactiveView.layoutSubtreeIfNeeded()
    interactiveView.setDockVisibleForTesting(true)
    interactiveView.layoutSubtreeIfNeeded()

    var failures: [String] = []
    func check(_ condition: Bool, _ label: String) {
        if condition {
            print("[PASS] \(label)")
        } else {
            print("[FAIL] \(label)")
            failures.append(label)
        }
    }

    func toSuperview(_ view: NSView, _ pt: NSPoint) -> NSPoint {
        let inInteractive = interactiveView.convert(pt, from: view)
        return interactiveView.convert(inInteractive, to: interactiveView.superview)
    }

    // 1. Real NSButton hit-tests inside dockContainer
    let swapCenter = toSuperview(
        interactiveView.dockSwapButton,
        NSPoint(x: interactiveView.dockSwapButton.bounds.midX, y: interactiveView.dockSwapButton.bounds.midY)
    )
    let swapHit = interactiveView.hitTest(swapCenter)
    check(swapHit === interactiveView.dockSwapButton && swapHit is NSButton,
          "hitTest at dockSwapButton center returns real NSButton (dockSwapButton)")

    let cruiseCenter = toSuperview(
        interactiveView.dockCruiseButton,
        NSPoint(x: interactiveView.dockCruiseButton.bounds.midX, y: interactiveView.dockCruiseButton.bounds.midY)
    )
    check(interactiveView.hitTest(cruiseCenter) === interactiveView.dockCruiseButton,
          "hitTest at dockCruiseButton center returns dockCruiseButton")

    let menuCenter = toSuperview(
        interactiveView.dockMenuButton,
        NSPoint(x: interactiveView.dockMenuButton.bounds.midX, y: interactiveView.dockMenuButton.bounds.midY)
    )
    check(interactiveView.hitTest(menuCenter) === interactiveView.dockMenuButton,
          "hitTest at dockMenuButton center returns dockMenuButton")

    // 2. Real NSButton.performClick flips store.species lugia -> greninja -> lugia and updates button title
    check(store.species == .lugia && interactiveView.dockSwapButton.title.contains("忍蛙"),
          "Initial species is lugia with swap title '\(interactiveView.dockSwapButton.title)'")

    interactiveView.dockSwapButton.performClick(nil)
    RunLoop.main.run(until: Date().addingTimeInterval(0.32))
    check(store.species == .greninja && interactiveView.dockSwapButton.title.contains("洛奇亚"),
          "dockSwapButton.performClick flips lugia -> greninja (title '\(interactiveView.dockSwapButton.title)')")

    interactiveView.dockSwapButton.performClick(nil)
    RunLoop.main.run(until: Date().addingTimeInterval(0.32))
    check(store.species == .lugia && interactiveView.dockSwapButton.title.contains("忍蛙"),
          "dockSwapButton.performClick flips greninja -> lugia (title '\(interactiveView.dockSwapButton.title)')")

    // 3. dockCruiseButton.performClick fires onManualCruise callback
    interactiveView.dockCruiseButton.performClick(nil)
    check(cruiseTriggered, "dockCruiseButton.performClick triggers onManualCruise")

    // 4. Pet silhouette center hit-test returns PetInteractiveView
    let petCenter = toSuperview(
        interactiveView,
        NSPoint(x: interactiveView.bounds.width * 0.5, y: interactiveView.bounds.height * 0.43)
    )
    check(interactiveView.hitTest(petCenter) === interactiveView,
          "hitTest at pet center returns PetInteractiveView")

    // 5. Outer transparent corner (2, 2) hit-test returns nil (click-through preserved)
    let outerCorner = toSuperview(interactiveView, NSPoint(x: 2, y: 2))
    check(interactiveView.hitTest(outerCorner) == nil,
          "hitTest at outer corner (2, 2) returns nil (click-through preserved)")

    // 6. Strict Antigravity-only identity detection (rejects VS Code / Slack / generic Electron!)
    check(
        AntigravityWindowHelper.isAntigravityIdentity(bundleId: "com.google.antigravity", localizedName: "Antigravity")
            && !AntigravityWindowHelper.isAntigravityIdentity(bundleId: "com.microsoft.VSCode", localizedName: "Code")
            && !AntigravityWindowHelper.isAntigravityIdentity(bundleId: "com.github.Electron", localizedName: "Electron")
            && !AntigravityWindowHelper.isAntigravityIdentity(bundleId: "com.tinyspeck.slackmacgap", localizedName: "Slack"),
        "Strict Antigravity identity matches com.google.antigravity and rejects VS Code / Electron / Slack"
    )

    // 7. Live Antigravity on-screen window bounds lookup
    if let agyRect = AntigravityWindowHelper.antigravityWindowBoundsCocoa() {
        check(agyRect.width >= 300 && agyRect.height >= 200,
              "antigravityWindowBoundsCocoa() found live Antigravity window: \(agyRect)")
    } else {
        print("[INFO] Antigravity window not currently on-screen during self-test")
    }

    // Restore original species preference before exit
    restoreDefaults()

    if failures.isEmpty {
        print("SELF-TEST PASSED (all assertions green)")
        exit(0)
    } else {
        fputs("SELF-TEST FAILED: \(failures.joined(separator: "; "))\n", stderr)
        exit(1)
    }
}

// MARK: - Entry Point

if CommandLine.arguments.contains("--self-test") {
    runSelfTestAndExit()
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
