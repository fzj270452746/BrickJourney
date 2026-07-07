import SwiftUI

/// Shows the final run summary after all lives are lost.
struct GameOverView: View {
    @EnvironmentObject private var gameState: GameState

    /// Builds the game over score screen.
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 24) {
                Spacer()
                Text("Game Over")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)

                Text(gameState.mode.title)
                    .font(.headline.weight(.bold))
                    .foregroundColor(gameState.mode.accentColor)

                VStack(spacing: 12) {
                    StatPill(title: "Final Score", value: "\(gameState.score)")
                    if gameState.mode.tracksHighScore {
                        StatPill(title: "Best Score", value: "\(gameState.highScore)")
                    }
                    StatPill(title: "Level Reached", value: "\(gameState.level)")
                    StatPill(title: "Time", value: gameState.formattedElapsedTime)
                }

                Button("Play Again") {
                    gameState.startNewGame()
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Change Mode") {
                    gameState.screen = .modeSelect
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Main Menu") {
                    gameState.returnToMainMenu()
                }
                .buttonStyle(ArcadeButtonStyle())
                Spacer()
            }
        }
    }
}
