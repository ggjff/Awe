// iOS 18 兼容层：上游用了 iOS 26 的 Liquid Glass 等 API，这里用材质+描边近似，
// call site 不改。仅为能在 iOS 18 编译运行，视觉与原版玻璃效果有差异。
import SwiftUI

struct CompatGlass {
    var tintColor: Color?
    var isIdentity = false
    var isClear = false
    static var regular: CompatGlass { CompatGlass() }
    static var clear: CompatGlass { CompatGlass(isClear: true) }
    static var identity: CompatGlass { CompatGlass(isIdentity: true) }
    func tint(_ color: Color) -> CompatGlass { var g = self; g.tintColor = color; return g }
    func interactive() -> CompatGlass { self }
}

struct GlassEffectContainer<Content: View>: View {
    var spacing: CGFloat?
    @ViewBuilder var content: () -> Content
    init(spacing: CGFloat? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }
    var body: some View { content() }
}

struct CompatScrollEdgeStyle {
    static var soft: CompatScrollEdgeStyle { CompatScrollEdgeStyle() }
    static var hard: CompatScrollEdgeStyle { CompatScrollEdgeStyle() }
}

extension View {
    func glassEffect<S: Shape>(_ glass: CompatGlass, in shape: S) -> some View {
        background {
            if !glass.isIdentity {
                if !glass.isClear { shape.fill(.ultraThinMaterial) }
                if let tint = glass.tintColor { shape.fill(tint) }
                shape.stroke(Color.white.opacity(0.25), lineWidth: 0.5)
            }
        }
    }

    func safeAreaBar<V: View>(edge: VerticalEdge, alignment: HorizontalAlignment = .center,
                               spacing: CGFloat? = nil, @ViewBuilder content: () -> V) -> some View {
        safeAreaInset(edge: edge, alignment: alignment, spacing: spacing, content: content)
    }

    func scrollEdgeEffectStyle(_ style: CompatScrollEdgeStyle, for edges: Edge.Set) -> some View { self }
}

extension View {
    /// iOS 26 Label 图标间距，18 上忽略（默认间距）
    func labelIconToTitleSpacing(_ spacing: CGFloat) -> some View { self }
}

extension ToolbarContent {
    /// iOS 26 工具栏共享背景可见性，18 上无此概念
    func sharedBackgroundVisibility(_ visibility: Visibility) -> some ToolbarContent { self }
}
