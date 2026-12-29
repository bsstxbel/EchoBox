import AppKit

// Frames stay in AX / Quartz coordinates until the overlay is drawn.
struct NavigationAX {
    struct Item {
        let node: AXUIElement
        let frame: CGRect
        let role: String
        let region: AXUIElement?
        let action: String
        var hoverOnly = false
        var focusedInput = false
        var searchInput = false
        var sidebarRow = false
        var sidebarHeader = false
        var sidebarFooter = false
        var regionFrame: CGRect?
        var atTop = false
        var atBottom = false
        var center: CGPoint { CGPoint(x: frame.midX, y: frame.midY) }
    }
    struct Snapshot {
        let window: AXUIElement
        let bounds: CGRect
        let layer: AXUIElement?
        let items: [Item]
    }
    let pid: pid_t
    let app: AXUIElement
    let codex: Bool
    init(_ pid: pid_t) {
        self.pid = pid
        codex = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier?.lowercased() == "com.openai.codex"
        app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.18)
    }
    func value(_ node: AXUIElement, _ key: String) -> CFTypeRef? {
        var result: CFTypeRef?
        AXUIElementCopyAttributeValue(node, key as CFString, &result)
        return result
    }
    func element(_ node: AXUIElement, _ key: String) -> AXUIElement? {
        guard let v = value(node,key), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
        return (v as! AXUIElement)
    }
    func rect(_ p: CFTypeRef?, _ s: CFTypeRef?) -> CGRect? {
        var point = CGPoint.zero, size = CGSize.zero
        guard let p, let s, CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID(),
              AXValueGetValue(p as! AXValue,.cgPoint,&point), AXValueGetValue(s as! AXValue,.cgSize,&size),
              size.width > 0, size.height > 0 else { return nil }
        return CGRect(origin:point,size:size)
    }
    func frame(_ node: AXUIElement) -> CGRect? { rect(value(node,"AXPosition"),value(node,"AXSize")) }

    static func isPassThroughLayer(role: String?, classes: [String], empty: Bool) -> Bool {
        role == "AXGroup" && empty && classes.contains("pointer-events-none") &&
            classes.contains("fixed") && classes.contains("inset-0")
    }

    func contains(_ root: AXUIElement, _ point: CGPoint) -> Bool {
        var cache = [AXUIElement:AXUIElement]()
        return contains(root,point,overlays:&cache)
    }

    private func contains(_ root: AXUIElement, _ point: CGPoint,
                          overlays: inout [AXUIElement:AXUIElement]) -> Bool {
        var hit: AXUIElement?
        guard AXUIElementCopyElementAtPosition(app,Float(point.x),Float(point.y),&hit) == .success,
              let leaf = hit else { return false }
        if CFEqual(leaf,root) { return true }
        // Chromium may report a transparent, pointer-inert paint layer for
        // every coordinate. Only trust a live, same-window target beneath it.
        if codex {
            if overlays[leaf] == nil,
               let classes = value(leaf,"AXDOMClassList") as? [String],
               classes.contains("pointer-events-none"),
               Self.isPassThroughLayer(role:value(leaf,"AXRole") as? String,classes:classes,
                   empty:(value(leaf,"AXChildren") as? [AXUIElement])?.isEmpty == true),
               let window = element(leaf,"AXWindow"), let bounds = frame(window),
               let cover = frame(leaf), cover.insetBy(dx:-2,dy:-2).contains(bounds) {
                overlays[leaf] = window
            }
            if let window = overlays[leaf] {
                return root == window || (element(root,"AXWindow") == window &&
                    frame(root)?.contains(point) == true && value(root,"AXHidden") as? Bool != true)
            }
        }
        for _ in 0..<40 {
            guard let node = hit else { break }
            if CFEqual(node,root) { return true }
            hit = element(node,"AXParent")
        }
        return false
    }

    static func isWindowControl(_ subrole: String) -> Bool {
        ["AXCloseButton","AXMinimizeButton","AXZoomButton","AXFullScreenButton"].contains(subrole)
    }

    // AX routes same-process requests directly into AppKit/SwiftUI, including
    // hit testing. Those calls must execute on the main thread.
    static func scanQueue(for pid: pid_t, external: DispatchQueue) -> DispatchQueue {
        pid == getpid() ? .main : external
    }

    // Codex retains invisible message actions in its AX tree, including AXPress.
    static func needsHover(_ classes: [String]) -> Bool {
        classes.contains { $0.contains("--actions-opacity:0") && $0.contains("content-visibility:hidden") } ||
            (classes.contains("opacity-0") && classes.contains { $0.contains("hover") && $0.hasSuffix(":opacity-100") })
    }

    static func isChatThumbnail(role: String, classes: [String]) -> Bool {
        ["AXPopUpButton","AXButton"].contains(role) && classes.contains("size-20") &&
            classes.contains("cursor-interaction") && classes.contains("rounded-lg") &&
            classes.contains("border-strong")
    }

    private func edges(_ region: AXUIElement) -> (Bool,Bool) {
        guard value(region,"AXRole") as? String == "AXScrollArea",
              let viewport = frame(region) else { return (false,false) }
        if let bar = element(region,"AXVerticalScrollBar"),
           let position = value(bar,"AXValue") as? Double, (0...1).contains(position) {
            return (position <= 0.0001, position >= 0.9999)
        }
        // SwiftUI sidebars can expose all rows directly without a scrollbar.
        // Be conservative with virtual lists and unknown viewport contents.
        guard let children = value(region,"AXChildren") as? [AXUIElement],
              !children.isEmpty, children.count <= 64 else { return (false,false) }
        let frames = children.compactMap { frame($0) }
        guard frames.count == children.count else { return (false,false) }
        let extent = frames.reduce(CGRect.null) { $0.union($1) }
        return (extent.minY >= viewport.minY - 1, extent.maxY <= viewport.maxY + 1)
    }

    // Read properties in a single IPC per node. Never read message text or field values.
    func scan() -> Snapshot? {
        guard let win = element(app,"AXFocusedWindow"), let bounds = frame(win) else { return nil }
        let keys = ["AXRole","AXSubrole","AXPosition","AXSize","AXEnabled","AXChildren","AXVisibleChildren","AXModal","AXHidden"] as CFArray
        let deadline = ProcessInfo.processInfo.systemUptime + 1.25
        var count = 0, items = [Item](), top: AXUIElement?
        let layers = ["AXMenu","AXSheet","AXPopover","AXDialog","AXDrawer"]
        let roots = [element(app,"AXFocusedUIElement"),element(app,"AXShownMenuUIElement")]
        var start = win
        for root in roots {
            var cursor = root
            for _ in 0..<40 {
                guard let node = cursor, !CFEqual(node,win) else { break }
                if layers.contains(value(node,"AXRole") as? String ?? "") {
                    start = node
                    break
                }
                cursor = element(node,"AXParent")
            }
        }
        // Carry the closest scroll region with each branch. The release build
        // crashed reading a recursively captured regions.last during AX traversal.
        struct Branch {
            let node: AXUIElement
            let clip: CGRect
            let depth: Int
            let layer: AXUIElement?
            let region: AXUIElement?
            let webDepth: Int?
        }
        var pending = [Branch(node:start, clip:bounds, depth:0, layer:nil, region:nil, webDepth:nil)]
        while count < 3200, ProcessInfo.processInfo.systemUptime < deadline, let branch = pending.popLast() {
            let node = branch.node, depth = branch.depth, parentLayer = branch.layer
            var webDepth = branch.webDepth
            // Only Codex portal siblings can supersede an already discovered layer.
            guard top == parentLayer || webDepth.map({ depth == $0 + 2 }) == true else { continue }
            count += 1
            var raw: CFArray?
            guard AXUIElementCopyMultipleAttributeValues(node,keys,[],&raw) == .success,
                  let a = raw as? [AnyObject], a.count == 9, a[8] as? Bool != true, let role = a[0] as? String else { continue }
            if ["AXStaticText","AXScrollBar","AXSplitter","AXMenuBar"].contains(role) { continue }
            let sub = a[1] as? String ?? ""
            if Self.isWindowControl(sub) { continue }
            let box = rect(a[2],a[3])
            if role == "AXWebArea" && codex { webDepth = depth }
            // Codex mounts its composer popovers as siblings of the full-size web app.
            let portal = webDepth.map { depth == $0 + 2 } == true && role == "AXGroup" &&
                box.map { $0.width >= 60 && $0.height >= 40 && ($0.width < bounds.width - 10 || $0.height < bounds.height - 10) } == true
            let overlay = portal || layers.contains(role) || ["AXDialog","AXSystemDialog","AXPopover","AXApplicationAlertDialog"].contains(sub) || (a[7] as? Bool == true && role != "AXWindow")
            var layer = parentLayer
            var visible = branch.clip
            if overlay, let box {
                top = node
                layer = node
                items.removeAll()
                visible = box
            }
            let pane = codex && role == "AXGroup" && box.map {
                $0.height > bounds.height * 0.85 && $0.width > 150 && $0.width < bounds.width * 0.95
            } == true && !overlay && layer == nil
            let scroll = pane || ["AXScrollArea","AXList","AXOutline","AXTable","AXWebArea"].contains(role)
            var region = branch.region
            if scroll, let box {
                visible = visible.intersection(box)
                if visible.isEmpty { continue }
                region = node
            }
            if let box, box.intersects(visible), a[4] as? Bool != false,
               top == layer, role != "AXWindow", !scroll, !overlay {
                let f = box.intersection(visible)
                var names: CFArray?
                AXUIElementCopyActionNames(node,&names)
                let actions = names as? [String] ?? []
                let action: String?
                if role == "AXGroup" && (f.height < 8 || f.width < 8 || f.height > 65 && (a[5] as? [AXUIElement] ?? []).count > 1) { action = nil }
                else if actions.contains("AXPress") { action = "AXPress" }
                else if ["AXTextField","AXTextArea","AXComboBox","AXSearchField"].contains(role) { action = "focus" }
                else if role == "AXRow" || role == "AXCell" && actions.contains("AXPick") { action = "select" }
                else if ["AXPopUpButton","AXMenuButton"].contains(role) && actions.contains("AXShowMenu") { action = "AXShowMenu" }
                else { action = nil }
                if let action, f.width >= 4, f.height >= 4 {
                    var item = Item(node:node,frame:f,role:role,region:layer ?? region,action:action)
                    if ["AXTextField","AXTextArea","AXComboBox","AXSearchField"].contains(role) {
                        item.focusedInput = value(node,"AXFocused") as? Bool == true
                        item.searchInput = role == "AXSearchField" || sub == "AXSearchField"
                    }
                    if codex && layer == nil && f.width <= 64 && f.height <= 48 {
                        item.hoverOnly = Self.needsHover(value(node,"AXDOMClassList") as? [String] ?? [])
                    }
                    items.append(item)
                    if !["AXRow","AXCell","AXGroup"].contains(role) { continue }
                }
            }
            guard depth < 64 else { continue }
            let children = (a[6] as? [AXUIElement]).flatMap { $0.isEmpty ? nil : $0 } ?? a[5] as? [AXUIElement] ?? []
            // Reverse the push order to preserve the AX traversal and focus order.
            for child in children.prefix(3200 - count - pending.count).reversed() {
                pending.append(Branch(node:child, clip:visible, depth:depth + 1, layer:layer,
                                      region:region, webDepth:webDepth))
            }
        }
        var overlays = [AXUIElement:AXUIElement]()
        var unique = Set<String>()
        var filtered = items.filter {
            ProcessInfo.processInfo.systemUptime < deadline && contains($0.node,$0.center,overlays:&overlays) &&
                unique.insert(NSStringFromRect($0.frame.integral)).inserted
        }
        // Chromium sometimes gives both a wrapping group and its child a press action.
        let controls = filtered.filter { $0.role != "AXGroup" }
        filtered.removeAll { group in
            group.role == "AXGroup" && controls.contains { group.frame.contains($0.frame) }
        }
        // Codex exposes messages as nested lists. Group them with the composer in
        // the same column, without swallowing the sidebar or the right-hand pane.
        if codex, top == nil, let editor = filtered.last(where: {
            $0.role == "AXTextArea" && $0.center.y > bounds.midY && $0.frame.width >= 80
        }), let region = editor.region, let column = frame(region), column.width < bounds.width * 0.96 {
            filtered = filtered.map { item in
                guard column.contains(item.center) else { return item }
                return Item(node:item.node,frame:item.frame,role:item.role,region:region,action:item.action,
                            hoverOnly:item.hoverOnly,focusedInput:item.focusedInput,searchInput:item.searchInput)
            }
        }
        // Codex exposes adjacent sidebar sections as separate AXLists without
        // scroll positions. Keep their true regions for scrolling and recovery.
        if codex && top == nil {
            // Pop-up rows such as More have the same styling as normal rows.
            for i in filtered.indices where filtered[i].frame.width >= 80 &&
                ["AXButton","AXPopUpButton","AXMenuButton"].contains(filtered[i].role) {
                let classes = value(filtered[i].node,"AXDOMClassList") as? [String] ?? []
                filtered[i].sidebarRow = classes.contains("sidebar-item")
                filtered[i].sidebarHeader = classes.contains("group/section-toggle")
            }
            // The pinned account strip is outside the AXList. Identify its
            // buttons by their shared narrow pane and position below the list.
            if let last = filtered.filter({ $0.sidebarRow && $0.center.x < bounds.midX })
                .max(by: { $0.frame.maxY < $1.frame.maxY }) {
                for i in filtered.indices {
                    let button = filtered[i]
                    guard ["AXButton","AXPopUpButton"].contains(button.role),
                          !button.sidebarRow, !button.sidebarHeader,
                          button.frame.minY >= last.frame.maxY - 2,
                          button.center.y >= bounds.maxY - 50,
                          button.frame.minX >= last.frame.minX - 8,
                          button.frame.maxX <= last.frame.maxX + 8,
                          let region = button.region, let pane = frame(region),
                          pane.width <= last.frame.width + 64,
                          pane.maxY >= bounds.maxY - 8 else { continue }
                    filtered[i].sidebarFooter = true
                }
            }
        }
        if top == nil {
            var limits = [AXUIElement:(Bool,Bool,CGRect?)]()
            for i in filtered.indices {
                guard let region = filtered[i].region else { continue }
                if limits[region] == nil {
                    let (top,bottom) = edges(region)
                    limits[region] = (top,bottom,frame(region))
                }
                guard let edge = limits[region] else { continue }
                filtered[i].regionFrame = edge.2
                filtered[i].atTop = edge.0
                filtered[i].atBottom = edge.1
            }
        }
        return Snapshot(window:win,bounds:bounds,layer:top,items:filtered)
    }

    func activate(_ item: Item, window: AXUIElement) -> Bool {
        guard element(app,"AXFocusedWindow") == window, let box = frame(item.node),
              box.contains(item.center), value(item.node,"AXEnabled") as? Bool != false,
              contains(item.node,item.center) else { return false }
        // Chromium advertises AXPress on chat thumbnails but can reject it.
        // Send a single click only after verifying the live foreground hit.
        if codex, item.action == "AXPress",
           Self.isChatThumbnail(role:item.role, classes:value(item.node,"AXDOMClassList") as? [String] ?? []) {
            guard NSWorkspace.shared.frontmostApplication?.processIdentifier == pid,
                  contains(item.node,item.center) else { return false }
            return KeyboardInjector.postLeftClick(at:item.center)
        }
        switch item.action {
        case "focus": return AXUIElementSetAttributeValue(item.node,"AXFocused" as CFString,kCFBooleanTrue) == .success
        case "select": return AXUIElementSetAttributeValue(item.node,"AXSelected" as CFString,kCFBooleanTrue) == .success
        default: return AXUIElementPerformAction(item.node,item.action as CFString) == .success
        }
    }
}
