import SwiftUI

struct NavigationGuideButton: View {
    let english: Bool
    @State private var presented = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let title = english ? "Global navigation controls" : "全局导航按键图解"
        Button { presented.toggle() } label: {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(Text(title))
        .popover(isPresented: $presented) {
            NavigationGuide(english: english).picture(scheme)
        }
    }
}

struct NavigationGuide: View {
    let english: Bool
    private func t(_ zh: String, _ en: String) -> String { english ? en : zh }

    @MainActor @ViewBuilder
    func picture(_ scheme: ColorScheme) -> some View {
        let renderer = ImageRenderer(content: self.environment(\.colorScheme, scheme))
        let _ = { renderer.scale = 2 }()
        if let image = renderer.nsImage {
            Image(nsImage: image)
                .accessibilityLabel(Text(t(
                    "方向键移动选框或指针。按确认键打开或点击，长按进入自由指针。返回键返回上层、恢复框选或退出。音量加向上滚动，音量减向下滚动，长按连续滚动。",
                    "Arrows move the selection or pointer. Press OK to activate, hold for pointer mode. Back returns a level, restores selection or exits. Volume up and down scroll. Hold to keep scrolling.")))
        } else { self }
    }

    private func note(_ title: String, _ first: String, _ second: String, left: Bool) -> some View {
        VStack(alignment: left ? .trailing : .leading, spacing: 5) {
            Text(title).font(.system(size: 16, weight: .semibold))
            Group { Text(first); Text(second) }
                .font(.system(size: 13)).foregroundStyle(.secondary)
        }
        .lineLimit(1).minimumScaleFactor(0.85)
        .frame(width: 176, alignment: left ? .trailing : .leading)
    }

    var body: some View {
        ZStack {
            Text(t("全局导航", "Global Navigation"))
                .font(.system(size: 21, weight: .semibold)).position(x: 290, y: 29)
            Circle().stroke(.primary.opacity(0.7), lineWidth: 2)
                .frame(width: 122, height: 122).position(x: 290, y: 133)
            ForEach(0..<4) { n in
                Image(systemName: "chevron.up").font(.system(size: 13, weight: .bold))
                    .offset(y: -46).rotationEffect(.degrees(Double(n)*90))
                    .position(x: 290, y: 133)
            }
            Text("OK").font(.system(size: 17, weight: .semibold))
                .frame(width: 63, height: 63)
                .background(.blue.opacity(0.09), in: Circle())
                .overlay(Circle().stroke(.blue, lineWidth: 2)).position(x: 290, y: 133)
            Image(systemName: "chevron.left").font(.system(size: 17, weight: .medium))
                .frame(width: 47, height: 47)
                .overlay(Circle().stroke(.primary.opacity(0.7), lineWidth: 2))
                .position(x: 256, y: 243)
            VStack(spacing: 0) {
                Image(systemName: "plus").frame(height: 45)
                Divider().frame(width: 29)
                Image(systemName: "minus").frame(height: 45)
            }
            .font(.system(size: 16, weight: .medium)).frame(width: 46)
            .overlay(Capsule().stroke(.primary.opacity(0.7), lineWidth: 2))
            .position(x: 324, y: 265)
            Group {
                Path { p in
                    p.move(to: CGPoint(x: 208,y: 104)); p.addLine(to: CGPoint(x: 236,y: 104))
                    p.move(to: CGPoint(x: 372,y: 114)); p.addLine(to: CGPoint(x: 316,y: 114))
                    p.move(to: CGPoint(x: 208,y: 243)); p.addLine(to: CGPoint(x: 232,y: 243))
                    p.move(to: CGPoint(x: 372,y: 265)); p.addLine(to: CGPoint(x: 347,y: 265))
                }.stroke(.blue, lineWidth: 1.5)
                ForEach([236,316,232,347], id: \.self) { x in
                    Circle().fill(.blue).frame(width: 6,height: 6)
                        .position(x: CGFloat(x), y: x == 236 ? 104 : x == 316 ? 114 : x == 232 ? 243 : 265)
                }
            }
            note(t("方向键","Directions"),t("上下左右移动选框","Move the selection"),
                 t("指针模式下移动光标","Steer the free pointer"),left:true).position(x:109,y:117)
            note(t("确认键","OK"),t("短按打开或点击","Press to open or click"),
                 t("长按进入自由指针","Hold for pointer mode"),left:false).position(x:471,y:146)
            note(t("返回键","Back"),t("逐层返回，顶层退出","Go back or exit at the top"),
                 t("自由指针下恢复框选","Leave pointer mode"),left:true).position(x:109,y:256)
            note(t("音量键","Volume"),t("＋ 向上滚动　− 向下滚动","+ Scroll up   − Scroll down"),
                 t("长按连续滚动","Hold to keep scrolling"),left:false).position(x:471,y:265)
            Divider().frame(width: 532).position(x:290,y:330)
            Text(t("滚动选框或指针所在的区域。退出全局导航后，音量键恢复原绑定。",
                   "Scroll where the selection or pointer is. Exit to restore volume key bindings."))
                .font(.system(size: 12)).foregroundStyle(.secondary).position(x:290,y:353)
        }
        .frame(width:580,height:378)
    }
}
