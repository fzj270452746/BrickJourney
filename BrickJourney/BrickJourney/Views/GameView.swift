import SpriteKit
import SwiftUI

/// Hosts the SpriteKit scene and overlays the live SwiftUI HUD.
struct GameView: View {
    @EnvironmentObject private var gameState: GameState
    @EnvironmentObject private var settings: SettingsManager
    @State private var scene: GameScene?

    /// Renders the SpriteView and safe-area-aware gameplay HUD.
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                if let scene {
                    SpriteView(scene: scene)
                        .ignoresSafeArea()
                } else {
                    ArcadeTheme.background.ignoresSafeArea()
                }

                VStack(spacing: 10) {
                    hud
                    if gameState.combo > 1 || gameState.activePowerUpName.isEmpty == false {
                        statusBanner
                    }
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
            }
            .onAppear {
                createScene(size: proxy.size)
                startBackgroundMusicIfNeeded()
            }
            .onDisappear {
                SoundManager.shared.stopMusic()
            }
            .onChange(of: gameState.shouldResetScene) { _ in
                createScene(size: proxy.size)
            }
            .onChange(of: gameState.screen) { screen in
                scene?.isPaused = screen != .playing
            }
            .onChange(of: settings.musicEnabled) { enabled in
                if enabled {
                    startBackgroundMusicIfNeeded()
                } else {
                    SoundManager.shared.stopMusic()
                }
            }
        }
    }

    /// Creates a new SpriteKit scene for a fresh game or next level.
    private func createScene(size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        scene = GameScene(size: size, gameState: gameState, settings: settings)
        scene?.isPaused = gameState.screen != .playing
    }

    /// Builds the top gameplay HUD.
    private var hud: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                StatPill(title: "Score", value: "\(gameState.score)")
                StatPill(title: gameState.mode.tracksHighScore ? "Best" : "Mode", value: gameState.mode.tracksHighScore ? "\(gameState.highScore)" : gameState.mode.title)
                StatPill(title: "Level", value: "\(gameState.level)")
            }

            HStack(spacing: 8) {
                StatPill(
                    title: gameState.mode.timeLimit == nil ? "Time" : "Left",
                    value: gameState.mode.timeLimit == nil ? gameState.formattedElapsedTime : gameState.formattedTimeRemaining
                )
                StatPill(title: "Lives", value: gameState.formattedLives)

                Button {
                    toggleBackgroundMusic()
                } label: {
                    Image(systemName: settings.musicEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(width: 42, height: 42)
                        .background(settings.musicEnabled ? ArcadeTheme.cyan : Color.white.opacity(0.55))
                        .clipShape(Circle())
                }
                .accessibilityLabel(settings.musicEnabled ? "Mute Music" : "Play Music")

                Button {
                    gameState.pauseGame()
                } label: {
                    Image(systemName: "pause.fill")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(width: 42, height: 42)
                        .background(ArcadeTheme.cyan)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Pause")
            }
        }
    }

    /// 切换背景音乐开关，实际播放状态由当前游戏页监听并同步。
    private func toggleBackgroundMusic() {
        settings.musicEnabled.toggle()
    }

    /// 进入主游戏页面时按设置播放背景音乐。
    private func startBackgroundMusicIfNeeded() {
        guard settings.musicEnabled else { return }
        SoundManager.shared.startMusic(settings: settings)
    }

    /// Shows combo and collected power-up feedback.
    private var statusBanner: some View {
        HStack(spacing: 10) {
            if gameState.combo > 1 {
                Text("Combo x\(gameState.combo)")
            }
            if gameState.activePowerUpName.isEmpty == false {
                Text(gameState.activePowerUpName)
            }
        }
        .font(.caption.weight(.heavy))
        .foregroundColor(.black)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.yellow)
        .clipShape(Capsule())
        .transition(.scale.combined(with: .opacity))
    }
}
