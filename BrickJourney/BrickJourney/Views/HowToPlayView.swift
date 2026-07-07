import SwiftUI

/// Explains controls, scoring, power-ups, and level goals in clear onboarding text.
struct HowToPlayView: View {
    @EnvironmentObject private var gameState: GameState

    private let sections: [(String, String)] = [
        ("Move the Paddle", "Drag anywhere near the bottom of the screen. The paddle follows smoothly and keeps the ball in play."),
        ("Break Mahjong Tiles", "Each generated tile face has a score value. Number tiles score 10-90, winds score 100-160, dragons score 200, and flowers score 300."),
        ("Build Combos", "Break several tiles quickly to increase the combo multiplier. Stronger combos create much bigger scores."),
        ("Catch Power-Ups", "Wide Paddle, Slow Ball, Extra Life, Multi-Ball, Score Boost, and Fire Ball can drop from destroyed tiles."),
        ("Clear Levels", "Destroy every breakable tile before losing all lives. Later levels move faster and include tougher formations.")
    ]

    private let modes: [(String, String)] = [
        ("Classic", "Three lives and steady level progression. Clear each board to advance and face tougher formations."),
        ("Time Attack", "90 seconds on the clock with a 2x score bonus. Boards refresh instantly so you never stop scoring."),
        ("Endless", "Tiles slowly descend toward the paddle. Clear boards for breathing room and survive as long as you can."),
        ("Sudden Death", "A single life with a 3x score bonus. One miss ends the run, so every bounce counts."),
        ("Zen", "No lives and no timer. Boards refresh endlessly for pure, relaxed tile breaking.")
    ]

    /// Builds the onboarding instructions screen.
    var body: some View {
        ArcadeScreen {
            ScrollView {
                VStack(spacing: 18) {
                    Text("How to Play")
                        .font(.largeTitle.weight(.black))
                        .foregroundColor(.white)

                    ForEach(sections, id: \.0) { section in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(section.0)
                                .font(.headline)
                                .foregroundColor(ArcadeTheme.cyan)
                            Text(section.1)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.78))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(ArcadeTheme.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    Text("Game Modes")
                        .font(.title2.weight(.black))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 4)

                    ForEach(modes, id: \.0) { mode in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(mode.0)
                                .font(.headline)
                                .foregroundColor(ArcadeTheme.gold)
                            Text(mode.1)
                                .font(.body)
                                .foregroundColor(.white.opacity(0.78))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(ArcadeTheme.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    Button("Back") {
                        gameState.screen = .mainMenu
                    }
                    .buttonStyle(ArcadeButtonStyle())
                }
                .padding(.vertical, 12)
            }
        }
    }
}
