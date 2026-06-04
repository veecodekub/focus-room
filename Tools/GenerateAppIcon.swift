import AppKit

let rootURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let resourcesURL = rootURL.appendingPathComponent("Resources")
let iconsetURL = resourcesURL.appendingPathComponent("AppIcon.iconset")
let iconURL = resourcesURL.appendingPathComponent("AppIcon.icns")

try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let iconFiles: [(String, CGFloat)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, side) in iconFiles {
    let image = NSImage(size: CGSize(width: side, height: side))
    image.lockFocus()
    drawIcon(side: side)
    image.unlockFocus()

    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let png = bitmap.representation(using: .png, properties: [:])
    else {
        fatalError("Could not render \(name)")
    }

    try png.write(to: iconsetURL.appendingPathComponent(name))
}

let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", iconsetURL.path, "-o", iconURL.path]
try process.run()
process.waitUntilExit()

guard process.terminationStatus == 0 else {
    fatalError("iconutil failed")
}

func drawIcon(side: CGFloat) {
    let rect = CGRect(x: 0, y: 0, width: side, height: side)
    let scale = side / 1024
    let radius = 230 * scale

    let bg = NSBezierPath(roundedRect: rect.insetBy(dx: 42 * scale, dy: 42 * scale), xRadius: radius, yRadius: radius)
    NSGradient(colors: [
        NSColor(calibratedRed: 0.06, green: 0.08, blue: 0.10, alpha: 1),
        NSColor(calibratedRed: 0.13, green: 0.18, blue: 0.22, alpha: 1)
    ])!.draw(in: bg, angle: -35)

    NSColor.white.withAlphaComponent(0.10).setStroke()
    bg.lineWidth = 8 * scale
    bg.stroke()

    let center = CGPoint(x: side / 2, y: side / 2)
    drawLoop(center: center, side: side, scale: scale)

    NSColor(calibratedRed: 0.08, green: 0.55, blue: 1.0, alpha: 1).setFill()
    NSBezierPath(ovalIn: CGRect(x: center.x - 44 * scale, y: center.y - 44 * scale, width: 88 * scale, height: 88 * scale)).fill()
}

func drawLoop(center: CGPoint, side: CGFloat, scale: CGFloat) {
    let lineWidth = 70 * scale
    let loopSize = 520 * scale
    let colors = [
        NSColor(calibratedRed: 0.88, green: 0.96, blue: 1.0, alpha: 0.94),
        NSColor(calibratedRed: 0.25, green: 0.73, blue: 1.0, alpha: 0.92)
    ]

    for index in 0..<3 {
        let angle = CGFloat(index) * 120
        let path = NSBezierPath(roundedRect: CGRect(
            x: center.x - loopSize / 2,
            y: center.y - loopSize / 5,
            width: loopSize,
            height: loopSize * 0.40
        ), xRadius: loopSize * 0.20, yRadius: loopSize * 0.20)

        var transform = AffineTransform()
        transform.translate(x: center.x, y: center.y)
        transform.rotate(byDegrees: angle)
        transform.translate(x: -center.x, y: -center.y)
        path.transform(using: transform)

        colors[index % colors.count].setStroke()
        path.lineWidth = lineWidth
        path.lineCapStyle = .round
        path.stroke()
    }

    NSColor.black.withAlphaComponent(0.20).setStroke()
    let inner = NSBezierPath(ovalIn: CGRect(x: center.x - 190 * scale, y: center.y - 190 * scale, width: 380 * scale, height: 380 * scale))
    inner.lineWidth = 18 * scale
    inner.stroke()
}
