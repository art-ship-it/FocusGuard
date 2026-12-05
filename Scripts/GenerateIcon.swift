import AppKit
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: GenerateIcon.swift output.png\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
let canvasSize = 1024
let image = NSImage(size: NSSize(width: canvasSize, height: canvasSize))

image.lockFocus()
guard let context = NSGraphicsContext.current?.cgContext else {
    fputs("Unable to create icon drawing context.\n", stderr)
    exit(1)
}

let bounds = CGRect(x: 0, y: 0, width: canvasSize, height: canvasSize)
context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)

let background = NSBezierPath(roundedRect: bounds.insetBy(dx: 8, dy: 8), xRadius: 218, yRadius: 218)
let backgroundGradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.025, green: 0.19, blue: 0.125, alpha: 1),
    NSColor(calibratedRed: 0.012, green: 0.075, blue: 0.052, alpha: 1)
])!
backgroundGradient.draw(in: background, angle: 135)

let halo = NSBezierPath(ovalIn: CGRect(x: 120, y: 120, width: 784, height: 784))
NSColor(calibratedRed: 0.24, green: 0.72, blue: 0.45, alpha: 0.12).setStroke()
halo.lineWidth = 34
halo.stroke()

func shield(_ inset: CGFloat) -> NSBezierPath {
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 512, y: 842 - inset))
    path.line(to: NSPoint(x: 806 - inset, y: 735 - inset))
    path.line(to: NSPoint(x: 782 - inset, y: 438 + inset))
    path.line(to: NSPoint(x: 512, y: 246 + inset))
    path.line(to: NSPoint(x: 242 + inset, y: 438 + inset))
    path.line(to: NSPoint(x: 218 + inset, y: 735 - inset))
    path.close()
    return path
}

let outerShield = shield(0)
NSColor(calibratedRed: 0.97, green: 0.94, blue: 0.85, alpha: 1).setFill()
outerShield.fill()

let innerShield = NSBezierPath()
innerShield.move(to: NSPoint(x: 512, y: 778))
innerShield.line(to: NSPoint(x: 746, y: 692))
innerShield.line(to: NSPoint(x: 725, y: 462))
innerShield.line(to: NSPoint(x: 512, y: 310))
innerShield.line(to: NSPoint(x: 299, y: 462))
innerShield.line(to: NSPoint(x: 278, y: 692))
innerShield.close()
NSColor(calibratedRed: 0.025, green: 0.19, blue: 0.125, alpha: 1).setFill()
innerShield.fill()

let check = NSBezierPath()
check.move(to: NSPoint(x: 365, y: 535))
check.line(to: NSPoint(x: 474, y: 426))
check.line(to: NSPoint(x: 666, y: 620))
check.lineCapStyle = .round
check.lineJoinStyle = .round
check.lineWidth = 66
NSColor(calibratedRed: 0.97, green: 0.94, blue: 0.85, alpha: 1).setStroke()
check.stroke()

image.unlockFocus()

guard
    let tiff = image.tiffRepresentation,
    let bitmap = NSBitmapImageRep(data: tiff),
    let png = bitmap.representation(using: .png, properties: [:])
else {
    fputs("Unable to encode app icon as PNG.\n", stderr)
    exit(1)
}

do {
    try png.write(to: outputURL, options: .atomic)
} catch {
    fputs("Unable to write app icon: \(error)\n", stderr)
    exit(1)
}
