#!/usr/bin/env -S xcrun swift -framework AppKit -framework CoreGraphics -framework Foundation
import AppKit
import CoreGraphics
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assetRoot = root.appendingPathComponent("Resources/Assets.xcassets")
let officialRoot = root.appendingPathComponent("Resources/Official")
let scenicRoot = root.appendingPathComponent("Resources/Scenic")
let fileManager = FileManager.default

if fileManager.fileExists(atPath: assetRoot.path) {
    try fileManager.removeItem(at: assetRoot)
}

func ensureDirectory(_ url: URL) throws {
    try fileManager.createDirectory(at: url, withIntermediateDirectories: true)
}

func writeText(_ text: String, to url: URL) throws {
    try text.data(using: .utf8)!.write(to: url)
}

func writePNG(_ image: NSImage, to url: URL) throws {
    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let data = bitmap.representation(using: .png, properties: [:])
    else {
        throw NSError(domain: "AssetGeneration", code: 1)
    }
    try data.write(to: url)
}

func writeJPEG(_ image: NSImage, to url: URL, compression: CGFloat = 0.84) throws {
    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let data = bitmap.representation(using: .jpeg, properties: [.compressionFactor: compression])
    else {
        throw NSError(domain: "AssetGeneration", code: 2)
    }
    try data.write(to: url)
}

func resized(_ image: NSImage, maxPixel: Int) -> NSImage {
    guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        return image
    }

    let sourceWidth = cgImage.width
    let sourceHeight = cgImage.height
    let largestSide = max(sourceWidth, sourceHeight)
    guard largestSide > maxPixel else {
        return image
    }

    let scale = CGFloat(maxPixel) / CGFloat(largestSide)
    let targetWidth = max(1, Int((CGFloat(sourceWidth) * scale).rounded()))
    let targetHeight = max(1, Int((CGFloat(sourceHeight) * scale).rounded()))
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: targetWidth,
        pixelsHigh: targetHeight,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        return image
    }

    bitmap.size = NSSize(width: targetWidth, height: targetHeight)
    let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphicsContext
    graphicsContext.cgContext.interpolationQuality = .high
    graphicsContext.cgContext.draw(cgImage, in: CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
    NSGraphicsContext.restoreGraphicsState()

    let output = NSImage(size: NSSize(width: targetWidth, height: targetHeight))
    output.addRepresentation(bitmap)
    return output
}

func makeImage(width: Int, height: Int, draw: (CGContext, CGSize) -> Void) -> NSImage {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: width,
        pixelsHigh: height,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        return NSImage(size: NSSize(width: width, height: height))
    }
    bitmap.size = NSSize(width: width, height: height)
    let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphicsContext
    let context = graphicsContext.cgContext
    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)
    draw(context, CGSize(width: width, height: height))
    NSGraphicsContext.restoreGraphicsState()
    let image = NSImage(size: NSSize(width: width, height: height))
    image.addRepresentation(bitmap)
    return image
}

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(red: red, green: green, blue: blue, alpha: alpha)
}

func fillLinearGradient(_ context: CGContext, rect: CGRect, colors: [CGColor], start: CGPoint, end: CGPoint) {
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil)!
    context.drawLinearGradient(gradient, start: start, end: end, options: [])
}

func starPath(center: CGPoint, outer: CGFloat, inner: CGFloat, rotation: CGFloat = -.pi / 2) -> CGPath {
    let path = CGMutablePath()
    for i in 0..<10 {
        let radius = i % 2 == 0 ? outer : inner
        let angle = rotation + CGFloat(i) * .pi / 5
        let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
        if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
    }
    path.closeSubpath()
    return path
}

func drawMountains(_ context: CGContext, size: CGSize, palette: [CGColor]) {
    for index in 0..<4 {
        let baseY = size.height * (0.72 + CGFloat(index) * 0.04)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -40, y: baseY))
        let steps = 7
        for step in 0...steps {
            let x = CGFloat(step) / CGFloat(steps) * (size.width + 80) - 40
            let peak = sin(CGFloat(step + index) * 1.8) * 80
            let y = baseY - 150 - peak - CGFloat(index) * 30
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: size.width + 40, y: size.height + 40))
        path.addLine(to: CGPoint(x: -40, y: size.height + 40))
        path.closeSubpath()
        context.setFillColor(palette[index % palette.count].copy(alpha: 0.24 + CGFloat(index) * 0.08)!)
        context.addPath(path)
        context.fillPath()
    }
}

