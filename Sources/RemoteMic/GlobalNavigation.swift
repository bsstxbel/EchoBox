import AppKit

/// A single remote owns the session. Only external AX scans leave the main queue.
final class GlobalNavigation {
    typealias Item = NavigationAX.Item
    static let directions: [RemoteButton] = [.up,.down,.left,.right]
    private let reader = DispatchQueue(label:"EchoBox.navigation.scan",qos:.userInitiated)
    private lazy var motion = MousePointerMotionController()
    private var ax: NavigationAX?
    private(set) var snapshot: NavigationAX.Snapshot?
    private(set) var current: Item?
    private(set) var pointer = false
    private var history = [(AXUIElement?,Item?)]()
    private var held = Set<String>()
    private var owner: String?
    private var generation = 0
    private var reading = false
    private var missingWindow = false
    private var timer: Timer?
    private var repeatTimer: Timer?
    private var longPress: DispatchWorkItem?
    private var down: RemoteButton?
    private var pendingClick: AXUIElement?
    private var startedPointer = false
    private var pausedUntil: TimeInterval = 0
    private var scrollKey: RemoteButton?
    private var emptyAnchor: Item?
    private var panels = [NSPanel]()
    private var hoverOrigin: CGPoint?
    private var hoverPoint: CGPoint?
    private var hoveredNode: AXUIElement?
    private var now: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var busy: Bool { now < pausedUntil }
    private func tip(_ message: String) {
        DispatchQueue.main.async { NoticeCenter.shared.show(Notice(tier:.tip,title:message)) }
    }

