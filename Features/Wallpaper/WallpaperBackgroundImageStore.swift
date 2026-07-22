import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

#if os(macOS)
import AppKit
#endif

enum WallpaperBackgroundImageStoreError: LocalizedError {
    case invalidImage
    case writeFailed
    case desktopWallpaperUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            "无法读取这张图片，请换一张壁纸图片。"
        case .writeFailed:
            "壁纸底图保存失败，请稍后再试。"
        case .desktopWallpaperUnavailable:
            "无法读取当前桌面壁纸，请手动选择图片。"
        }
    }
}

enum WallpaperBackgroundImageStore {
    private static let maxPixelDimension: CGFloat = 6016

    static func importImageData(_ data: Data, suggestedName: String) async throws -> WallpaperBackgroundSource {
        try await Task.detached(priority: .userInitiated) {
            guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
                throw WallpaperBackgroundImageStoreError.invalidImage
            }

            return try writeDownsampledImage(from: source, suggestedName: suggestedName)
        }.value
    }

    static func importImageFile(_ sourceURL: URL, suggestedName: String? = nil) async throws -> WallpaperBackgroundSource {
        try await Task.detached(priority: .userInitiated) {
            let isSecurityScoped = sourceURL.startAccessingSecurityScopedResource()
            defer {
                if isSecurityScoped {
                    sourceURL.stopAccessingSecurityScopedResource()
                }
            }

            guard let source = CGImageSourceCreateWithURL(sourceURL as CFURL, nil) else {
                throw WallpaperBackgroundImageStoreError.invalidImage
            }

            return try writeDownsampledImage(
                from: source,
                suggestedName: suggestedName ?? sourceURL.deletingPathExtension().lastPathComponent
            )
        }.value
    }

#if os(macOS)
    static func importCurrentDesktopWallpaper() async throws -> WallpaperBackgroundSource {
        guard
            let screen = NSScreen.main ?? NSScreen.screens.first,
            let wallpaperURL = NSWorkspace.shared.desktopImageURL(for: screen)
        else {
            throw WallpaperBackgroundImageStoreError.desktopWallpaperUnavailable
        }

        return try await importImageFile(wallpaperURL, suggestedName: "current-desktop-wallpaper")
    }
#endif

    private static func writeDownsampledImage(
        from source: CGImageSource,
        suggestedName: String
    ) throws -> WallpaperBackgroundSource {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelDimension
        ]

        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw WallpaperBackgroundImageStoreError.invalidImage
        }

        let destinationURL = try makeDestinationURL(suggestedName: suggestedName)
        guard let destination = CGImageDestinationCreateWithURL(
            destinationURL as CFURL,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else {
            throw WallpaperBackgroundImageStoreError.writeFailed
        }

        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.92
        ]
        CGImageDestinationAddImage(destination, thumbnail, properties as CFDictionary)

        guard CGImageDestinationFinalize(destination) else {
            throw WallpaperBackgroundImageStoreError.writeFailed
        }

        return .customImageFile(destinationURL)
    }

    private static func makeDestinationURL(suggestedName: String) throws -> URL {
        let directory = try backgroundDirectory()
        let safeName = suggestedName
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let fileName = safeName.isEmpty ? "wallpaper-background" : safeName

        return directory
            .appendingPathComponent("\(fileName)-\(UUID().uuidString)")
            .appendingPathExtension("jpg")
    }

    private static func backgroundDirectory() throws -> URL {
        let baseURL = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        let directory = baseURL
            .appendingPathComponent("山河屏", isDirectory: true)
            .appendingPathComponent("WallpaperBackgrounds", isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory
    }
}