func drawRays(_ context: CGContext, size: CGSize, accent: CGColor) {
    context.saveGState()
    context.translateBy(x: size.width * 0.74, y: size.height * 0.22)
    for index in 0..<18 {
        context.saveGState()
        context.rotate(by: CGFloat(index) * .pi / 9)
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: size.width * 0.72, y: -9))
        path.addLine(to: CGPoint(x: size.width * 0.72, y: 9))
        path.closeSubpath()
        context.setFillColor(accent.copy(alpha: 0.035)!)
        context.addPath(path)
        context.fillPath()
        context.restoreGState()
    }
    context.restoreGState()
}

enum BackgroundKind {
    case flagScenery
    case emblemLandmark
}

struct SymbolSpec {
    let key: String
    let backgroundKind: BackgroundKind
    let sceneOffset: Int
}

struct BackgroundScene {
    let key: String
    let kind: BackgroundKind
}

let flagScenes = [
    BackgroundScene(key: "taishan_sunrise", kind: .flagScenery),
    BackgroundScene(key: "huangshan_clouds", kind: .flagScenery),
    BackgroundScene(key: "guilin_river", kind: .flagScenery),
    BackgroundScene(key: "yangtze_gorge", kind: .flagScenery),
    BackgroundScene(key: "snow_mountain_lake", kind: .flagScenery),
    BackgroundScene(key: "zhangjiajie_forest", kind: .flagScenery),
    BackgroundScene(key: "mount_emei", kind: .flagScenery),
    BackgroundScene(key: "mount_hua", kind: .flagScenery),
    BackgroundScene(key: "wuyi_mist", kind: .flagScenery),
    BackgroundScene(key: "west_lake", kind: .flagScenery)
]

let landmarkScenes = [
    BackgroundScene(key: "tiananmen", kind: .emblemLandmark),
    BackgroundScene(key: "temple_of_heaven", kind: .emblemLandmark),
    BackgroundScene(key: "forbidden_city_roof", kind: .emblemLandmark),
    BackgroundScene(key: "great_wall", kind: .emblemLandmark),
    BackgroundScene(key: "summer_palace_bridge", kind: .emblemLandmark),
    BackgroundScene(key: "potala_palace", kind: .emblemLandmark),
    BackgroundScene(key: "leshan_buddha", kind: .emblemLandmark),
    BackgroundScene(key: "mogao_caves", kind: .emblemLandmark),
    BackgroundScene(key: "terracotta_army", kind: .emblemLandmark),
    BackgroundScene(key: "chengde_resort", kind: .emblemLandmark)
]

func scene(for symbol: SymbolSpec, styleIndex: Int) -> BackgroundScene {
    switch symbol.backgroundKind {
    case .flagScenery:
        flagScenes[(styleIndex + symbol.sceneOffset) % flagScenes.count]
    case .emblemLandmark:
        landmarkScenes[(styleIndex + symbol.sceneOffset) % landmarkScenes.count]
    }
}

func scenicImageURL(for scene: BackgroundScene) -> URL? {
    for fileExtension in ["jpg", "jpeg", "png"] {
        let url = scenicRoot.appendingPathComponent("\(scene.key).\(fileExtension)")
        if fileManager.fileExists(atPath: url.path) {
            return url
        }
    }

    return nil
}

