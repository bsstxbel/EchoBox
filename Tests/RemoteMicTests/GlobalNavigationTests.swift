import AppKit
import Testing
@testable import RemoteMic

struct GlobalNavigationTests {
    private func item(_ id: Int32, _ x: CGFloat, _ y: CGFloat, pane: Int32? = 80) -> NavigationAX.Item {
        .init(node: AXUIElementCreateApplication(id),frame:CGRect(x:x,y:y,width:28,height:28),
              role:"AXButton",region:pane.map { AXUIElementCreateApplication($0) },action:"AXPress")
    }

    @Test func sidebarRowsFormABidirectionalColumn() {
        for width: CGFloat in [175,234,340] {
            var rows = [NavigationAX.Item]()
            for id:Int32 in 1...8 {
                var row = NavigationAX.Item(node: AXUIElementCreateApplication(id),
                    frame:CGRect(x:8,y:CGFloat(id)*31 + (id > 3 ? 46 : 0),width:width,height:30),
                    role:id == 3 ? "AXPopUpButton" : "AXButton",
                    region:AXUIElementCreateApplication(id>3 ? 81 : 80),action:"AXPress")
                row.sidebarRow = true
                rows.append(row)
            }
            let settings = item(20,width-26,139,pane:81)
            let all = Array((rows + [settings]).reversed())
            for (a,b) in zip(rows,rows.dropFirst()) {
                #expect(GlobalNavigation.destination(all,from:a,direction:.down)?.node == b.node)
                #expect(GlobalNavigation.destination(all,from:b,direction:.up)?.node == a.node)
            }
            #expect(GlobalNavigation.destination(all,from:rows[3],direction:.right)?.node == settings.node)
            #expect(GlobalNavigation.destination(all,from:settings,direction:.up)?.node == rows[2].node)
            #expect(GlobalNavigation.nearest(Array(rows.prefix(3)),to:rows[3])?.node == rows[2].node)
        }
    }

    @Test func reverseMovementRestoresActualPath() {
        let start = item(1,20,100), middle = item(2,100,100), end = item(3,100,20)
        let items = [start,middle,end]
        var path = GlobalNavigation.Route()
        path.move(from:start,to:middle,direction:.right)
        path.move(from:middle,to:end,direction:.up)
        #expect(path.previous(items,from:end,direction:.down)?.node == middle.node)
        #expect(path.previous(items,from:end,direction:.left) == nil)
        #expect(path.previous([start,end],from:end,direction:.down) == nil)
        #expect(path.previous([item(2,100,150),end],from:end,direction:.down) == nil)
        path.move(from:end,to:middle,direction:.down)
        #expect(path.previous(items,from:middle,direction:.left)?.node == start.node)
    }

    @Test func separateVisibleListsConnectOnlyWhenAligned() {
        var a = item(1,20,60), b = item(2,20,116,pane:81)
        a.regionFrame = CGRect(x:0,y:0,width:140,height:100)
        b.regionFrame = CGRect(x:0,y:110,width:140,height:100)
        #expect(GlobalNavigation.destination([a,b],from:a,direction:.down)?.node == b.node)
        #expect(GlobalNavigation.destination([a,b],from:b,direction:.up)?.node == a.node)
        b.regionFrame = CGRect(x:0,y:0,width:140,height:210)
        #expect(GlobalNavigation.destination([a,b],from:a,direction:.down) == nil)
    }

    @Test func horizontalDoesNotJumpIntoAnOverlappingRow() {
        let field = NavigationAX.Item(node:AXUIElementCreateApplication(1),
            frame:CGRect(x:0,y:0,width:540,height:40),role:"AXTextArea",
            region:AXUIElementCreateApplication(80),action:"focus")
        let tool = item(2,400,50)
        #expect(GlobalNavigation.destination([field,tool],from:field,direction:.right) == nil)
        #expect(GlobalNavigation.destination([field,tool],from:tool,direction:.up)?.node == field.node)
    }

    @Test func onlyVolumeKeysScroll() {
        #expect(GlobalNavigation.scrollSign(.volumeUp) == 1)
        #expect(GlobalNavigation.scrollSign(.volumeDown) == -1)
        for key in GlobalNavigation.directions + [.ok, .back, .mute] {
            #expect(GlobalNavigation.scrollSign(key) == nil)
        }
        let nav = GlobalNavigation()
        #expect(!nav.claims("remote",.volumeUp))
        #expect(!nav.claims("remote",.volumeDown))
    }

