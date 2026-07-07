import SwiftUI

/// Lists the arcade power-ups that can drop from destroyed tiles.
enum PowerUpType: String, CaseIterable, Identifiable {
    case widerPaddle
    case slowerBall
    case extraLife
    case multiBall
    case scoreMultiplier
    case fireBall

    var id: String { rawValue }

    /// Returns the player-facing name shown in overlays and help text.
    var title: String {
        switch self {
        case .widerPaddle:
            return "Wide Paddle"
        case .slowerBall:
            return "Slow Ball"
        case .extraLife:
            return "Extra Life"
        case .multiBall:
            return "Multi-Ball"
        case .scoreMultiplier:
            return "Score Boost"
        case .fireBall:
            return "Fire Ball"
        }
    }

    /// Returns a compact symbol drawn inside SpriteKit power-up capsules.
    var shortCode: String {
        switch self {
        case .widerPaddle:
            return "W"
        case .slowerBall:
            return "S"
        case .extraLife:
            return "+1"
        case .multiBall:
            return "M"
        case .scoreMultiplier:
            return "2x"
        case .fireBall:
            return "F"
        }
    }

    /// Supplies the SwiftUI color used by menus and matching SpriteKit nodes.
    var color: Color {
        switch self {
        case .widerPaddle:
            return Color(red: 0.35, green: 0.86, blue: 1.0)
        case .slowerBall:
            return Color(red: 0.36, green: 0.88, blue: 0.66)
        case .extraLife:
            return Color(red: 0.95, green: 0.34, blue: 0.62)
        case .multiBall:
            return Color(red: 0.64, green: 0.42, blue: 0.94)
        case .scoreMultiplier:
            return Color(red: 1.0, green: 0.86, blue: 0.25)
        case .fireBall:
            return Color(red: 1.0, green: 0.48, blue: 0.18)
        }
    }
}
