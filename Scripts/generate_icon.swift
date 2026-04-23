// Generates PaperToss/Assets.xcassets/AppIcon.appiconset/icon_1024.png
// Run once: swift Scripts/generate_icon.swift
// Uses CoreGraphics (available on macOS CLI), no UIKit.

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size: CGFloat = 1024
let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(
    data: nil,
    width: Int(size),
    height: Int(size),
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else { exit(1) }

// Background — warm office tan with vertical gradient.
let topColor = CGColor(red: 0.92, green: 0.86, blue: 0.72, alpha: 1.0)
let bottomColor = CGColor(red: 0.75, green: 0.67, blue: 0.52, alpha: 1.0)
let gradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [topColor, bottomColor] as CFArray,
    locations: [0, 1]
)!
ctx.drawLinearGradient(
    gradient,
    start: CGPoint(x: 0, y: size),
    end: CGPoint(x: 0, y: 0),
    options: []
)

// Trash can — centered trapezoid.
let canTopWidth: CGFloat = 460
let canBottomWidth: CGFloat = 360
let canHeight: CGFloat = 480
let canCenterX = size / 2
let canBottomY: CGFloat = 140
let canTopY = canBottomY + canHeight

let canPath = CGMutablePath()
canPath.move(to: CGPoint(x: canCenterX - canTopWidth / 2, y: canTopY))
canPath.addLine(to: CGPoint(x: canCenterX + canTopWidth / 2, y: canTopY))
canPath.addLine(to: CGPoint(x: canCenterX + canBottomWidth / 2, y: canBottomY))
canPath.addLine(to: CGPoint(x: canCenterX - canBottomWidth / 2, y: canBottomY))
canPath.closeSubpath()

ctx.setFillColor(CGColor(red: 0.30, green: 0.30, blue: 0.33, alpha: 1.0))
ctx.addPath(canPath)
ctx.fillPath()

// Rim on top — ellipse.
let rimRect = CGRect(
    x: canCenterX - canTopWidth / 2,
    y: canTopY - 30,
    width: canTopWidth,
    height: 60
)
ctx.setFillColor(CGColor(red: 0.20, green: 0.20, blue: 0.22, alpha: 1.0))
ctx.fillEllipse(in: rimRect)

let innerRimRect = rimRect.insetBy(dx: 18, dy: 14)
ctx.setFillColor(CGColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 1.0))
ctx.fillEllipse(in: innerRimRect)

// Paper ball — white circle with crinkle lines above the can.
let ballRadius: CGFloat = 110
let ballCenter = CGPoint(x: size / 2, y: size - 270)
ctx.setFillColor(CGColor(red: 0.98, green: 0.98, blue: 0.96, alpha: 1.0))
ctx.setStrokeColor(CGColor(red: 0.70, green: 0.70, blue: 0.68, alpha: 1.0))
ctx.setLineWidth(4)
ctx.addEllipse(in: CGRect(
    x: ballCenter.x - ballRadius,
    y: ballCenter.y - ballRadius,
    width: ballRadius * 2,
    height: ballRadius * 2
))
ctx.drawPath(using: .fillStroke)

// A few crinkle lines for character.
ctx.setStrokeColor(CGColor(red: 0.75, green: 0.75, blue: 0.72, alpha: 0.8))
ctx.setLineWidth(3)
for (start, end) in [
    (CGPoint(x: ballCenter.x - 50, y: ballCenter.y + 40), CGPoint(x: ballCenter.x + 30, y: ballCenter.y + 20)),
    (CGPoint(x: ballCenter.x - 40, y: ballCenter.y - 30), CGPoint(x: ballCenter.x + 50, y: ballCenter.y - 50)),
    (CGPoint(x: ballCenter.x + 10, y: ballCenter.y + 50), CGPoint(x: ballCenter.x + 40, y: ballCenter.y - 10)),
] {
    ctx.move(to: start)
    ctx.addLine(to: end)
    ctx.strokePath()
}

// Write PNG.
let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    .appendingPathComponent("PaperToss/Assets.xcassets/AppIcon.appiconset/icon_1024.png")
guard let image = ctx.makeImage() else { exit(1) }
guard let dest = CGImageDestinationCreateWithURL(
    url as CFURL,
    UTType.png.identifier as CFString,
    1,
    nil
) else { exit(1) }
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { exit(1) }

print("Wrote \(url.path)")
