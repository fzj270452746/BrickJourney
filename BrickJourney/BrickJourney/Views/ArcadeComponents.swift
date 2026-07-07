import SwiftUI

/// 提供游戏界面共用的霓虹主题视觉样式。
enum ArcadeTheme {
    static let background = LinearGradient(
        colors: [
            Color(red: 0.04, green: 0.05, blue: 0.14),
            Color(red: 0.09, green: 0.08, blue: 0.26),
            Color(red: 0.02, green: 0.16, blue: 0.24)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    static let panel = Color(red: 0.13, green: 0.16, blue: 0.31).opacity(0.84)
    static let cyan = Color(red: 0.44, green: 0.90, blue: 1.0)
    static let purple = Color(red: 0.72, green: 0.55, blue: 1.0)
    static let gold = Color(red: 1.0, green: 0.77, blue: 0.30)
}

/// 为主按钮提供带有霓虹质感的统一样式。
struct ArcadeButtonStyle: ButtonStyle {
    /// 构建带渐变和按压反馈的圆角按钮。
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(Color(red: 0.03, green: 0.06, blue: 0.12))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [
                        ArcadeTheme.cyan.opacity(configuration.isPressed ? 0.76 : 1.0),
                        ArcadeTheme.purple.opacity(configuration.isPressed ? 0.70 : 0.92)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: ArcadeTheme.cyan.opacity(configuration.isPressed ? 0.14 : 0.32), radius: 12, x: 0, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

/// 在游戏 HUD 和分数页中展示可复用的数据胶囊。
struct StatPill: View {
    let title: String
    let value: String

    /// 渲染标题和数值的紧凑圆角面板。
    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundColor(ArcadeTheme.cyan.opacity(0.74))
            Text(value)
                .font(.subheadline.weight(.heavy))
                .foregroundColor(.white)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(ArcadeTheme.panel)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 6)
    }
}

/// 使用统一背景包裹一个完整页面。
struct ArcadeScreen<Content: View>: View {
    let content: Content

    /// 创建带主题背景的页面容器。
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    /// 在霓虹渐变背景上渲染页面内容。
    var body: some View {
        ZStack {
            ArcadeTheme.background.ignoresSafeArea()
            Circle()
                .fill(ArcadeTheme.cyan.opacity(0.18))
                .blur(radius: 70)
                .frame(width: 220, height: 220)
                .offset(x: -150, y: -260)
            Circle()
                .fill(ArcadeTheme.purple.opacity(0.16))
                .blur(radius: 85)
                .frame(width: 260, height: 260)
                .offset(x: 170, y: 280)
            content
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
        }
    }
}