func drawScenicPhoto(_ context: CGContext, image: NSImage, size: CGSize, palette: Palette) {
    guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        return
    }

    let sourceSize = CGSize(width: cgImage.width, height: cgImage.height)
    let targetAspect = size.width / size.height
    let sourceAspect = sourceSize.width / sourceSize.height
    let cropRect: CGRect

    if sourceAspect > targetAspect {
        let width = sourceSize.height * targetAspect
        cropRect = CGRect(x: (sourceSize.width - width) / 2, y: 0, width: width, height: sourceSize.height)
    } else {
        let height = sourceSize.width / targetAspect
        cropRect = CGRect(x: 0, y: (sourceSize.height - height) / 2, width: sourceSize.width, height: height)
    }

    if let cropped = cgImage.cropping(to: cropRect.integral) {
        context.draw(cropped, in: CGRect(origin: .zero, size: size))
    } else {
        context.draw(cgImage, in: CGRect(origin: .zero, size: size))
    }

    fillLinearGradient(
        context,
        rect: CGRect(origin: .zero, size: size),
        colors: [
            palette.top.copy(alpha: 0.30)!,
            color(0, 0, 0, 0.14),
            palette.bottom.copy(alpha: 0.32)!
        ],
        start: .zero,
        end: CGPoint(x: size.width, y: size.height)
    )
}

func drawSun(_ context: CGContext, size: CGSize, center: CGPoint, radius: CGFloat, color sunColor: CGColor) {
    context.setFillColor(sunColor.copy(alpha: 0.90)!)
    context.fillEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    context.setFillColor(sunColor.copy(alpha: 0.16)!)
    context.fillEllipse(in: CGRect(x: center.x - radius * 2.3, y: center.y - radius * 2.3, width: radius * 4.6, height: radius * 4.6))
}

func drawCloudBand(_ context: CGContext, size: CGSize, y: CGFloat, alpha: CGFloat) {
    context.setFillColor(color(1, 1, 1, alpha))
    for index in 0..<9 {
        let x = size.width * (-0.08 + CGFloat(index) * 0.14)
        let width = size.width * (0.22 + CGFloat(index % 3) * 0.03)
        let height = size.height * 0.10
        context.fillEllipse(in: CGRect(x: x, y: y + CGFloat(index % 2) * 12, width: width, height: height))
    }
}

func drawRiver(_ context: CGContext, size: CGSize, fromY: CGFloat, toY: CGFloat, color riverColor: CGColor) {
    let river = CGMutablePath()
    river.move(to: CGPoint(x: size.width * 0.16, y: fromY))
    river.addCurve(
        to: CGPoint(x: size.width * 0.86, y: toY),
        control1: CGPoint(x: size.width * 0.30, y: size.height * 0.40),
        control2: CGPoint(x: size.width * 0.58, y: size.height * 0.90)
    )
    context.setStrokeColor(riverColor.copy(alpha: 0.40)!)
    context.setLineWidth(size.height * 0.10)
    context.addPath(river)
    context.strokePath()
    context.setStrokeColor(color(1, 1, 1, 0.20))
    context.setLineWidth(size.height * 0.025)
    context.addPath(river)
    context.strokePath()
}

