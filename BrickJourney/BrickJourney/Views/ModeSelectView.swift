import SwiftUI

/// 让玩家在开始游戏前挑选不同的玩法模式。
struct ModeSelectView: View {
    @EnvironmentObject private var gameState: GameState
    @ObservedObject private var scoreManager = ScoreManager.shared

    /// 构建带滚动卡片列表的模式选择页。
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 18) {
                Text("Choose a Mode")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)
                    .padding(.top, 6)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(GameMode.menuOrder) { mode in
                            ModeCard(
                                mode: mode,
                                bestScore: scoreManager.highScore(for: mode)
                            ) {
                                gameState.startNewGame(mode: mode)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Button("Back") {
                    gameState.screen = .mainMenu
                }
                .buttonStyle(ArcadeButtonStyle())
            }
        }
    }
}

/// 单个模式的信息卡片，点击即以该模式开局。
private struct ModeCard: View {
    let mode: GameMode
    let bestScore: Int
    let action: () -> Void

    /// 渲染图标、名称、说明与关键规则标签。
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: mode.iconName)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(mode.accentColor)
                    .frame(width: 52, height: 52)
                    .background(mode.accentColor.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    Text(mode.title)
                        .font(.headline.weight(.heavy))
                        .foregroundColor(.white)

                    Text(mode.subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 6) {
                        ForEach(mode.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.85))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Capsule())
                        }
                    }

                    if mode.tracksHighScore {
                        Text("Best \(bestScore)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(ArcadeTheme.gold.opacity(0.9))
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ArcadeTheme.panel)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(mode.accentColor.opacity(0.35), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(0.22), radius: 10, x: 0, y: 6)
        }
        .buttonStyle(.plain)
    }
}

private extension GameMode {
    /// 卡片上展示的关键规则短标签。
    var tags: [String] {
        var result: [String] = []
        result.append(hasUnlimitedLives ? "∞ Lives" : "\(startingLives) Lives")
        if let limit = timeLimit {
            result.append("\(limit)s")
        }
        if scoreMultiplier > 1 {
            result.append("\(scoreMultiplier)x Score")
        }
        if hasDescendingTiles {
            result.append("Falling")
        }
        return result
    }
}