    @Test func edgeDoesNotSelectWindowCloseOrSidebar() {
        let first = item(1,100,100), close = item(2,50,50,pane:nil), side = item(3,50,100,pane:81)
        let list = [first,close,side]
        #expect(GlobalNavigation.destination(list,from:first,direction:.up) == nil)
        #expect(GlobalNavigation.destination(list,from:first,direction:.left)?.node == side.node)
    }
    @Test func approvalAndModelStayOnSameRowDespiteCloserEditor() {
        let approval = item(1,110,160)
        let model = item(2,275,160)
        let editor = NavigationAX.Item(node:AXUIElementCreateApplication(3),
            frame:CGRect(x:55,y:104,width:350,height:48),role:"AXTextArea",
            region:model.region,action:"focus")
        let controls = [editor,model,approval]
        #expect(GlobalNavigation.destination(controls,from:model,direction:.left)?.node == approval.node)
        #expect(GlobalNavigation.destination(controls,from:approval,direction:.right)?.node == model.node)
        #expect(GlobalNavigation.destination(controls,from:model,direction:.up)?.node == editor.node)
    }

    @Test func verticalMovementPrefersSameColumnToCloserDiagonal() {
        let upper = item(1,100,40), lower = item(2,100,200), diagonal = item(3,142,120)
        let controls = [diagonal,upper,lower]
        #expect(GlobalNavigation.destination(controls,from:lower,direction:.up)?.node == upper.node)
        #expect(GlobalNavigation.destination(controls,from:upper,direction:.down)?.node == lower.node)
    }

    @Test func excludeSystemWindowControls() {
        for name in ["AXCloseButton","AXMinimizeButton","AXZoomButton","AXFullScreenButton"] {
            #expect(NavigationAX.isWindowControl(name))
        }
        #expect(!NavigationAX.isWindowControl("AXToolbarButton"))
        let toggle = item(5,173,84,pane:nil)
        let distant = item(6,905,39,pane:nil)
        #expect(GlobalNavigation.destination([toggle,distant],from:toggle,direction:.up) == nil)
    }

    @Test func onlyEmptyTransparentPaintLayerCanPassThrough() {
        let classes = ["pointer-events-none","fixed","inset-0","[contain:paint]"]
        #expect(NavigationAX.isPassThroughLayer(role:"AXGroup",classes:classes,empty:true))
        #expect(!NavigationAX.isPassThroughLayer(role:"AXGroup",classes:classes,empty:false))
        #expect(!NavigationAX.isPassThroughLayer(role:"AXDialog",classes:classes,empty:true))
        #expect(!NavigationAX.isPassThroughLayer(role:"AXGroup",classes:["fixed","inset-0"],empty:true))
    }

    @Test func inputBeatsPointerAndToolbar() {
        let button = item(1,0,0)
        func field(_ id:Int32,_ role:String) -> NavigationAX.Item {
            .init(node:AXUIElementCreateApplication(id),frame:CGRect(x:50,y:80,width:260,height:32),
                  role:role,region:nil,action:"focus")
        }
        let editor = field(2,"AXTextArea"), search = field(3,"AXSearchField")
        var text = field(4,"AXTextField")
        func initial(_ items:[NavigationAX.Item]) -> AXUIElement? {
            GlobalNavigation.initialTarget([button]+items,pointer:button.center)?.node
        }
        #expect(initial([search,text,editor]) == editor.node)
        #expect(initial([search,text]) == text.node)
        #expect(initial([search]) == search.node)
        text.focusedInput = true
        #expect(initial([text,editor]) == text.node)
        #expect(initial([]) == button.node)
    }

    @Test func bottomBoundaryDoesNotUnlockUpwardScrolling() {
        var row = item(1,30,100)
        row.atBottom = true
        let above = item(2,30,10,pane:nil), below = item(3,30,160,pane:nil)
        #expect(GlobalNavigation.destination([row,above,below],from:row,direction:.up) == nil)
        #expect(GlobalNavigation.destination([row,above,below],from:row,direction:.down)?.node == below.node)
    }

    @Test func codexSidebarSectionsShareVisibleRowsOnly() {
        func row(_ id:Int32, _ x:CGFloat, _ y:CGFloat, _ pane:Int32) -> NavigationAX.Item {
            var r = NavigationAX.Item(node:AXUIElementCreateApplication(id),
                frame:CGRect(x:x,y:y,width:234,height:30),role:"AXButton",
                region:AXUIElementCreateApplication(pane),action:"AXPress")
            r.sidebarRow = true
            return r
        }
        let project = row(1,8,152,80), chat = row(2,8,72,81), older = row(3,8,41,81)
        var body = row(4,8,108,82)
        body.sidebarRow = false
        let other = row(5,260,110,83)
        let list = [older,other,body,project,chat]
        #expect(GlobalNavigation.destination(list,from:project,direction:.up)?.node == chat.node)
        #expect(GlobalNavigation.destination(list,from:chat,direction:.down)?.node == project.node)
        #expect(GlobalNavigation.destination([project,body,other],from:project,direction:.up) == nil)
    }

