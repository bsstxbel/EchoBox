import AppKit
import Testing
@testable import RemoteMic

struct GlobalNavigationTests {
    private func item(_ id: Int32, _ x: CGFloat, _ y: CGFloat, pane: Int32? = 80) -> NavigationAX.Item {
        .init(node: AXUIElementCreateApplication(id),frame:CGRect(x:x,y:y,width:28,height:28),
              role:"AXButton",region:pane.map { AXUIElementCreateApplication($0) },action:"AXPress")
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

    @Test func topOfSidebarCanReachAlignedWindowControls() {
        var row = item(1,24,105)
        var lights = [item(2,2,0,pane:nil),item(3,22,0,pane:nil),item(4,42,0,pane:nil)]
        for index in lights.indices { lights[index].windowControl = true }
        #expect(GlobalNavigation.destination([row]+lights,from:row,direction:.up) == nil)
        row.atTop = true
        #expect(GlobalNavigation.destination([row]+lights,from:row,direction:.up)?.node == lights[1].node)
        let toggle = item(5,173,84,pane:nil)
        let distant = item(6,905,39,pane:nil)
        #expect(GlobalNavigation.destination([toggle,distant]+lights,from:toggle,direction:.up) == nil)
        #expect(GlobalNavigation.destination(lights,from:lights[1],direction:.right)?.node == lights[2].node)
    }

    @Test func bottomBoundaryDoesNotUnlockUpwardScrolling() {
        var row = item(1,30,100)
        row.atBottom = true
        let above = item(2,30,10,pane:nil), below = item(3,30,160,pane:nil)
        #expect(GlobalNavigation.destination([row,above,below],from:row,direction:.up) == nil)
        #expect(GlobalNavigation.destination([row,above,below],from:row,direction:.down)?.node == below.node)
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
