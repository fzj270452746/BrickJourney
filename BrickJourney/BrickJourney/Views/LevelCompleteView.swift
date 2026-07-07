import SwiftUI

/// Shows level results and lets the player continue the run.
struct LevelCompleteView: View {
    @EnvironmentObject private var gameState: GameState

    /// Builds the level complete summary screen.
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 24) {
                Spacer()
                Text("Level Complete")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    StatPill(title: "Level Score", value: "\(gameState.levelScore)")
                    StatPill(title: "Survival Bonus", value: "\(gameState.lastBonusScore)")
                    StatPill(title: "Total Score", value: "\(gameState.score)")
                    StatPill(title: "Time", value: gameState.formattedElapsedTime)
                }

                Button("Continue") {
                    gameState.continueToNextLevel()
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