    func toggle(_ source: String) {
        if owner != nil { close(); return }
        guard AXIsProcessTrusted() else { tip(LocalizationStore.currentText("echo.navigation.permission")); return }
        guard let app = NSWorkspace.shared.frontmostApplication else { return }
        let client = NavigationAX(app.processIdentifier)
        if client.codex {
            AXUIElementSetAttributeValue(client.app,"AXManualAccessibility" as CFString,kCFBooleanTrue)
        }
        owner = source
        ax = client
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval:0.48,repeats:true) { [weak self] _ in self?.refresh() }
    }

    private func refresh() {
        guard let ax else { return }
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == ax.pid else { close(); return }
        guard !reading, !busy else { return }
        reading = true
        let token = generation
        NavigationAX.scanQueue(for: ax.pid, external: reader).async { [weak self] in
            let result = ax.scan()
            DispatchQueue.main.async { [weak self] in
                guard let self, self.generation == token else { return }
                self.reading = false
                guard NSWorkspace.shared.frontmostApplication?.processIdentifier == ax.pid else { self.close(); return }
                if let result { self.missingWindow = false; self.update(result) }
                else {
                    self.hide()
                    if !self.missingWindow && self.snapshot == nil { self.tip(LocalizationStore.currentText("echo.navigation.window")) }
                    self.missingWindow = true
                }
            }
        }
    }

    static func nearest(_ items: [Item], to previous: Item) -> Item? {
        if let same = items.first(where:{ $0.node == previous.node }) { return same }
        let peers = items.filter { $0.region == previous.region }
        func distance(_ target: Item) -> CGFloat {
            hypot(target.center.x - previous.center.x,target.center.y - previous.center.y)
        }
        return peers.min { distance($0) < distance($1) }
    }

    private func update(_ next: NavigationAX.Snapshot) {
        let old = snapshot
        let changed = old?.layer != next.layer || old?.window != next.window
        var anchor = current ?? emptyAnchor
        if changed {
            stopMovement()
            pendingClick = nil
            if next.layer == nil && old?.layer == nil { history.removeAll() }
            if let index = history.lastIndex(where:{ $0.0 == (next.layer ?? next.window) }) {
                anchor = history[index].1
                history.removeSubrange(index...)
            } else {
                if let old, next.layer != nil {
                    history.append((old.layer ?? old.window,current))
                    if history.count > 16 { history.removeFirst() }
                }
                anchor = nil
            }
            if !next.items.isEmpty { pointer = false }
        }
        snapshot = next
        if let anchor {
            let choices = next.items.filter { !$0.hoverOnly || ($0.node == anchor.node && isHovered($0)) }
            current = Self.nearest(choices,to:anchor) ?? (changed ? choices.first : nil)
            if current == nil && anchor.hoverOnly { current = choices.first }
        } else if next.layer != nil {
            current = next.items.first
        } else {
            let point = CGEvent(source:nil)?.location ?? .zero
            current = next.items.first { $0.frame.contains(point) && !$0.hoverOnly } ??
                next.items.last { $0.role == "AXTextArea" } ?? next.items.first { !$0.hoverOnly }
        }
        // Keep the region even across several pages containing only plain text.
        emptyAnchor = current == nil && !changed ? anchor : nil
        let scrolled = scrollKey
        scrollKey = nil
        if let key = scrolled, !changed, let item = current, let target = neighbor(item,key),
           target.region == item.region {
            select(target)
            return
        }
        if old == nil && current == nil { tip(LocalizationStore.currentText("echo.navigation.target")) }
        display()
    }

    private func neighbor(_ origin: Item, _ key: RemoteButton) -> Item? {
        guard let snapshot else { return nil }
        return Self.destination(snapshot.items, from:origin, direction:key)
    }

    static func destination(_ all: [Item], from origin: Item, direction key: RemoteButton) -> Item? {
        // Cross a vertical boundary only when scrolling in that direction is exhausted.
        // Window controls should never win a distant diagonal fallback.
        let vertical = key == .up || key == .down
        let atEdge = key == .up ? origin.atTop : origin.atBottom
        let items = all.filter { item in
            if item.node == origin.node { return true }
            if vertical && item.windowControl &&
                abs(item.center.x - origin.center.x) > max(item.frame.width,origin.frame.width) / 2 { return false }
            if !vertical || origin.region == nil || origin.region == item.region { return true }
            return atEdge && abs(item.center.x - origin.center.x) <= max(item.frame.width,origin.frame.width) / 2
        }
        guard let index = items.firstIndex(where: { $0.node == origin.node }) else { return nil }
        // Prefer the next control along the same row/column. A wide editor
        // above a toolbar can have a closer center than the adjacent button.
        let forward: CGFloat = key == .up || key == .left ? -1 : 1
        let base = origin.frame
        var best: (item: Item, gap: CGFloat, offset: CGFloat)?
        for (i,item) in items.enumerated() where i != index {
            let f = item.frame
            let advance = forward * (vertical ? f.midY - base.midY : f.midX - base.midX)
            let gap = advance - (vertical ? f.height + base.height : f.width + base.width) / 2
            guard advance > 0, gap >= -2 else { continue }
            let offset = abs(vertical ? f.midX - base.midX : f.midY - base.midY)
            let span = vertical ? max(f.width,base.width) : max(f.height,base.height)
            guard offset <= span / 2 else { continue }
            if let best, gap > best.gap || (gap == best.gap && offset >= best.offset) { continue }
            best = (item,gap,offset)
        }
        if let best { return best.item }
        let n = MissionControlNavigator.neighbor(in:items.map { $0.frame },from:index,direction:key)
        guard n != index else { return nil }
        let fallback = items[n]
        // Avoid jumping across the entire title bar for a nearly horizontal
        // neighbor when the user pressed Up or Down.
        if vertical && abs(fallback.center.x - origin.center.x) >
            max(base.width / 2, abs(fallback.center.y - origin.center.y) * 1.4) { return nil }
        return fallback
    }

    func claims(_ source: String, _ key: RemoteButton) -> Bool {
        held.contains(source + "/" + key.rawValue) ||
            (owner == source && (Self.directions.contains(key) || key == .ok || key == .back))
    }
    func handle(_ source: String, _ key: RemoteButton, _ phase: RemoteButtonPhase) -> Bool {
        let id = source + "/" + key.rawValue
        if phase == .release {
            guard held.remove(id) != nil else { return false }
            if owner == source {
                if down == key { stopMovement() }
                if key == .ok {
                    longPress?.cancel()
                    longPress = nil
                    if !startedPointer { confirm() }
                    pendingClick = nil
                }
            }
            return true
        }
        guard owner == source else { return false }
        guard claims(source,key) else {
            if key != .volumeDown && key != .volumeUp && key != .mute { close() }
            return false
        }
        guard held.insert(id).inserted else { return true }
        guard active else { close(); return true }
        stopMovement()
        switch key {
        case .back:
            cancelConfirmation()
            back()
        case .ok:
            startedPointer = false
            pendingClick = current?.node
            let work = DispatchWorkItem { [weak self] in
                guard let self, self.active, self.held.contains(id) else { return }
                self.startedPointer = true
                if !self.pointer {
                    self.clearHover(restore:false)
                    self.pointer = true
                    self.hide()
                    if let point = self.current?.center { _ = KeyboardInjector.postMouseMoved(to:point) }
                    self.tip(LocalizationStore.currentText("echo.navigation.pointer"))
                }
            }
            longPress = work
            DispatchQueue.main.asyncAfter(deadline:.now()+0.48,execute:work)
        default:
            cancelConfirmation()
            down = key
            if pointer, let direction = MouseMoveDirection(rawValue:key.rawValue) {
                motion.begin(button:key,direction:direction,distance:24)
            } else {
                step(key)
                let timer = Timer(timeInterval:0.15,repeats:true) { [weak self] _ in
                    guard let self, self.down == key else { return }
                    self.step(key)
                }
                timer.fireDate = Date(timeIntervalSinceNow:0.38)
                RunLoop.main.add(timer,forMode:.common)
                repeatTimer = timer
            }
        }
        return true
    }

    private var active: Bool {
        guard let ax else { return false }
        return NSWorkspace.shared.frontmostApplication?.processIdentifier == ax.pid
    }
    private func cancelConfirmation() {
        longPress?.cancel()
        longPress = nil
        pendingClick = nil
        startedPointer = true
    }
    private func stopMovement() {
        repeatTimer?.invalidate()
        repeatTimer = nil
        if pointer && down != nil { motion.stopAll(reason:"navigation") }
        down = nil
    }
    private func rescan(after delay: TimeInterval) {
        // Drop any pre-click scan so an obsolete layer cannot reappear.
        generation &+= 1
        reading = false
        let token = generation
        pausedUntil = now + delay
        DispatchQueue.main.asyncAfter(deadline:.now()+delay) { [weak self] in
            if self?.generation == token { self?.refresh() }
        }
    }
    private func confirm() {
        guard active, !busy, let ax else { return }
        if pointer {
            _ = KeyboardInjector.postLeftClick()
        } else {
            guard !missingWindow, let item = current, item.node == pendingClick, let snapshot,
                  !item.hoverOnly || isHovered(item),
                  ax.activate(item,window:snapshot.window) else {
                refresh()
                return
            }
        }
        rescan(after:0.13)
    }

    private func back() {
        if pointer { pointer = false; display(); refresh(); return }
        guard snapshot?.layer != nil || !history.isEmpty else { close(); return }
        guard !busy, let ax, let snapshot, ax.element(ax.app,"AXFocusedWindow") == snapshot.window else { return }
        for state in [true,false] { _ = KeyboardInjector.postKeyState(code:53,isDown:state,flags:[]) }
        rescan(after:0.13)
    }

    private func step(_ key: RemoteButton) {
        guard active else { close(); return }
        guard !missingWindow, !busy, scrollKey == nil, let item = current ?? emptyAnchor, let ax else { return }
        if let target = neighbor(item,key) {
            select(target)
            return
        }
        guard key == .up || key == .down, let region = item.region ?? snapshot?.layer,
              let snapshot, ax.element(ax.app,"AXFocusedWindow") == snapshot.window,
              let frame = ax.frame(region) else { return }
        var point = item.center
        if ax.codex, snapshot.layer == nil,
           let editor = snapshot.items.last(where:{ $0.role == "AXTextArea" && $0.region == region }),
           let body = ScrollRegionInjector.conversationPoint(window:snapshot.bounds,editor:editor.frame,
                                                             learned:nil,chatApp:true) {
            point = body
        }
        guard frame.contains(point), ax.contains(region,point),
              let event = CGEvent(scrollWheelEvent2Source:nil,units:.pixel,wheelCount:1,
                                  wheel1:Int32(min(240,frame.height * 0.42)) * (key == .up ? 1 : -1),
                                  wheel2:0,wheel3:0) else { return }
        event.location = point
        event.post(tap:.cghidEventTap)
        scrollKey = key
        rescan(after:0.09)
    }

    private func isHovered(_ item: Item) -> Bool {
        guard let point = CGEvent(source:nil)?.location else { return false }
        return item.frame.contains(point)
    }

    private func clearHover(restore: Bool) {
        defer { hoverOrigin = nil; hoverPoint = nil; hoveredNode = nil }
        guard restore, active, let last = hoverPoint, let start = hoverOrigin,
              let point = CGEvent(source:nil)?.location,
              hypot(point.x-last.x,point.y-last.y) < 2 else { return }
        _ = KeyboardInjector.postMouseMoved(to:start)
    }

    // A direction press may reveal a message action. Passive previews never
    // move the cursor, and moving the cursor by hand cancels restoration.
    private func select(_ target: Item) {
        guard target.hoverOnly else {
            clearHover(restore:true)
            current = target
            display()
            return
        }
        guard let ax, let snapshot, active,
              ax.element(ax.app,"AXFocusedWindow") == snapshot.window,
              ax.frame(target.node)?.contains(target.center) == true,
              let start = CGEvent(source:nil)?.location,
              KeyboardInjector.postMouseMoved(to:target.center) else { refresh(); return }
        if let previous = hoverPoint, hypot(previous.x-start.x,previous.y-start.y) >= 2 {
            hoverOrigin = start
        }
        if hoverOrigin == nil { hoverOrigin = start }
        hoverPoint = target.center
        hoveredNode = target.node
        current = target
        hide()
        let token = generation
        DispatchQueue.main.asyncAfter(deadline:.now()+0.12) { [weak self] in
            guard let self, self.generation == token, self.active,
                  self.current?.node == target.node, self.hoveredNode == target.node else { return }
            if self.isHovered(target) { self.display() } else { self.refresh() }
        }
    }

    private func hide() { panels.forEach { $0.orderOut(nil) } }

    private func display() {
        guard let item = current, !pointer else { hide(); return }
        if !item.hoverOnly && hoveredNode != nil { clearHover(restore:true) }
        if item.hoverOnly && !isHovered(item) { hide(); return }
        var frames = [item.frame]
        for key in Self.directions {
            guard let peer = neighbor(item,key), !frames.contains(peer.frame) else { continue }
            if peer.hoverOnly && !(item.hoverOnly && abs(item.center.y-peer.center.y) <= 2 &&
                                   abs(item.center.x-peer.center.x) <= 40) { continue }
            frames.append(peer.frame)
        }
        while panels.count < frames.count {
            let panel = NSPanel(contentRect:.zero,styleMask:[.nonactivatingPanel,.borderless],backing:.buffered,defer:false)
            panel.isOpaque = false
            panel.hasShadow = false
            panel.backgroundColor = .clear
            panel.ignoresMouseEvents = true
            panel.hidesOnDeactivate = false
            panel.level = .popUpMenu
            panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
            let main = panels.isEmpty
            let view = NSView()
            view.wantsLayer = true
            view.layer?.cornerRadius = 7
            view.layer?.borderWidth = main ? 3 : 1.5
            view.layer?.borderColor = NSColor.systemBlue.withAlphaComponent(main ? 1 : 0.46).cgColor
            view.layer?.backgroundColor = NSColor.systemBlue.withAlphaComponent(main ? 0.10 : 0.025).cgColor
            panel.contentView = view
            panels.append(panel)
        }
        for (i,panel) in panels.enumerated() {
            guard frames.indices.contains(i) else { panel.orderOut(nil); continue }
            let f = frames[i].insetBy(dx:-2,dy:-2)
            let rect = CGRect(x:f.minX,y:(NSScreen.screens.first?.frame.maxY ?? 0)-f.maxY,width:f.width,height:f.height)
            if panel.frame != rect {
                if i == 0 && panel.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                    NSAnimationContext.runAnimationGroup { context in
                        context.duration = 0.075
                        panel.animator().setFrame(rect,display:true)
                    }
                } else { panel.setFrame(rect,display:true) }
            }
            if !panel.isVisible { panel.orderFrontRegardless() }
        }
    }

    func reset(_ source: String) {
        if owner == source { close() }
        held = held.filter { !$0.hasPrefix(source + "/") }
    }
    func close() {
        guard owner != nil else { return }
        generation &+= 1
        clearHover(restore:true)
        owner = nil
        cancelConfirmation()
        stopMovement()
        timer?.invalidate()
        timer = nil
        ax = nil
        reading = false
        missingWindow = false
        pausedUntil = 0
        pointer = false
        history.removeAll()
        scrollKey = nil
        current = nil
        emptyAnchor = nil
        snapshot = nil
        hide()
    }
}
