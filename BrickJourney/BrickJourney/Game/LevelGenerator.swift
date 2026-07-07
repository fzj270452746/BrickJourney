import CoreGraphics

/// Generates visually balanced randomized mahjong tile formations for each level.
struct LevelGenerator {
    private let columns = 8
    private let rows = 7

    /// 创建带有难度缩放球速、耐久和道具概率的新关卡。
    func generate(level: Int) -> LevelData {
        let formation = Formation.allCases.randomElement() ?? .wall
        var tiles: [TileData] = []

        for row in 0..<rows {
            for column in 0..<columns where shouldPlaceTile(formation: formation, row: row, column: column, level: level) {
                let type = MahjongTileType.allCases.randomElement() ?? .bamboo(1)
                let durability = durabilityFor(type: type, row: row, level: level)
                tiles.append(TileData(type: type, row: row, column: column, durability: durability))
            }
        }

        if tiles.count < 18 {
            tiles.append(contentsOf: fillerTiles(existing: tiles.count, level: level))
        }

        let speed = min(CGFloat(300 + level * 18), 560)
        let powerUpChance = max(0.11, 0.25 - Double(level) * 0.012)
        return LevelData(level: level, tiles: tiles, startingBallSpeed: speed, powerUpChance: powerUpChance, formationName: formation.title)
    }

    /// Determines whether a tile appears at the supplied grid coordinate.
    private func shouldPlaceTile(formation: Formation, row: Int, column: Int, level: Int) -> Bool {
        let center = Double(columns - 1) / 2.0
        let distance = abs(Double(column) - center)

        switch formation {
        case .wall:
            return row < min(rows, 4 + level / 2)
        case .pyramid:
            return distance <= Double(row) * 0.75 + 0.5
        case .wave:
            let wave = Int(round((sin(Double(column) * 0.9) + 1.0) * 2.2))
            return abs(row - wave) <= 1 || (level > 3 && row == rows - 1 && column % 2 == 0)
        case .diagonal:
            return abs(row - column % rows) <= 1 || abs(row - (columns - 1 - column) % rows) == 0
        case .clusters:
            let leftCluster = row < 3 && column < 3
            let rightCluster = row > 2 && column > 4
            let middle = (row == 2 || row == 3) && (column == 3 || column == 4)
            return leftCluster || rightCluster || middle || Bool.random() && row < 5
        case .ring:
            let edge = row == 0 || row == rows - 1 || column == 0 || column == columns - 1
            let innerAccent = (row == 2 || row == 4) && (column == 2 || column == 5)
            return edge || innerAccent
        case .mixed:
            let stripe = (row + column + level) % 3 == 0
            let anchor = row == 0 || row == rows - 1 || column == 1 || column == columns - 2
            return stripe || anchor && Bool.random()
        }
    }

    /// Scales durability by level and tile value while keeping early play approachable.
    private func durabilityFor(type: MahjongTileType, row: Int, level: Int) -> Int {
        let highValueBonus = type.scoreValue >= 200 ? 1 : 0
        let levelBonus = level >= 3 && row < 2 ? 1 : 0
        let lateBonus = level >= 6 && Bool.random() ? 1 : 0
        return min(1 + highValueBonus + levelBonus + lateBonus, 4)
    }

    /// Adds filler tiles when a random pattern would otherwise be too sparse.
    private func fillerTiles(existing: Int, level: Int) -> [TileData] {
        let needed = max(0, 18 - existing)
        return (0..<needed).map { index in
            let type = MahjongTileType.allCases.randomElement() ?? .dot(1)
            return TileData(type: type, row: index / columns, column: index % columns, durability: durabilityFor(type: type, row: index / columns, level: level))
        }
    }
}

private extension LevelGenerator {
    /// Names the supported randomized formation families.
    enum Formation: CaseIterable {
        case wall
        case pyramid
        case wave
        case diagonal
        case clusters
        case ring
        case mixed

        var title: String {
            switch self {
            case .wall:
                return "Tile Wall"
            case .pyramid:
                return "Pyramid"
            case .wave:
                return "Wave"
            case .diagonal:
                return "Cross Lines"
            case .clusters:
                return "Clusters"
            case .ring:
                return "Ring"
            case .mixed:
                return "Mixed Pattern"
            }
        }
    }
}