func drawFlagSceneFallback(_ context: CGContext, size: CGSize, palette: Palette, scene: BackgroundScene) {
    let rect = CGRect(origin: .zero, size: size)
    fillLinearGradient(context, rect: rect, colors: [palette.top, palette.bottom], start: .zero, end: CGPoint(x: size.width, y: size.height))

    switch scene.key {
    case "taishan_sunrise":
        drawRays(context, size: size, accent: palette.accent)
        drawSun(context, size: size, center: CGPoint(x: size.width * 0.74, y: size.height * 0.28), radius: size.height * 0.13, color: palette.accent)
        drawMountains(context, size: size, palette: palette.mountain)
        drawCloudBand(context, size: size, y: size.height * 0.62, alpha: 0.12)
    case "huangshan_clouds":
        drawMountains(context, size: size, palette: [color(0.05, 0.24, 0.23), color(0.18, 0.42, 0.36), palette.accent])
        drawCloudBand(context, size: size, y: size.height * 0.50, alpha: 0.24)
        drawCloudBand(context, size: size, y: size.height * 0.64, alpha: 0.16)
        drawSun(context, size: size, center: CGPoint(x: size.width * 0.76, y: size.height * 0.24), radius: size.height * 0.08, color: palette.accent)
    case "guilin_river":
        for index in 0..<7 {
            let x = CGFloat(index) * size.width / 6
            let peakHeight = size.height * (0.24 + CGFloat(index % 3) * 0.08)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: x - size.width * 0.18, y: size.height * 0.78))
            path.addQuadCurve(to: CGPoint(x: x + size.width * 0.18, y: size.height * 0.78), control: CGPoint(x: x, y: size.height * 0.78 - peakHeight))
            path.addLine(to: CGPoint(x: x + size.width * 0.20, y: size.height + 20))
            path.addLine(to: CGPoint(x: x - size.width * 0.20, y: size.height + 20))
            path.closeSubpath()
            context.setFillColor(palette.mountain[index % palette.mountain.count].copy(alpha: 0.30)!)
            context.addPath(path)
            context.fillPath()
        }
        drawRiver(context, size: size, fromY: size.height * 0.74, toY: size.height * 0.52, color: color(0.60, 0.86, 0.82))
    case "yangtze_gorge":
        drawMountains(context, size: size, palette: [color(0.22, 0.12, 0.09), color(0.48, 0.24, 0.14), palette.accent])
        context.setFillColor(color(0.02, 0.16, 0.20, 0.34))
        context.fill(CGRect(x: 0, y: size.height * 0.62, width: size.width, height: size.height * 0.42))
        drawRiver(context, size: size, fromY: size.height * 0.80, toY: size.height * 0.54, color: color(0.42, 0.68, 0.78))
    case "snow_mountain_lake":
        fillLinearGradient(context, rect: rect, colors: [color(0.12, 0.36, 0.58), color(0.04, 0.11, 0.20)], start: .zero, end: CGPoint(x: size.width, y: size.height))
        drawMountains(context, size: size, palette: [color(0.16, 0.34, 0.46), color(0.50, 0.66, 0.76), color(0.92, 0.96, 1.0)])
        context.setFillColor(color(0.70, 0.88, 1.0, 0.24))
        context.fill(CGRect(x: 0, y: size.height * 0.70, width: size.width, height: size.height * 0.30))
        drawCloudBand(context, size: size, y: size.height * 0.46, alpha: 0.16)
    default:
        drawMountains(context, size: size, palette: palette.mountain)
        drawRiver(context, size: size, fromY: size.height * 0.72, toY: size.height * 0.48, color: palette.accent)
    }
}

func drawRoof(_ context: CGContext, rect: CGRect, roofColor: CGColor, trimColor: CGColor) {
    let roof = CGMutablePath()
    roof.move(to: CGPoint(x: rect.minX, y: rect.midY))
    roof.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
    roof.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
    roof.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.midY), control: CGPoint(x: rect.midX, y: rect.maxY))
    roof.closeSubpath()
    context.setFillColor(roofColor)
    context.addPath(roof)
    context.fillPath()
    context.setStrokeColor(trimColor)
    context.setLineWidth(max(3, rect.height * 0.08))
    context.addPath(roof)
    context.strokePath()
}

func drawTiananmen(_ context: CGContext, size: CGSize, palette: Palette) {
    context.setFillColor(color(0.62, 0.04, 0.04, 0.62))
    context.fill(CGRect(x: size.width * 0.24, y: size.height * 0.50, width: size.width * 0.52, height: size.height * 0.24))
    drawRoof(context, rect: CGRect(x: size.width * 0.18, y: size.height * 0.35, width: size.width * 0.64, height: size.height * 0.22), roofColor: palette.accent.copy(alpha: 0.72)!, trimColor: color(0.76, 0.04, 0.04, 0.70))
    context.setFillColor(color(0.16, 0.04, 0.03, 0.62))
    for index in 0..<5 {
        let x = size.width * (0.31 + CGFloat(index) * 0.095)
        context.fill(CGRect(x: x, y: size.height * 0.57, width: size.width * 0.04, height: size.height * 0.13))
    }
}

func drawTempleOfHeaven(_ context: CGContext, size: CGSize, palette: Palette) {
    let centerX = size.width * 0.52
    context.setFillColor(color(0.18, 0.36, 0.58, 0.72))
    context.fill(CGRect(x: centerX - size.width * 0.17, y: size.height * 0.58, width: size.width * 0.34, height: size.height * 0.20))
    for index in 0..<3 {
        let width = size.width * (0.58 - CGFloat(index) * 0.12)
        let rect = CGRect(x: centerX - width / 2, y: size.height * (0.30 + CGFloat(index) * 0.11), width: width, height: size.height * 0.17)
        drawRoof(context, rect: rect, roofColor: color(0.08, 0.34, 0.62, 0.72), trimColor: palette.accent.copy(alpha: 0.70)!)
    }
    context.setFillColor(color(0.80, 0.08, 0.05, 0.64))
    context.fill(CGRect(x: centerX - size.width * 0.24, y: size.height * 0.77, width: size.width * 0.48, height: size.height * 0.045))
}

