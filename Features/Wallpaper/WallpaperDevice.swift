import CoreGraphics

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

enum WallpaperDevice {
    static var currentOutputSize: CGSize {
#if os(iOS)
        let nativeSize = UIScreen.main.nativeBounds.size
        return WallpaperOutputSize(size: nativeSize).size
#elseif os(macOS)
        guard let screen = NSScreen.main ?? NSScreen.screens.first else {
            return WallpaperOutputSize.fallbackLandscape.size
        }

        let scale = screen.backingScaleFactor
        let pixelSize = CGSize(
            width: screen.frame.width * scale,
            height: screen.frame.height * scale
        )
        return WallpaperOutputSize(size: pixelSize, orientation: .landscape).size
#else
        return WallpaperOutputSize.fallbackPortrait.size
#endif
    }

    static var outputSizeDescription: String {
        let size = currentOutputSize
        return "\(deviceLabel) \(Int(size.width)) x \(Int(size.height))"
    }

    static var outputSymbolName: String {
#if os(macOS)
        "desktopcomputer"
#else
        "iphone"
#endif
    }

    static var saveButtonTitle: String {
#if os(macOS)
        "导出 PNG"
#else
        "保存到相册"
#endif
    }

    static var successMessage: String {
#if os(macOS)
        "已导出电脑壁纸，可在系统设置里设为桌面壁纸。"
#else
        "已保存到相册，可继续分享或到系统里设为壁纸。"
#endif
    }

    static var subjectScaleRange: ClosedRange<Double> {
#if os(macOS)
        0.10...1.00
#else
        0.65...1.00
#endif
    }

    static var headerDescription: String {
#if os(macOS)
        "按当前电脑屏幕生成横向图片，可一键设为桌面壁纸，也可以导出 PNG。"
#else
        "按当前设备屏幕生成竖版图片，保存到相册后可在系统里设为锁屏或主屏壁纸。"
#endif
    }

    private static var deviceLabel: String {
#if os(macOS)
        "电脑"
#else
        "手机"
#endif
    }
}
