import SwiftUI

/// 描述可供玩家选择的各种游戏玩法模式及其规则参数。
enum GameMode: String, CaseIterable, Identifiable {
    /// 经典闯关：三条命，逐关推进，越往后越快。
    case classic
    /// 限时冲分：固定时间内不断刷新牌阵，追求最高分。
    case timeAttack
    /// 无尽生存：砖块持续缓慢下落，触及底线即结束。
    case endless
    /// 一命通关：仅有一条命，考验稳定操作。
    case suddenDeath
    /// 禅意模式：无生命、无时限，轻松敲砖放松。
    case zen

    var id: String { rawValue }

    /// 返回按推荐顺序排列的模式列表，用于选择界面。
    static var menuOrder: [GameMode] {
        [.classic, .timeAttack, .endless, .suddenDeath, .zen]
    }

    /// 模式的展示名称。
    var title: String {
        switch self {
        case .classic:
            return "Classic"
        case .timeAttack:
            return "Time Attack"
        case .endless:
            return "Endless"
        case .suddenDeath:
            return "Sudden Death"
        case .zen:
            return "Zen"
        }
    }

    /// 选择界面上展示的一句话说明。
    var subtitle: String {
        switch self {
        case .classic:
            return "3 lives, clear every level and climb the difficulty."
        case .timeAttack:
            return "Score as high as possible before the timer runs out."
        case .endless:
            return "Tiles keep dropping. Survive as long as you can."
        case .suddenDeath:
            return "One life only. A single miss ends the run."
        case .zen:
            return "No lives, no timer. Relax and break tiles freely."
        }
    }

    /// SF Symbols 图标名称。
    var iconName: String {
        switch self {
        case .classic:
            return "flag.checkered"
        case .timeAttack:
            return "timer"
        case .endless:
            return "infinity"
        case .suddenDeath:
            return "bolt.heart"
        case .zen:
            return "leaf"
        }
    }

    /// 模式主题强调色。
    var accentColor: Color {
        switch self {
        case .classic:
            return Color(red: 0.44, green: 0.90, blue: 1.0)
        case .timeAttack:
            return Color(red: 1.0, green: 0.77, blue: 0.30)
        case .endless:
            return Color(red: 0.72, green: 0.55, blue: 1.0)
        case .suddenDeath:
            return Color(red: 0.95, green: 0.34, blue: 0.48)
        case .zen:
            return Color(red: 0.40, green: 0.88, blue: 0.66)
        }
    }

    // MARK: - 规则参数

    /// 开局生命数（无限生命模式返回一个占位值）。
    var startingLives: Int {
        switch self {
        case .classic:
            return 3
        case .timeAttack, .endless:
            return 3
        case .suddenDeath:
            return 1
        case .zen:
            return 99
        }
    }

    /// 是否拥有无限生命（丢球不减命，直接补球）。
    var hasUnlimitedLives: Bool {
        self == .zen
    }

    /// 限时模式的总时长（秒）；非限时模式返回 nil。
    var timeLimit: Int? {
        switch self {
        case .timeAttack:
            return 90
        default:
            return nil
        }
    }

    /// 该模式的额外分数倍率，与连击倍率、道具倍率叠加。
    var scoreMultiplier: Int {
        switch self {
        case .timeAttack:
            return 2
        case .suddenDeath:
            return 3
        default:
            return 1
        }
    }

    /// 清空整屏后是否原地刷新新牌阵（true）而非弹出过关结算页（false）。
    var regeneratesBoardOnClear: Bool {
        switch self {
        case .timeAttack, .endless, .zen:
            return true
        case .classic, .suddenDeath:
            return false
        }
    }

    /// 砖块是否随时间缓慢下落（无尽模式专属）。
    var hasDescendingTiles: Bool {
        self == .endless
    }

    /// 无尽模式下砖块每次下落的间隔（秒）。
    var descentInterval: TimeInterval {
        4.0
    }

    /// 是否统计并展示最高分（禅意模式不计分排行）。
    var tracksHighScore: Bool {
        self != .zen
    }

    /// ScoreManager 使用的持久化标识；classic 沿用历史 key 保持兼容。
    var scoreKey: String {
        self == .classic ? "brickJourney.highScore" : "brickJourney.highScore.\(rawValue)"
    }
}