func drawForbiddenCityRoof(_ context: CGContext, size: CGSize, palette: Palette) {
    for index in 0..<4 {
        let y = size.height * (0.38 + CGFloat(index) * 0.12)
        let width = size.width * (0.82 - CGFloat(index) * 0.12)
        let rect = CGRect(x: (size.width - width) / 2, y: y, width: width, height: size.height * 0.13)
        drawRoof(context, rect: rect, roofColor: palette.accent.copy(alpha: 0.64)!, trimColor: color(0.70, 0.04, 0.04, 0.65))
    }
    context.setFillColor(color(0.70, 0.05, 0.04, 0.36))
    context.fill(CGRect(x: size.width * 0.18, y: size.height * 0.76, width: size.width * 0.64, height: size.height * 0.10))
}

func drawGreatWall(_ context: CGContext, size: CGSize, palette: Palette) {
    drawMountains(context, size: size, palette: [color(0.12, 0.24, 0.18), color(0.34, 0.38, 0.24), palette.accent])
    let wall = CGMutablePath()
    wall.move(to: CGPoint(x: -20, y: size.height * 0.70))
    wall.addCurve(
        to: CGPoint(x: size.width + 20, y: size.height * 0.48),
        control1: CGPoint(x: size.width * 0.24, y: size.height * 0.42),
        control2: CGPoint(x: size.width * 0.62, y: size.height * 0.80)
    )
    context.setStrokeColor(color(0.88, 0.70, 0.38, 0.64))
    context.setLineWidth(size.height * 0.10)
    context.addPath(wall)
    context.strokePath()
    context.setStrokeColor(color(0.30, 0.14, 0.06, 0.36))
    context.setLineWidth(3)
    context.addPath(wall)
    context.strokePath()
}

func drawSummerPalaceBridge(_ context: CGContext, size: CGSize, palette: Palette) {
    context.setFillColor(color(0.28, 0.54, 0.58, 0.24))
    context.fill(CGRect(x: 0, y: size.height * 0.66, width: size.width, height: size.height * 0.34))
    drawMountains(context, size: size, palette: [color(0.07, 0.28, 0.22), color(0.26, 0.48, 0.32), palette.accent])
    context.setStrokeColor(color(0.92, 0.82, 0.58, 0.78))
    context.setLineWidth(size.height * 0.045)
    let bridge = CGMutablePath()
    bridge.move(to: CGPoint(x: size.width * 0.15, y: size.height * 0.66))
    bridge.addQuadCurve(to: CGPoint(x: size.width * 0.85, y: size.height * 0.66), control: CGPoint(x: size.width * 0.50, y: size.height * 0.44))
    context.addPath(bridge)
    context.strokePath()
    context.setStrokeColor(color(1, 1, 1, 0.24))
    context.setLineWidth(2)
    context.move(to: CGPoint(x: size.width * 0.12, y: size.height * 0.74))
    context.addLine(to: CGPoint(x: size.width * 0.88, y: size.height * 0.74))
    context.strokePath()
}

func drawLandmarkSceneFallback(_ context: CGContext, size: CGSize, palette: Palette, scene: BackgroundScene) {
    let rect = CGRect(origin: .zero, size: size)
    fillLinearGradient(context, rect: rect, colors: [palette.top, palette.bottom], start: .zero, end: CGPoint(x: size.width, y: size.height))
    drawRays(context, size: size, accent: palette.accent)
    context.setFillColor(palette.accent.copy(alpha: 0.10)!)
    context.fillEllipse(in: CGRect(x: size.width * 0.58, y: size.height * 0.08, width: size.width * 0.38, height: size.width * 0.38))

    switch scene.key {
    case "tiananmen":
        drawTiananmen(context, size: size, palette: palette)
    case "temple_of_heaven":
        drawTempleOfHeaven(context, size: size, palette: palette)
    case "forbidden_city_roof":
        drawForbiddenCityRoof(context, size: size, palette: palette)
    case "great_wall":
        drawGreatWall(context, size: size, palette: palette)
    case "summer_palace_bridge":
        drawSummerPalaceBridge(context, size: size, palette: palette)
    default:
        drawTiananmen(context, size: size, palette: palette)
    }
}

