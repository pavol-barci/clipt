import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let strokes: [[CGPoint]] = [
    [CGPoint(x: 18, y: 27), CGPoint(x: 18, y: 18), CGPoint(x: 27, y: 18)],
    [CGPoint(x: 37, y: 18), CGPoint(x: 46, y: 18), CGPoint(x: 46, y: 27)],
    [CGPoint(x: 46, y: 37), CGPoint(x: 46, y: 46), CGPoint(x: 37, y: 46)],
    [CGPoint(x: 27, y: 46), CGPoint(x: 18, y: 46), CGPoint(x: 18, y: 37)],
]

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xff) / 255,
        green: CGFloat((hex >> 8) & 0xff) / 255,
        blue: CGFloat(hex & 0xff) / 255,
        alpha: alpha
    )
}

func drawIcon(pixels: Int) -> CGImage? {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let context = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    let side = CGFloat(pixels)
    let body = CGRect(x: 0, y: 0, width: side, height: side).insetBy(dx: side * 0.1, dy: side * 0.1)
    let radius = body.width * 0.2237
    let shape = CGPath(roundedRect: body, cornerWidth: radius, cornerHeight: radius, transform: nil)

    context.saveGState()
    context.addPath(shape)
    context.clip()
    let gradient = CGGradient(colorsSpace: space, colors: [color(0xffb36b), color(0xe2577c), color(0x5b3fa8)] as CFArray, locations: [0, 0.5, 1])!
    context.drawLinearGradient(gradient, start: CGPoint(x: body.minX, y: body.maxY), end: CGPoint(x: body.maxX, y: body.minY), options: [])
    context.restoreGState()

    let edge = max(0.5, body.width * 0.005)
    context.addPath(CGPath(roundedRect: body.insetBy(dx: edge / 2, dy: edge / 2), cornerWidth: radius - edge / 2, cornerHeight: radius - edge / 2, transform: nil))
    context.setStrokeColor(color(0xffffff, 0.35))
    context.setLineWidth(edge)
    context.strokePath()

    let unit = body.width / 64
    let path = CGMutablePath()
    for stroke in strokes {
        path.addLines(between: stroke.map { CGPoint(x: body.minX + $0.x * unit, y: body.maxY - $0.y * unit) })
    }
    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -side * 0.005), blur: side * 0.02, color: color(0x000000, 0.25))
    context.addPath(path)
    context.setStrokeColor(color(0xffffff))
    context.setLineWidth(4.5 * unit)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.strokePath()
    context.restoreGState()
    return context.makeImage()
}

func writePNG(_ image: CGImage, to url: URL) -> Bool {
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else { return false }
    CGImageDestinationAddImage(destination, image, nil)
    return CGImageDestinationFinalize(destination)
}

guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data("usage: make-icon.swift <out.iconset>\n".utf8))
    exit(2)
}
let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(points)x\(points).png" : "icon_\(points)x\(points)@2x.png"
        guard let image = drawIcon(pixels: points * scale), writePNG(image, to: folder.appendingPathComponent(name)) else {
            FileHandle.standardError.write(Data("failed to write \(name)\n".utf8))
            exit(1)
        }
    }
}
print("Wrote \(folder.path)")
