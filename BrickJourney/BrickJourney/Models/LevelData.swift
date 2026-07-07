import CoreGraphics
import Foundation

/// Stores a generated level layout and the tuning values used by the SpriteKit scene.
struct LevelData {
    let level: Int
    let tiles: [TileData]
    let startingBallSpeed: CGFloat
    let powerUpChance: Double
    let formationName: String
}

/// Represents one generated mahjong-style tile before it is turned into an SKNode.
struct TileData: Identifiable {
    let id = UUID()
    let type: MahjongTileType
    let row: Int
    let column: Int
    let durability: Int
}