func makeBackgroundImage(scene: BackgroundScene, palette: Palette) -> NSImage {
    makeImage(width: 900, height: 600) { context, size in
        if let url = scenicImageURL(for: scene), let image = NSImage(contentsOf: url) {
            drawScenicPhoto(context, image: image, size: size, palette: palette)
        } else {
            switch scene.kind {
            case .flagScenery:
                drawFlagSceneFallback(context, size: size, palette: palette, scene: scene)
            case .emblemLandmark:
                drawLandmarkSceneFallback(context, size: size, palette: palette, scene: scene)
            }
        }
    }
}

struct Palette {
    let top: CGColor
    let bottom: CGColor
    let accent: CGColor
    let mountain: [CGColor]
}

let palettes: [String: Palette] = [
    "standard": Palette(top: color(0.58, 0.02, 0.04), bottom: color(0.13, 0.04, 0.06), accent: color(1.0, 0.78, 0.18), mountain: [color(0.45, 0.04, 0.05), color(0.72, 0.18, 0.10), color(0.98, 0.64, 0.22)]),
    "relief3D": Palette(top: color(0.39, 0.04, 0.07), bottom: color(0.06, 0.08, 0.14), accent: color(1.0, 0.72, 0.20), mountain: [color(0.24, 0.08, 0.12), color(0.64, 0.32, 0.14), color(1.0, 0.78, 0.24)]),
    "landscapeLight": Palette(top: color(0.08, 0.34, 0.36), bottom: color(0.48, 0.05, 0.05), accent: color(0.98, 0.78, 0.22), mountain: [color(0.06, 0.30, 0.28), color(0.45, 0.60, 0.38), color(0.94, 0.70, 0.26)]),
    "festival": Palette(top: color(0.82, 0.04, 0.03), bottom: color(0.18, 0.04, 0.08), accent: color(1.0, 0.84, 0.24), mountain: [color(0.68, 0.05, 0.05), color(0.96, 0.38, 0.12), color(1.0, 0.78, 0.18)]),
    "youthClean": Palette(top: color(0.12, 0.46, 0.82), bottom: color(0.90, 0.06, 0.08), accent: color(1.0, 0.86, 0.20), mountain: [color(0.10, 0.44, 0.74), color(0.20, 0.66, 0.54), color(1.0, 0.78, 0.22)])
]

let symbols = [
    SymbolSpec(key: "nationalFlag", backgroundKind: .flagScenery, sceneOffset: 0),
    SymbolSpec(key: "nationalEmblem", backgroundKind: .emblemLandmark, sceneOffset: 0),
    SymbolSpec(key: "partyFlag", backgroundKind: .flagScenery, sceneOffset: 3),
    SymbolSpec(key: "partyEmblem", backgroundKind: .emblemLandmark, sceneOffset: 3),
    SymbolSpec(key: "youngPioneersFlag", backgroundKind: .flagScenery, sceneOffset: 6),
    SymbolSpec(key: "youngPioneersEmblem", backgroundKind: .emblemLandmark, sceneOffset: 6)
]

let styles = ["standard", "relief3D", "landscapeLight", "festival", "youthClean"]

