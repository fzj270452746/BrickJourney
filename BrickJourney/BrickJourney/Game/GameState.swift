import Foundation
import Combine

/// Bridges SpriteKit gameplay updates into SwiftUI menus, overlays, and persistence.
final class GameState: ObservableObject {
    enum Screen: Equatable {
        case mainMenu
        case modeSelect
        case playing
        case paused
        case gameOver
        case levelComplete
        case settings
        case howToPlay
        case highScores
    }

    @Published var screen: Screen = .mainMenu
    @Published var mode: GameMode = .classic
    @Published var score: Int = 0
    @Published var level: Int = 1
    @Published var lives: Int = 3
    @Published var combo: Int = 0
    @Published var highScore: Int = ScoreManager.shared.highScore(for: .classic)
    @Published var levelScore: Int = 0
    @Published var lastBonusScore: Int = 0
    @Published var activePowerUpName: String = ""
    @Published var shouldResetScene: Bool = false
    @Published var elapsedSeconds: Int = 0
    @Published var timeRemaining: Int = 0

    private var runStartedAt: Date?
    private var accumulatedRunTime: TimeInterval = 0

    var isGameInProgress: Bool {
        screen == .playing || screen == .paused || score > 0
    }

    var formattedElapsedTime: String {
        format(seconds: elapsedSeconds)
    }

    /// 限时模式下格式化剩余时间。
    var formattedTimeRemaining: String {
        format(seconds: max(timeRemaining, 0))
    }

    /// HUD 中生命值的展示文本，无限生命模式显示无穷符号。
    var formattedLives: String {
        mode.hasUnlimitedLives ? "∞" : "\(max(lives, 0))"
    }

    /// 将秒数格式化为 mm:ss。
    private func format(seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }

    /// 以指定模式开始新的一局，重置分数、生命、关卡与计时。
    func startNewGame(mode: GameMode) {
        self.mode = mode
        highScore = ScoreManager.shared.highScore(for: mode)
        beginRun()
    }

    /// 以当前所选模式开始新的一局。
    func startNewGame() {
        startNewGame(mode: mode)
    }

    /// 内部通用的开局重置逻辑。
    private func beginRun() {
        score = 0
        level = 1
        lives = mode.startingLives
        combo = 0
        levelScore = 0
        lastBonusScore = 0
        activePowerUpName = ""
        timeRemaining = mode.timeLimit ?? 0
        resetRunTimer()
        resumeRunTimer()
        shouldResetScene.toggle()
        screen = .playing
    }

    /// Resumes gameplay from a paused state.
    func resumeGame() {
        resumeRunTimer()
        screen = .playing
    }

    /// Pauses gameplay while keeping the active scene alive.
    func pauseGame() {
        pauseRunTimer()
        screen = .paused
    }

    /// Sends the player back to the main menu without changing saved high scores.
    func returnToMainMenu() {
        pauseRunTimer()
        screen = .mainMenu
    }

    /// Adds score after combo and temporary multipliers have been applied by the scene.
    func addScore(_ amount: Int) {
        score += amount
        levelScore += amount
        highScore = ScoreManager.shared.record(score: score, mode: mode)
    }

    /// Advances the combo counter after rapid tile hits.
    func registerCombo(_ value: Int) {
        combo = value
    }

    /// Grants a life while respecting a reasonable upper limit for balanced play.
    func addLife() {
        guard mode.hasUnlimitedLives == false else { return }
        lives = min(lives + 1, 6)
    }

    /// Removes one life and finishes the run when no lives remain.
    func loseLife() {
        guard mode.hasUnlimitedLives == false else { return }
        lives -= 1
        combo = 0
        if lives <= 0 {
            endGame()
        }
    }

    /// 结束当前一局游戏并冻结最终用时。
    func endGame() {
        lives = 0
        combo = 0
        pauseRunTimer()
        highScore = ScoreManager.shared.record(score: score, mode: mode)
        screen = .gameOver
    }

    /// Completes the current level, awards a small survival bonus, and shows the interstitial screen.
    func completeLevel() {
        pauseRunTimer()
        let livesBonus = mode.hasUnlimitedLives ? 300 : max(0, lives) * 150
        let bonus = livesBonus + level * 75
        lastBonusScore = bonus
        addScore(bonus)
        screen = .levelComplete
    }

    /// Moves to the next level and tells SwiftUI to rebuild the SpriteKit scene.
    func continueToNextLevel() {
        level += 1
        levelScore = 0
        combo = 0
        activePowerUpName = ""
        resumeRunTimer()
        shouldResetScene.toggle()
        screen = .playing
    }

    /// 原地刷新牌阵的模式（限时/无尽/禅意）在清屏时推进关卡内部难度并加分。
    func advanceBoardInPlace() {
        level += 1
        combo = 0
        let bonus = 200 + level * 60
        lastBonusScore = bonus
        addScore(bonus)
    }

    /// Shows the most recently collected power-up in the HUD.
    func showPowerUp(_ name: String) {
        activePowerUpName = name
    }

    /// 根据当前时间刷新对外展示的本局用时与限时倒计时。
    func refreshElapsedTime(now: Date = Date()) {
        guard let runStartedAt else { return }
        let total = accumulatedRunTime + now.timeIntervalSince(runStartedAt)
        elapsedSeconds = max(Int(total), 0)
        if let limit = mode.timeLimit {
            timeRemaining = max(limit - elapsedSeconds, 0)
        }
    }

    /// 限时模式是否已到时间。
    var isTimeExpired: Bool {
        guard let limit = mode.timeLimit else { return false }
        return elapsedSeconds >= limit
    }

    /// 清空本局计时数据，为新游戏做准备。
    private func resetRunTimer() {
        runStartedAt = nil
        accumulatedRunTime = 0
        elapsedSeconds = 0
    }

    /// 从暂停或新开局状态恢复计时。
    private func resumeRunTimer(now: Date = Date()) {
        guard runStartedAt == nil else { return }
        runStartedAt = now
    }

    /// 暂停计时并保存已经经过的游戏时间。
    private func pauseRunTimer(now: Date = Date()) {
        guard let runStartedAt else { return }
        accumulatedRunTime += now.timeIntervalSince(runStartedAt)
        self.runStartedAt = nil
        elapsedSeconds = max(Int(accumulatedRunTime), 0)
    }
}
