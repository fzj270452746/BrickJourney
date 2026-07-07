import Foundation
import Combine

/// Persists and resets local high scores per game mode using UserDefaults only.
final class ScoreManager: ObservableObject {
    static let shared = ScoreManager()

    /// 经典模式沿用历史 key，读取旧版本安装的最高分。
    private let legacyHighScoreKey = "brickJourney.highScore"

    /// 触发 SwiftUI 刷新的信号；具体分数按模式从 UserDefaults 读取。
    @Published private(set) var revision: Int = 0

    /// 经典模式最高分，保留原有对外属性以兼容既有界面。
    @Published private(set) var highScore: Int

    private init() {
        highScore = UserDefaults.standard.integer(forKey: legacyHighScoreKey)
    }

    /// 读取指定模式的最高分。
    func highScore(for mode: GameMode) -> Int {
        UserDefaults.standard.integer(forKey: mode.scoreKey)
    }

    /// 若成绩超过该模式历史最高分则保存，返回该模式当前最高分。
    @discardableResult
    func record(score: Int, mode: GameMode) -> Int {
        guard mode.tracksHighScore else { return highScore(for: mode) }

        let current = highScore(for: mode)
        if score > current {
            UserDefaults.standard.set(score, forKey: mode.scoreKey)
            if mode == .classic {
                highScore = score
            }
            revision &+= 1
            return score
        }
        return current
    }

    /// 兼容旧调用：默认按经典模式记录。
    @discardableResult
    func record(score: Int) -> Int {
        record(score: score, mode: .classic)
    }

    /// 清空所有模式的最高分。
    func reset() {
        for mode in GameMode.allCases {
            UserDefaults.standard.set(0, forKey: mode.scoreKey)
        }
        highScore = 0
        revision &+= 1
    }
}
