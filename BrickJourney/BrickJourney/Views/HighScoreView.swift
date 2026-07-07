import SwiftUI

/// Shows the local high score and a short progression reminder.
struct HighScoreView: View {
    @EnvironmentObject private var gameState: GameState
    @ObservedObject private var scoreManager = ScoreManager.shared

    /// Builds the high score screen.
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 24) {
                Spacer()
                Text("High Scores")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)

                VStack(spacing: 10) {
                    ForEach(GameMode.menuOrder.filter { $0.tracksHighScore }) { mode in
                        HStack(spacing: 12) {
                            Image(systemName: mode.iconName)
                                .font(.headline)
                                .foregroundColor(mode.accentColor)
                                .frame(width: 34)
                            Text(mode.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(scoreManager.highScore(for: mode))")
                                .font(.subheadline.weight(.heavy))
                                .foregroundColor(ArcadeTheme.gold)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(ArcadeTheme.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }

                Button("Back") {
                    gameState.screen = .mainMenu
                }
                .buttonStyle(ArcadeButtonStyle())
                Spacer()
            }
        }
    }
}
