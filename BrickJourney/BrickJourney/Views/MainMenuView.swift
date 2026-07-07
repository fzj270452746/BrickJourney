import SwiftUI

/// Shows the app title and primary navigation for Brick Journey.
struct MainMenuView: View {
    @EnvironmentObject private var gameState: GameState

    /// Builds the main menu with start, resume, help, score, and settings actions.
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 10) {
                    Text("Brick Journey")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text("Mahjong Arcade")
                        .font(.title3.weight(.bold))
                        .foregroundColor(ArcadeTheme.cyan)
                }

                VStack(spacing: 12) {
                    Button("Start Game") {
                        gameState.screen = .modeSelect
                    }
                    .buttonStyle(ArcadeButtonStyle())

                    Button("Continue Game") {
                        gameState.resumeGame()
                    }
                    .buttonStyle(ArcadeButtonStyle())
                    .opacity(gameState.isGameInProgress ? 1 : 0.45)
                    .disabled(gameState.isGameInProgress == false)

                    Button("How to Play") {
                        gameState.screen = .howToPlay
                    }
                    .buttonStyle(ArcadeButtonStyle())

                    Button("High Scores") {
                        gameState.screen = .highScores
                    }
                    .buttonStyle(ArcadeButtonStyle())

                    Button("Settings") {
                        gameState.screen = .settings
                    }
                    .buttonStyle(ArcadeButtonStyle())
                }

                Spacer()

                Text("")
                    .font(.footnote.weight(.medium))
                    .foregroundColor(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
            }
        }
    }
}
