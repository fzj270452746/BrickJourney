import SwiftUI

/// Presents pause actions over the active SpriteKit scene.
struct PauseView: View {
    @EnvironmentObject private var gameState: GameState

    /// Builds the pause menu overlay.
    var body: some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Paused")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)

                Button("Resume") {
                    gameState.resumeGame()
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Restart") {
                    gameState.startNewGame()
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Settings") {
                    gameState.screen = .settings
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Main Menu") {
                    gameState.returnToMainMenu()
                }
                .buttonStyle(ArcadeButtonStyle())
            }
            .padding(24)
            .background(ArcadeTheme.panel)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(24)
        }
    }
}
