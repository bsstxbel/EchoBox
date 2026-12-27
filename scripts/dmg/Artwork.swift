// Finder adds the live icons and file names over this canvas.
import AppKit

let size = NSSize(width: 760, height: 456)
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)

func color(_ rgb: Int, _ opacity: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: opacity)
}

func gradient(_ colors: [NSColor]) -> CGGradient {
    CGGradient(colorsSpace: srgb, colors: colors.map(\.cgColor) as CFArray, locations: nil)!
}

func label(_ string: String, _ font: NSFont, _ ink: Int, x: CGFloat, y: CGFloat) {
    let text = NSAttributedString(string: string, attributes: [.font: font, .foregroundColor: color(ink)])
    let bounds = text.size()
    text.draw(at: NSPoint(x: (x - bounds.width / 2).rounded(), y: (y - bounds.height / 2).rounded()))
}

func spectrum(_ c: CGContext, mirrored: Bool) {
    c.saveGState()
    if mirrored {
        c.translateBy(x: size.width, y: 16)
        c.scaleBy(x: -1, y: 1)
    }
    let tones = mirrored ? [0xffa426, 0xff8868, 0xe75aa2] : [0x10bcfb, 0x7585fd, 0xad67f6]
    for i in 0...38 {
        let t = CGFloat(i) / 38
        let p = CGMutablePath()
        p.move(to: CGPoint(x: -10, y: 290 + 105 * t))
        p.addCurve(to: CGPoint(x: 190, y: 402 + 12 * t),
                   control1: CGPoint(x: 75, y: 299 + 176 * t),
                   control2: CGPoint(x: 88, y: 454 - 77 * t))
        p.addCurve(to: CGPoint(x: 401, y: 492 + 80 * t),
                   control1: CGPoint(x: 305, y: 347 + 110 * t),
                   control2: CGPoint(x: 329, y: 473 + 35 * t))
        c.setLineWidth(i % 6 == 0 ? 1.15 : 0.65)
        c.addPath(p)
        c.replacePathWithStrokedPath()
        c.saveGState()
        c.clip()
        c.drawLinearGradient(gradient([color(tones[0], 0.42), color(tones[1], 0.24), color(tones[2], 0)]),
                             start: .zero, end: CGPoint(x: 340, y: 0), options: [.drawsBeforeStartLocation])
        c.restoreGState()
    }
    c.restoreGState()
}

func artwork(_ c: CGContext) {
    c.setFillColor(color(0xf9faff).cgColor)
    c.fill(CGRect(origin: .zero, size: size))
    func glow(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ rgb: Int, _ opacity: CGFloat) {
        let center = CGPoint(x: x, y: y)
        c.drawRadialGradient(gradient([color(rgb, opacity), color(rgb, 0)]),
                             startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
    }
    glow(42, 18, 365, 0xabdffe, 0.67)
    glow(707, -41, 350, 0xffcfbc, 0.62)
    glow(260, -118, 338, 0xd9c7ff, 0.73)
    glow(12, 426, 285, 0x83d7ff, 0.65)
    glow(179, 506, 228, 0xb1afff, 0.72)
    glow(760, 390, 290, 0xffcf85, 0.65)
    glow(548, 552, 307, 0xffacb2, 0.59)
    glow(380, 287, 232, 0xffffff, 0.96)
    spectrum(c, mirrored: false)
    spectrum(c, mirrored: true)

    let hues = [0x16b0f6, 0xa166f2, 0xf45583, 0xff854b, 0xffb412]
    let heights: [CGFloat] = [13, 27, 39, 25, 15]
    for (i, height) in heights.enumerated() {
        let frame = CGRect(x: 260 + CGFloat(i) * 7, y: 72 - height / 2, width: 8.5, height: height)
        c.addPath(CGPath(roundedRect: frame, cornerWidth: 4.25, cornerHeight: 4.25, transform: nil))
        c.setFillColor(color(hues[i], 0.87).cgColor)
        c.fillPath()
    }
    label("EchoBox", .systemFont(ofSize: 33, weight: .bold), 0x1b233b, x: 373, y: 70)
    label("回声盒", .systemFont(ofSize: 19, weight: .semibold), 0x515971, x: 477, y: 72)

    // This arrow shares the y-coordinate of both Iloc records.
    let arrow = CGMutablePath()
    for (i, h) in [6, 11, 18, 26, 15, 9].enumerated() {
        let r = CGRect(x: 317 + CGFloat(i) * 8, y: 207 - CGFloat(h) / 2, width: 4.5, height: CGFloat(h))
        arrow.addRoundedRect(in: r, cornerWidth: 2.25, cornerHeight: 2.25)
    }
    let shaft = CGMutablePath()
    shaft.move(to: CGPoint(x: 370, y: 207))
    shaft.addLine(to: CGPoint(x: 439, y: 207))
    shaft.move(to: CGPoint(x: 423, y: 191))
    shaft.addLine(to: CGPoint(x: 439, y: 207))
    shaft.addLine(to: CGPoint(x: 423, y: 223))
    c.saveGState()
    c.addPath(arrow)
    c.addPath(shaft.copy(strokingWithWidth: 5.8, lineCap: .round, lineJoin: .round, miterLimit: 1))
    c.clip(using: .winding)
    c.drawLinearGradient(gradient([color(0x37aef9, 0.6), color(0x8162ee), color(0xff6473), color(0xf48236)]),
                         start: CGPoint(x: 317, y: 0), end: CGPoint(x: 444, y: 0), options: [])
    c.restoreGState()
    label("将「回声盒」拖到「应用程序」", .systemFont(ofSize: 19, weight: .semibold),
          0x1b2540, x: size.width / 2, y: 354)
    label("Drag EchoBox to Applications", .systemFont(ofSize: 16, weight: .medium),
          0x49536a, x: size.width / 2, y: 383)
}

for scale in [1, 2] {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width) * scale,
                               pixelsHigh: Int(size.height) * scale, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    let graphics = NSGraphicsContext(bitmapImageRep: rep)!
    let c = graphics.cgContext
    NSGraphicsContext.saveGraphicsState()
    c.translateBy(x: 0, y: size.height * CGFloat(scale))
    c.scaleBy(x: CGFloat(scale), y: -CGFloat(scale))
    NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: true)
    artwork(c)
    NSGraphicsContext.restoreGraphicsState()
    rep.size = size
    let tiff = rep.tiffRepresentation(using: .lzw, factor: 1)!
    try tiff.write(to: output.appendingPathComponent("canvas-\(scale)x.tiff"))
}
