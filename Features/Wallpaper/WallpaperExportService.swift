import SwiftUI

#if os(iOS)
import Photos
import UIKit
#elseif os(macOS)
import AppKit
import UniformTypeIdentifiers
#endif

struct WallpaperExportResult {
    let imageData: Data
    let fileURL: URL
}

enum WallpaperExportError: LocalizedError {
    case renderFailed
    case pngEncodingFailed
    case photoAccessDenied
    case saveCancelled
    case screenUnavailable

    var errorDescription: String? {
        switch self {
        case .renderFailed:
            "壁纸渲染失败，请稍后再试。"
        case .pngEncodingFailed:
            "壁纸图片编码失败，请稍后再试。"
        case .photoAccessDenied:
            "没有相册添加权限，请在系统设置中允许山河屏添加照片。"
        case .saveCancelled:
            "已取消导出。"
        case .screenUnavailable:
            "没有找到可用屏幕，暂时无法设置桌面壁纸。"
        }
    }
}

@MainActor
enum WallpaperExportService {
    static func renderSaveAndPrepareShare(config: WallpaperRenderConfig) async throws -> WallpaperExportResult {
        let data = try renderPNGData(config: config)
#if os(iOS)
        try await saveToPhotoLibrary(data: data)
        let fileURL = try writeTemporaryPNG(data: data)
#elseif os(macOS)
        let fileURL = try saveToChosenFile(data: data)
#else
        let fileURL = try writeTemporaryPNG(data: data)
#endif
        return WallpaperExportResult(imageData: data, fileURL: fileURL)
    }

#if os(macOS)
    static func renderAndSetDesktopWallpaper(config: WallpaperRenderConfig) async throws -> WallpaperExportResult {
        let data = try renderPNGData(config: config)
        let fileURL = try writePersistentPNG(data: data)
        guard let screen = NSScreen.main ?? NSScreen.screens.first else {
            throw WallpaperExportError.screenUnavailable
        }

        try NSWorkspace.shared.setDesktopImageURL(fileURL, for: screen, options: [:])
        return WallpaperExportResult(imageData: data, fileURL: fileURL)
    }
#endif

    static func renderPNGData(config: WallpaperRenderConfig) throws -> Data {
        let view = HomelandWallpaperView(config: config)
            .frame(width: config.outputSize.width, height: config.outputSize.height)
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: config.outputSize.width, height: config.outputSize.height)
        renderer.scale = 1

#if os(iOS)
        guard let image = renderer.uiImage else {
            throw WallpaperExportError.renderFailed
        }

        guard let data = image.pngData() else {
            throw WallpaperExportError.pngEncodingFailed
        }

        return data
#elseif os(macOS)
        guard let image = renderer.nsImage else {
            throw WallpaperExportError.renderFailed
        }

        guard
            let tiffData = image.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiffData),
            let data = bitmap.representation(using: .png, properties: [:])
        else {
            throw WallpaperExportError.pngEncodingFailed
        }

        return data
#else
        throw WallpaperExportError.renderFailed
#endif
    }

#if os(iOS)
    private static func saveToPhotoLibrary(data: Data) async throws {
        let status = await authorizationStatus()
        guard status == .authorized || status == .limited else {
            throw WallpaperExportError.photoAccessDenied
        }

        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: data, options: nil)
        }
    }

    private static func authorizationStatus() async -> PHAuthorizationStatus {
        let currentStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if currentStatus == .notDetermined {
            return await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        }

        return currentStatus
    }
#endif

#if os(macOS)
    private static func saveToChosenFile(data: Data) throws -> URL {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "山河屏电脑壁纸-\(Int(Date().timeIntervalSince1970)).png"

        guard panel.runModal() == .OK, let fileURL = panel.url else {
            throw WallpaperExportError.saveCancelled
        }

        try data.write(to: fileURL, options: [.atomic])
        return fileURL
    }

    private static func writePersistentPNG(data: Data) throws -> URL {
        let supportDirectory = try wallpaperSupportDirectory()
        let fileURL = supportDirectory
            .appendingPathComponent("山河屏桌面壁纸-\(Int(Date().timeIntervalSince1970))")
            .appendingPathExtension("png")
        try data.write(to: fileURL, options: [.atomic])
        return fileURL
    }

    private static func wallpaperSupportDirectory() throws -> URL {
        let baseURL = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory
        let directory = baseURL
            .appendingPathComponent("山河屏", isDirectory: true)
            .appendingPathComponent("Wallpapers", isDirectory: true)
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory
    }
#endif

    private static func writeTemporaryPNG(data: Data) throws -> URL {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("山河屏壁纸-\(UUID().uuidString)")
            .appendingPathExtension("png")
        try data.write(to: fileURL, options: [.atomic])
        return fileURL
    }
}