    @Test func codexThumbnailDoesNotMatchOrdinaryPopup() {
        let style = ["size-20","cursor-interaction","rounded-lg","border-strong"]
        #expect(NavigationAX.isChatThumbnail(role:"AXPopUpButton",classes:style))
        #expect(!NavigationAX.isChatThumbnail(role:"AXPopUpButton",classes:["cursor-interaction"]))
        #expect(!NavigationAX.isChatThumbnail(role:"AXTextArea",classes:style))
    }

    @Test func sidebarHeaderEntersFirstProjectWithoutInterceptingRows() {
        var header = item(1,50,100,pane:80)
        header.sidebarHeader = true
        var first = item(2,50,136,pane:81), second = item(3,50,167,pane:81)
        var chat = item(4,50,65,pane:82)
        first.sidebarRow = true
        second.sidebarRow = true
        chat.sidebarRow = true
        let list = [second,chat,header,first]
        #expect(GlobalNavigation.destination(list,from:header,direction:.down)?.node == first.node)
        #expect(GlobalNavigation.destination(list,from:first,direction:.up)?.node == chat.node)
    }

    @Test func clippedChatRowConnectsToPinnedAccountStrip() {
        func control(_ id:Int32, _ x:CGFloat, _ y:CGFloat, _ w:CGFloat, _ h:CGFloat, footer:Bool) -> NavigationAX.Item {
            var target = NavigationAX.Item(node:AXUIElementCreateApplication(id),
                frame:CGRect(x:x,y:y,width:w,height:h),role:"AXButton",
                region:AXUIElementCreateApplication(footer ? 81 : 80),action:"AXPress")
            target.sidebarRow = !footer
            target.sidebarFooter = footer
            return target
        }
        let prior = control(1,8,42,234,30,footer:false)
        let last = control(2,8,73,234,21,footer:false)
        let account = control(3,8,101,150,32,footer:true)
        let menu = control(4,165,99,37,36,footer:true)
        let list = [menu,prior,account,last]
        #expect(GlobalNavigation.destination(list,from:prior,direction:.down)?.node == last.node)
        #expect(GlobalNavigation.destination(list,from:last,direction:.down)?.node == account.node)
        #expect(GlobalNavigation.destination(list,from:last,direction:.left) == nil)
        #expect(GlobalNavigation.destination(list,from:account,direction:.right)?.node == menu.node)
        for button in [account,menu] {
            #expect(GlobalNavigation.destination(list,from:button,direction:.up)?.node == last.node)
        }
    }

    @Test func scrollingRampsAndStopsAfterRelease() {
        let speed = GlobalNavigation.scrollSpeed
        #expect(speed(0,nil) == 0)
        #expect(speed(0.04,nil) < speed(0.1,nil))
        #expect(speed(0.1,0) > 0)
        #expect(speed(0.24,0) == 0)
        #expect(speed(1.05,1) < speed(1,nil))
        #expect(speed(1.11,1) == 0)
    }

    @Test func hoverActionsAreDistinctFromOrdinaryButtonStyles() {
        #expect(NavigationAX.needsHover(["[@container_style(--actions-opacity:0)]:[content-visibility:hidden]"]))
        #expect(NavigationAX.needsHover(["opacity-0","group-hover:opacity-100"]))
        #expect(!NavigationAX.needsHover(["focus:outline-hidden","disabled:opacity-40","hover:bg-secondary"]))
    }

    @Test func dynamicSelectionMatchesIdentityBeforeDistance() {
        let old = item(1,120,180), moved = item(1,120,40), near = item(2,110,180)
        let other = item(3,120,180,pane:81)
        #expect(GlobalNavigation.nearest([near,moved,other],to:old)?.node == moved.node)
        #expect(GlobalNavigation.nearest([near,other],to:old)?.node == near.node)
        #expect(GlobalNavigation.nearest([other],to:old) == nil)
    }
    @Test func localAccessibilityUsesMainQueueOnlyForOwnWindows() {
        let worker = DispatchQueue(label: "EchoBox.navigation.test")
        let own = NavigationAX.scanQueue(for: getpid(), external: worker)
        let other = NavigationAX.scanQueue(for: getpid() + 1, external: worker)
        #expect(own.label == DispatchQueue.main.label)
        #expect(other === worker)
    }

    @Test func selectableWithoutReplacingPreset() {
        let options = ButtonAction.pickerActions(installedBundleIdentifiers:[],current:.disabled,
                                                experimentalContinuousRecordingEnabled:false)
        #expect(options.filter{$0 == .globalNavigation}.count == 1)
        #expect(ButtonAction.globalNavigation.isAppInternal)
        let nav = GlobalNavigation()
        #expect(!nav.claims("hid:1",.ok))
        #expect(!nav.handle("hid:1",.up,.press))
    }
}
