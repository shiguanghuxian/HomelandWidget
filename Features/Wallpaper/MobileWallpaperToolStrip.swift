import SwiftUI

#if os(iOS)
struct MobileWallpaperToolStrip: View {
    @Binding var selectedTool: WallpaperEditorTool
    @Binding var drawerState: WallpaperEditorDrawerState
    let textIsEnabled: Bool

    var body: some View {
        HStack(spacing: 6) {
            ForEach(WallpaperEditorTool.allCases) { tool in
                Button {
                    select(tool)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tool.systemImage)
                            .font(.headline)
                        Text(tool.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: MobileWallpaperEditorMetrics.toolItemHeight)
                    .foregroundStyle(selectedTool == tool ? .white : .primary)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(selectedTool == tool ? Color.accentColor : Color.secondary.opacity(0.12))
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tool.title)
                .accessibilityValue(selectedTool == tool ? "已选择" : "未选择")
                .accessibilityHint(accessibilityHint(for: tool))
            }
        }
    }

    private func select(_ tool: WallpaperEditorTool) {
        if selectedTool == tool {
            drawerState.toggle()
            return
        }

        selectedTool = tool
        if tool.requiresExpandedPanel || (tool == .text && !textIsEnabled) {
            drawerState = .expanded
        }
    }

    private func accessibilityHint(for tool: WallpaperEditorTool) -> String {
        if selectedTool == tool {
            return drawerState.isExpanded ? "轻点收起控制面板" : "轻点展开控制面板"
        }

        return tool.requiresExpandedPanel ? "轻点选择并展开控制面板" : "轻点选择画布编辑对象"
    }
}
#endif
