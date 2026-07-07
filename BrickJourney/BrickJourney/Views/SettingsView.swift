import SwiftUI

/// Displays privacy-safe local settings for audio, music, haptics, and high score reset.
struct SettingsView: View {
    @EnvironmentObject private var gameState: GameState
    @EnvironmentObject private var settings: SettingsManager
    @ObservedObject private var scoreManager = ScoreManager.shared

    /// Builds the settings screen.
    var body: some View {
        ArcadeScreen {
            VStack(spacing: 22) {
                Text("Settings")
                    .font(.largeTitle.weight(.black))
                    .foregroundColor(.white)

                VStack(spacing: 14) {
                    Toggle("Sound Effects", isOn: $settings.soundEffectsEnabled)
                    Toggle("Music", isOn: $settings.musicEnabled)
                        .onChange(of: settings.musicEnabled) { enabled in
                            if enabled == false {
                                SoundManager.shared.stopMusic()
                            }
                        }
                    Toggle("Haptic Feedback", isOn: $settings.hapticsEnabled)
                }
                .font(.headline)
                .foregroundColor(.white)
                .toggleStyle(SwitchToggleStyle())
                .padding(18)
                .background(ArcadeTheme.panel)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                StatPill(title: "Current Best", value: "\(scoreManager.highScore)")

                Button("Reset High Score") {
                    scoreManager.reset()
                    gameState.highScore = 0
                }
                .buttonStyle(ArcadeButtonStyle())

                Button("Back") {
                    gameState.screen = gameState.isGameInProgress ? .paused : .mainMenu
                }
                .buttonStyle(ArcadeButtonStyle())

                Spacer()
            }
        }
    }
}