try ensureDirectory(assetRoot)
try writeText(#"{"info":{"author":"xcode","version":1}}"#, to: assetRoot.appendingPathComponent("Contents.json"))

enum AssetImageFormat {
    case png
    case jpeg

    var fileExtension: String {
        switch self {
        case .png: "png"
        case .jpeg: "jpg"
        }
    }
}

func writeImageSet(name: String, image: NSImage, format: AssetImageFormat = .png) throws {
    let dir = assetRoot.appendingPathComponent("\(name).imageset")
    try ensureDirectory(dir)
    let filename = "\(name).\(format.fileExtension)"
    switch format {
    case .png:
        try writePNG(image, to: dir.appendingPathComponent(filename))
    case .jpeg:
        try writeJPEG(image, to: dir.appendingPathComponent(filename))
    }
    let json = """
    {
      "images" : [
        {
          "filename" : "\(filename)",
          "idiom" : "universal",
          "scale" : "1x"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
    try writeText(json, to: dir.appendingPathComponent("Contents.json"))
}

for symbol in symbols {
    for (styleIndex, style) in styles.enumerated() {
        let palette = palettes[style]!
        let name = "hw_\(symbol.key)_\(style)"
        let image = makeBackgroundImage(scene: scene(for: symbol, styleIndex: styleIndex), palette: palette)
        try writeImageSet(name: name, image: image, format: .jpeg)
    }
}

let launchHero = makeImage(width: 1400, height: 1400) { context, size in
    let rect = CGRect(origin: .zero, size: size)
    fillLinearGradient(context, rect: rect, colors: [color(0.08, 0.26, 0.30), color(0.72, 0.03, 0.04)], start: .zero, end: CGPoint(x: size.width, y: size.height))
    drawRays(context, size: size, accent: color(1.0, 0.78, 0.18))
    drawMountains(context, size: size, palette: [color(0.05, 0.30, 0.28), color(0.56, 0.10, 0.06), color(0.98, 0.70, 0.22)])
    context.setFillColor(color(1, 1, 1, 0.10))
    context.addPath(CGPath(roundedRect: CGRect(x: size.width * 0.25, y: size.height * 0.20, width: size.width * 0.50, height: size.height * 0.60), cornerWidth: 54, cornerHeight: 54, transform: nil))
    context.fillPath()
    context.setStrokeColor(color(1, 0.82, 0.30, 0.72))
    context.setLineWidth(18)
    context.addPath(CGPath(roundedRect: CGRect(x: size.width * 0.25, y: size.height * 0.20, width: size.width * 0.50, height: size.height * 0.60), cornerWidth: 54, cornerHeight: 54, transform: nil))
    context.strokePath()
    context.setStrokeColor(color(1.0, 0.86, 0.32, 0.72))
    context.setLineWidth(12)
    let river = CGMutablePath()
    river.move(to: CGPoint(x: size.width * 0.34, y: size.height * 0.58))
    river.addCurve(
        to: CGPoint(x: size.width * 0.66, y: size.height * 0.45),
        control1: CGPoint(x: size.width * 0.42, y: size.height * 0.45),
        control2: CGPoint(x: size.width * 0.55, y: size.height * 0.68)
    )
    context.addPath(river)
    context.strokePath()

    context.setFillColor(color(1.0, 0.78, 0.20, 0.86))
    context.fillEllipse(in: CGRect(x: size.width * 0.56, y: size.height * 0.32, width: size.width * 0.10, height: size.width * 0.10))
}
try writeImageSet(name: "launch_hero", image: launchHero, format: .jpeg)

let launchColor = assetRoot.appendingPathComponent("LaunchBackground.colorset")
try ensureDirectory(launchColor)
try writeText("""
{
  "colors" : [
    {
      "color" : {
        "color-space" : "srgb",
        "components" : {
          "alpha" : "1.000",
          "blue" : "0.055",
          "green" : "0.039",
          "red" : "0.620"
        }
      },
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
""", to: launchColor.appendingPathComponent("Contents.json"))

func writeAppIcon() throws {
    let dir = assetRoot.appendingPathComponent("AppIcon.appiconset")
    try ensureDirectory(dir)
    let sizes: [Int] = [16, 20, 29, 32, 40, 58, 60, 64, 76, 80, 87, 120, 128, 152, 167, 180, 256, 512, 1024]
    var unique: Set<Int> = []
    for size in sizes where unique.insert(size).inserted {
        let image = makeImage(width: size, height: size) { context, canvas in
            let rect = CGRect(origin: .zero, size: canvas)
            fillLinearGradient(context, rect: rect, colors: [color(0.06, 0.30, 0.34), color(0.78, 0.04, 0.04)], start: .zero, end: CGPoint(x: canvas.width, y: canvas.height))
            context.setFillColor(color(1.0, 0.78, 0.18, 0.16))
            context.fillEllipse(in: rect.insetBy(dx: canvas.width * 0.10, dy: canvas.height * 0.10))
            drawMountains(context, size: canvas, palette: [color(0.04, 0.26, 0.24), color(0.86, 0.42, 0.12), color(1.0, 0.78, 0.22)])
            context.setStrokeColor(color(1.0, 0.85, 0.34, 0.92))
            context.setLineWidth(max(2, canvas.width * 0.055))
            context.addPath(CGPath(roundedRect: rect.insetBy(dx: canvas.width * 0.28, dy: canvas.height * 0.22), cornerWidth: canvas.width * 0.08, cornerHeight: canvas.width * 0.08, transform: nil))
            context.strokePath()
            context.setFillColor(color(1.0, 0.85, 0.24))
            context.addPath(starPath(center: CGPoint(x: canvas.width * 0.64, y: canvas.height * 0.36), outer: canvas.width * 0.07, inner: canvas.width * 0.03))
            context.fillPath()
        }
        try writePNG(image, to: dir.appendingPathComponent("AppIcon-\(size).png"))
    }

    let images = [
        ("iphone", "20x20", "2x", 40), ("iphone", "20x20", "3x", 60),
        ("iphone", "29x29", "2x", 58), ("iphone", "29x29", "3x", 87),
        ("iphone", "40x40", "2x", 80), ("iphone", "40x40", "3x", 120),
        ("iphone", "60x60", "2x", 120), ("iphone", "60x60", "3x", 180),
        ("ipad", "20x20", "1x", 20), ("ipad", "20x20", "2x", 40),
        ("ipad", "29x29", "1x", 29), ("ipad", "29x29", "2x", 58),
        ("ipad", "40x40", "1x", 40), ("ipad", "40x40", "2x", 80),
        ("ipad", "76x76", "1x", 76), ("ipad", "76x76", "2x", 152),
        ("ipad", "83.5x83.5", "2x", 167),
        ("mac", "16x16", "1x", 16), ("mac", "16x16", "2x", 32),
        ("mac", "32x32", "1x", 32), ("mac", "32x32", "2x", 64),
        ("mac", "128x128", "1x", 128), ("mac", "128x128", "2x", 256),
        ("mac", "256x256", "1x", 256), ("mac", "256x256", "2x", 512),
        ("mac", "512x512", "1x", 512), ("mac", "512x512", "2x", 1024),
        ("ios-marketing", "1024x1024", "1x", 1024)
    ]

    let imageJson = images.map { item in
        """
        {
          "filename" : "AppIcon-\(item.3).png",
          "idiom" : "\(item.0)",
          "scale" : "\(item.2)",
          "size" : "\(item.1)"
        }
        """
    }.joined(separator: ",\n")

    try writeText("""
    {
      "images" : [
    \(imageJson)
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """, to: dir.appendingPathComponent("Contents.json"))
}

try writeAppIcon()

func importOfficialAsset(sourceName: String, assetName: String) throws {
    let source = officialRoot.appendingPathComponent(sourceName)
    guard fileManager.fileExists(atPath: source.path) else { return }
    let image = NSImage(contentsOf: source) ?? NSImage(size: NSSize(width: 512, height: 512))
    try writeImageSet(name: assetName, image: resized(image, maxPixel: 1024))
}

try importOfficialAsset(sourceName: "national_flag.png", assetName: "official_national_flag")
try importOfficialAsset(sourceName: "national_emblem.png", assetName: "official_national_emblem")
try importOfficialAsset(sourceName: "party_flag.png", assetName: "official_party_flag")
try importOfficialAsset(sourceName: "party_emblem.png", assetName: "official_party_emblem")
try importOfficialAsset(sourceName: "young_pioneers_flag.png", assetName: "official_young_pioneers_flag")
try importOfficialAsset(sourceName: "young_pioneers_emblem.png", assetName: "official_young_pioneers_emblem")

print("Generated HomelandWidget assets in \(assetRoot.path)")
