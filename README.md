# HomelandWidget 山河屏

`HomelandWidget` 是一个 SwiftUI + WidgetKit 多平台小组件应用，中文名为“山河屏”。第一版面向 iOS 17 和 macOS 14，提供国旗、国徽、党旗、党徽、少先队队旗、少先队队徽和红领巾主题的小组件展示。

## 本地构建

```bash
scripts/download_official_assets.sh
scripts/generate_assets.swift
xcodegen
scripts/build_and_run.sh --verify
```

`--verify` 会把无签名构建放到 `build/UnsignedDerivedData` 并注销临时 Mac App，避免无签名产物污染 macOS 小组件发现缓存。

## macOS 小组件调试

macOS 小组件需要 App 和 Widget Extension 被正常签名后，系统插件服务才会稳定发现。命令行无签名构建只用于验证源码，不能用来判断“编辑小组件”里是否会出现“山河屏”。

1. 重新生成工程：

```bash
xcodegen --quiet
```

2. 在 Xcode 中执行 `Product > Clean Build Folder`，选择 `HomelandWidget` scheme，Destination 选择 `My Mac`，运行一次“山河屏”Mac App。也可以直接运行调试脚本：

```bash
scripts/build_and_run.sh --run-mac
```

3. 验证系统插件服务是否发现小组件：

```bash
pluginkit -m -A -p com.apple.widgetkit-extension | rg HomelandWidget
```

能看到 `com.shiguanghuxian.HomelandWidget.widgets` 后，打开桌面或通知中心右侧抽屉的“编辑小组件”，搜索“山河屏”即可添加。

如果当前 macOS/Xcode 版本下 `pluginkit` 没有回显开发构建，可以用 LaunchServices 兜底确认：

```bash
/System/Library/Frameworks/CoreServices.framework/Versions/Current/Frameworks/LaunchServices.framework/Versions/Current/Support/lsregister -dump | rg -C 2 'com.shiguanghuxian.HomelandWidget.widgets|山河屏小组件'
```

4. 如果仍然没显示，重启通知中心后再打开“编辑小组件”：

```bash
killall NotificationCenter
scripts/build_and_run.sh --refresh-widgets
```

## 素材原则

- App 图标使用山河、屏幕和红金光影抽象图形，不使用国徽、党徽、党旗等作为商标元素。
- 国旗、国徽、党旗、党徽、少先队队旗、少先队队徽和红领巾均使用官方来源图片层。
- 小组件主视觉使用本地生成的山河背景和光影，官方标志层保持独立，不做重绘、滤镜、变形或阴影。
