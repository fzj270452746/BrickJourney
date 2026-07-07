import SwiftUI

/// 描述不依赖外部素材的中国麻将牌类型。
enum MahjongTileType: CaseIterable, Identifiable {
    case bamboo(Int)
    case dot(Int)
    case character(Int)
    case wind(String)
    case dragon(String)
    case flower(String)

    var id: String { code }

    /// 返回用于关卡随机生成的均衡牌面集合。
    static var allCases: [MahjongTileType] {
        let numbers = Array(1...9)
        let bamboo = numbers.map { MahjongTileType.bamboo($0) }
        let dots = numbers.map { MahjongTileType.dot($0) }
        let characters = numbers.map { MahjongTileType.character($0) }
        let winds = ["N", "E", "S", "W"].map { MahjongTileType.wind($0) }
        let dragons = ["Red", "Green", "White"].map { MahjongTileType.dragon($0) }
        let flowers = ["Plum", "Orchid", "Bamboo", "Chrys"].map { MahjongTileType.flower($0) }
        return bamboo + dots + characters + winds + dragons + flowers
    }

    /// 提供绘制在牌面中央的中文麻将标记。
    var symbol: String {
        switch self {
        case .bamboo(let value):
            return "\(value)条"
        case .dot(let value):
            return "\(value)筒"
        case .character(let value):
            return "\(value)万"
        case .wind(let value):
            return ["N": "北", "E": "东", "S": "南", "W": "西"][value] ?? value
        case .dragon(let value):
            return ["Red": "中", "Green": "发", "White": "白"][value] ?? String(value.prefix(1))
        case .flower(let value):
            return ["Plum": "梅", "Orchid": "兰", "Bamboo": "竹", "Chrys": "菊"][value] ?? String(value.prefix(1))
        }
    }

    /// 提供用于内部标签和调试名称的英文牌面编码。
    var code: String {
        switch self {
        case .bamboo(let value):
            return "Bamboo \(value)"
        case .dot(let value):
            return "Dot \(value)"
        case .character(let value):
            return "Character \(value)"
        case .wind(let value):
            return "\(value) Wind"
        case .dragon(let value):
            return "\(value) Dragon"
        case .flower(let value):
            return "\(value) Flower"
        }
    }

    /// 返回该牌被击碎时的基础分数。
    var scoreValue: Int {
        switch self {
        case .bamboo(let value), .dot(let value), .character(let value):
            return value * 10
        case .wind(let value):
            return ["N": 100, "E": 120, "S": 140, "W": 160][value] ?? 100
        case .dragon:
            return 200
        case .flower:
            return 300
        }
    }

    /// 提供牌面符号使用的麻将风格强调色。
    var accentColor: Color {
        switch self {
        case .bamboo:
            return Color(red: 0.12, green: 0.62, blue: 0.34)
        case .dot:
            return Color(red: 0.16, green: 0.46, blue: 0.88)
        case .character:
            return Color(red: 0.86, green: 0.24, blue: 0.22)
        case .wind:
            return Color(red: 0.56, green: 0.38, blue: 0.88)
        case .dragon:
            return Color(red: 0.95, green: 0.46, blue: 0.14)
        case .flower:
            return Color(red: 0.92, green: 0.28, blue: 0.62)
        }
    }
}
