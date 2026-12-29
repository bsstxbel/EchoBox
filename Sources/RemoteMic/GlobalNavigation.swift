import AppKit

/// A single remote owns the session. Only external AX scans leave the main queue.
final class GlobalNavigation {
    typealias Item = NavigationAX.Item
    static let directions: [RemoteButton] = [.up,.down,.left,.right]
    // A wide control can lead to several narrower ones. Remember the actual
    // path only while both endpoints are still present at their old positions.
    struct Route {
        private var steps: [(from: Item, to: Item, back: RemoteButton)] = []

        func previous(_ items: [Item], from origin: Item, direction: RemoteButton) -> Item? {
            guard let step = steps.last, step.back == direction, step.to.node == origin.node,
                  step.to.frame == origin.frame else { return nil }
            return items.first { $0.node == step.from.node && $0.frame == step.from.frame }
        }

        mutating func move(from: Item, to: Item, direction: RemoteButton) {
            if let last = steps.last, last.to.node != from.node || last.to.frame != from.frame { steps.removeAll() }
            if let last = steps.last, last.back == direction, last.from.node == to.node,
               last.from.frame == to.frame { steps.removeLast(); return }
            let back: RemoteButton
            switch direction {
            case .up: back = .down
            case .down: back = .up
            case .left: back = .right
            case .right: back = .left
            default: return
            }
            steps.append((from,to,back))
            if steps.count > 32 { steps.removeFirst() }
        }
    }
    private var route = Route()
    private var queuedDirection: RemoteButton?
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
    private var inputWaitUntil: TimeInterval = 0
    private var pausedUntil: TimeInterval = 0
    private var awaitingScroll = false
    private var scrollTimer: Timer?
    private var scrollRelease: TimeInterval?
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
        inputWaitUntil = now + 2
        ax = client
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval:0.48,repeats:true) { [weak self] _ in self?.refresh() }
    }

    private func refresh() {
        guard let ax else { return }
        guard NSWorkspace.shared.frontmostApplication?.processIdentifier == ax.pid else { close(); return }
        guard !reading, !busy, scrollTimer == nil else { return }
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
                    self.queuedDirection = nil
                    self.awaitingScroll = false
                    self.missingWindow = true
                }
            }
        }
    }

    static func nearest(_ items: [Item], to previous: Item) -> Item? {
        if let same = items.first(where:{ $0.node == previous.node }) { return same }
        var peers = items.filter { $0.region == previous.region }
        if previous.sidebarRow {
            let rows = items.filter { $0.sidebarRow && alignedRows(previous.frame,$0.frame) }
            if !rows.isEmpty { peers = rows }
        }
        func distance(_ target: Item) -> CGFloat {
            hypot(target.center.x - previous.center.x,target.center.y - previous.center.y)
        }
        return peers.min { distance($0) < distance($1) }
    }

    private static func isInput(_ item: Item) -> Bool {
        ["AXTextArea","AXTextField","AXComboBox","AXSearchField"].contains(item.role)
    }

    static func initialTarget(_ items: [Item], pointer: CGPoint?) -> Item? {
        let visible = items.filter { !$0.hoverOnly }
        let fields = visible.filter(isInput)
        if let focused = fields.first(where: { $0.focusedInput }) { return focused }
        if let composer = fields.last(where: { $0.role == "AXTextArea" }) { return composer }
        if let field = fields.first(where: { !$0.searchInput && $0.role != "AXSearchField" }) { return field }
        if let search = fields.first { return search }
        if let pointer, let hit = visible.first(where: { $0.frame.contains(pointer) }) { return hit }
        return visible.first
    }

    private func update(_ next: NavigationAX.Snapshot) {
        let old = snapshot
        let changed = old?.layer != next.layer || old?.window != next.window
        var anchor = current ?? emptyAnchor
        if changed {
            stopMovement()
            route = Route()
            queuedDirection = nil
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
        // Web views can publish the editor after the first toolbar-only scan.
        if old != nil && changed { inputWaitUntil = 0 }
        if now < inputWaitUntil, let field = Self.initialTarget(next.items,pointer:nil),
           Self.isInput(field) {
            current = field
            inputWaitUntil = 0
        } else if let anchor {
            let choices = next.items.filter { !$0.hoverOnly || ($0.node == anchor.node && isHovered($0)) }
            current = Self.nearest(choices,to:anchor) ?? (changed ? choices.first : nil)
            if current == nil && anchor.hoverOnly { current = choices.first }
        } else {
            current = Self.initialTarget(next.items,pointer:next.layer == nil ? CGEvent(source:nil)?.location : nil)
        }
        if current?.node != anchor?.node { route = Route() }
        // Keep the region even across several pages containing only plain text.
        emptyAnchor = current == nil && !changed ? anchor : nil
        awaitingScroll = false
        if let key = queuedDirection {
            queuedDirection = nil
            if let item = current, let target = neighbor(item,key) {
                move(from:item,to:target,key:key)
                return
            }
        }
        if old == nil && current == nil { tip(LocalizationStore.currentText("echo.navigation.target")) }
        display()
    }

    private func neighbor(_ origin: Item, _ key: RemoteButton) -> Item? {
        guard let snapshot else { return nil }
        // After scrolling through a page of plain text the old AX node may
        // no longer exist. Use it only as geometry, never as a click target.
        if current == nil && emptyAnchor != nil {
            return Self.destination(snapshot.items + [origin],from:origin,direction:key)
        }
        return route.previous(snapshot.items,from:origin,direction:key) ??
            Self.destination(snapshot.items, from:origin, direction:key)
    }

    private static func alignedRows(_ a: CGRect, _ b: CGRect) -> Bool {
        let overlap = min(a.maxX,b.maxX) - max(a.minX,b.minX)
        return overlap >= min(a.width,b.width) * 0.7
    }

    // Treat the primary rows as one column, irrespective of nested AX lists.
    // Nearby section actions remain reachable horizontally from the first row.
    private static func sidebarTarget(_ all: [Item], _ origin: Item, _ key: RemoteButton) -> Item? {
        let base = origin.frame
        if !origin.sidebarRow {
            guard !origin.sidebarFooter, !origin.hoverOnly,
                  key == .up || key == .down, origin.sidebarHeader || base.width <= 48 else { return nil }
            let rows = all.filter {
                $0.sidebarRow && $0.frame.minX <= base.midX && $0.frame.maxX >= base.midX
            }
            guard rows.contains(where: { $0.frame.minY >= base.maxY - 2 && $0.frame.minY <= base.maxY + 32 })
                else { return nil }
            if key == .up { return rows.filter { $0.frame.maxY <= base.minY + 2 }.max { $0.center.y < $1.center.y } }
            return rows.filter { $0.frame.minY >= base.maxY - 2 }.min { $0.center.y < $1.center.y }
        }
        if key == .up || key == .down {
            let sign: CGFloat = key == .up ? -1 : 1
            return all.filter {
                $0.sidebarRow && $0.node != origin.node && alignedRows(base,$0.frame) &&
                sign * ($0.center.y - base.midY) >= (base.height + $0.frame.height)/2 - 2
            }.min { abs($0.center.y-base.midY) < abs($1.center.y-base.midY) }
        }
        let above = all.filter {
            !$0.sidebarRow && !$0.sidebarFooter && !$0.hoverOnly &&
            $0.frame.maxY <= base.minY + 2 && $0.frame.maxY >= base.minY - 32 &&
            $0.center.x >= base.minX && $0.center.x <= base.maxX &&
            (key == .left ? $0.sidebarHeader :
                !$0.sidebarHeader && $0.frame.width <= 48 && $0.center.x > base.midX)
        }
        return above.max { $0.frame.maxY < $1.frame.maxY }

    }

    static func destination(_ all: [Item], from origin: Item, direction key: RemoteButton) -> Item? {
        // Sections of one visible sidebar share a column. Other panes require a scroll boundary.
        let vertical = key == .up || key == .down
        let atEdge = key == .up ? origin.atTop : origin.atBottom
        if let target = sidebarTarget(all,origin,key) { return target }
        let items = all.filter { item in
            if item.node == origin.node { return true }
            // The wide list row overlaps multiple footer buttons. A smaller
            // button's horizontal center offset must not turn Down into Left.
            let enteringFooter = (origin.sidebarRow || origin.sidebarHeader) && item.sidebarFooter
            let leavingFooter = origin.sidebarFooter && item.sidebarRow
            if enteringFooter || leavingFooter {
                let row = enteringFooter ? origin : item
                let button = enteringFooter ? item : origin
                guard button.center.x >= row.frame.minX, button.center.x <= row.frame.maxX else { return false }
                if enteringFooter {
                    return key == .down && !all.contains { other in
                        other.sidebarFooter && other.frame.minX < button.frame.minX &&
                        other.center.x >= row.frame.minX && abs(other.center.y - button.center.y) < 12
                    }
                }
                return key == .up
            }
            if !vertical {
                // Do not count a control inside the source column as a left/right exit.
                let a = origin.frame, b = item.frame
                if b.minY >= a.maxY - 2 || a.minY >= b.maxY - 2 {
                    return b.minX >= a.maxX - 2 || a.minX >= b.maxX - 2
                }
                return true
            }
            if origin.region == nil || origin.region == item.region { return true }
            // A header can enter a list without interrupting direct row-to-row travel.
            if (origin.sidebarRow || origin.sidebarHeader) && item.sidebarRow {
                return alignedRows(origin.frame,item.frame)
            }
            // Distinct stacked viewports can both be visible even if their
            // accessibility providers expose no usable scroll position.
            if !origin.sidebarRow, !item.sidebarRow,
               let a = origin.regionFrame, let b = item.regionFrame,
               alignedRows(a,b), alignedRows(origin.frame,item.frame) {
                let gap = key == .up ? a.minY - b.maxY : b.minY - a.maxY
                if (-2...32).contains(gap) { return true }
            }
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
        if !vertical && abs(fallback.center.y - origin.center.y) >
            max(base.height / 2, abs(fallback.center.x - origin.center.x) * 1.4) { return nil }
        if vertical && abs(fallback.center.x - origin.center.x) >
            max(base.width / 2, abs(fallback.center.y - origin.center.y) * 1.4) { return nil }
        return fallback
    }

    static func scrollSign(_ key: RemoteButton) -> Int32? {
        switch key {
        case .volumeUp: return 1
        case .volumeDown: return -1
        default: return nil
        }
    }

    func claims(_ source: String, _ key: RemoteButton) -> Bool {
        held.contains(source + "/" + key.rawValue) ||
            (owner == source && (Self.directions.contains(key) || Self.scrollSign(key) != nil || key == .ok || key == .back))
    }
    func handle(_ source: String, _ key: RemoteButton, _ phase: RemoteButtonPhase) -> Bool {
        let id = source + "/" + key.rawValue
        if phase == .release {
            guard held.remove(id) != nil else { return false }
            if owner == source {
                if down == key {
                    if scrollTimer != nil { scrollRelease = now; down = nil }
                    else { stopMovement() }
                }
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
            if key != .mute { close() }
            return false
        }
        guard held.insert(id).inserted else { return true }
        guard active else { close(); return true }
        inputWaitUntil = 0
        stopMovement()
        queuedDirection = nil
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
                    self.route = Route()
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
            if let sign = Self.scrollSign(key) {
                scroll(sign)
            } else if pointer, let direction = MouseMoveDirection(rawValue:key.rawValue) {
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
        if scrollTimer != nil { finishScroll() }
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
        guard active, !busy, !awaitingScroll, let ax else { return }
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
        route = Route()
        rescan(after:0.13)
    }

    private func back() {
        if pointer { pointer = false; display(); refresh(); return }
        guard snapshot?.layer != nil || !history.isEmpty else { close(); return }
        guard !busy, let ax, let snapshot, ax.element(ax.app,"AXFocusedWindow") == snapshot.window else { return }
        for state in [true,false] { _ = KeyboardInjector.postKeyState(code:53,isDown:state,flags:[]) }
        route = Route()
        rescan(after:0.13)
    }

    private func step(_ key: RemoteButton) {
        guard active else { close(); return }
        guard !missingWindow else { return }
        if awaitingScroll { queuedDirection = key; return }
        guard !busy else { return }
        if let item = current ?? emptyAnchor, let target = neighbor(item,key) {
            move(from:item,to:target,key:key)
        }
    }

    private func move(from item: Item, to target: Item, key: RemoteButton) {
        let saved = route
        route.move(from:item,to:target,direction:key)
        select(target)
        if current?.node != target.node { route = saved }
    }

    // Distance is time-based, so late frames do not trigger a page-sized jump.
    static func scrollSpeed(elapsed: Double, released: Double?) -> Double {
        let ramp = min(1, elapsed / 0.08)
        let speed = (660 + 360 * min(1, elapsed / 0.7)) * ramp
        guard let released else { return speed }
        let fade = max(0, elapsed - max(0.13, released)) / 0.10
        return speed * max(0, 1 - fade)
    }

    private func finishScroll() {
        scrollTimer?.invalidate()
        scrollTimer = nil
        scrollRelease = nil
        if owner != nil { rescan(after:0.045) }
    }

    private func scroll(_ sign: Int32) {
        guard !missingWindow, !busy || awaitingScroll else { return }
        guard let ax, let snapshot, ax.element(ax.app,"AXFocusedWindow") == snapshot.window else { return }
        let item = current ?? emptyAnchor
        let root = snapshot.layer ?? snapshot.window
        let region = pointer ? root : item?.region ?? root
        guard let frame = ax.frame(region) else { return }
        var point = item?.center ?? CGPoint(x:frame.midX, y:frame.midY)
        if pointer {
            guard let location = CGEvent(source:nil)?.location else { return }
            point = location
        } else if ax.codex, snapshot.layer == nil,
                  let editor = snapshot.items.last(where:{ $0.role == "AXTextArea" && $0.region == region }),
                  let body = ScrollRegionInjector.conversationPoint(window:snapshot.bounds,editor:editor.frame,
                                                                   learned:nil,chatApp:true) {
            point = body
        }
        guard frame.contains(point), ax.contains(region,point) else { return }
        // Keep a fixed hit point. Avoid rescanning and repainting the AX tree per tick.
        generation &+= 1
        reading = false
        route = Route()
        awaitingScroll = true
        hide()
        let start = now
        var last = start, lastCheck = start, remainder = 0.0
        let timer = Timer(timeInterval:1.0/60, repeats:true) { [weak self] timer in
            guard let self, self.active else { timer.invalidate(); self?.close(); return }
            let time = self.now
            let speed = Self.scrollSpeed(elapsed:time-start, released:self.scrollRelease.map { $0-start })
            guard speed > 0 else { self.finishScroll(); return }
            if time - lastCheck >= 0.20 {
                guard ax.element(ax.app,"AXFocusedWindow") == snapshot.window,
                      ax.contains(root, point) else { self.finishScroll(); return }
                lastCheck = time
            }
            remainder += speed * min(time-last, 1.0/30)
            last = time
            let pixels = Int32(remainder)
            guard pixels > 0 else { return }
            remainder -= Double(pixels)
            guard let event = CGEvent(scrollWheelEvent2Source:nil,units:.pixel,wheelCount:1,
                                      wheel1:pixels * sign,wheel2:0,wheel3:0) else {
                self.finishScroll()
                return
            }
            event.location = point
            event.setIntegerValueField(.scrollWheelEventIsContinuous,value:1)
            event.setIntegerValueField(.eventSourceUserData,value:KeyboardInjector.syntheticEventMarker)
            event.post(tap:.cghidEventTap)
        }
        scrollTimer = timer
        RunLoop.main.add(timer,forMode:.common)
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
        route = Route()
        queuedDirection = nil
        awaitingScroll = false
        current = nil
        emptyAnchor = nil
        snapshot = nil
        hide()
    }
}
