import SpriteKit
import SwiftUI

/// 绘制并管理可击碎的中国麻将风格砖块。
final class TileNode: SKNode {
    let tileType: MahjongTileType
    private(set) var durability: Int
    private let size: CGSize
    private let bodyNode: SKShapeNode
    private let symbolNode: SKLabelNode
    private let durabilityNode: SKLabelNode

    var scoreValue: Int { tileType.scoreValue }
    var isDestroyed: Bool { durability <= 0 }

    /// 创建带有立体边缘和中文牌面的麻将砖块。
    init(tileType: MahjongTileType, size: CGSize, durability: Int) {
        self.tileType = tileType
        self.size = size
        self.durability = durability
        bodyNode = SKShapeNode(rectOf: size, cornerRadius: 8)
        symbolNode = SKLabelNode(fontNamed: "PingFangSC-Semibold")
        durabilityNode = SKLabelNode(fontNamed: "AvenirNext-Bold")
        super.init()
        name = "tile"
        configureVisuals()
        configurePhysics()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 应用伤害并返回砖块是否需要被移除。
    func applyDamage(_ amount: Int) -> Bool {
        durability -= amount
        run(SKAction.sequence([
            SKAction.scale(to: 1.08, duration: 0.05),
            SKAction.scale(to: 1.0, duration: 0.08)
        ]))

        if durability > 0 {
            updateDurabilityLabel()
            bodyNode.strokeColor = .systemOrange
            return false
        }
        return true
    }

    /// 创建与牌面强调色一致的击碎粒子。
    func makeBreakEmitter() -> SKEmitterNode {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = 160
        emitter.numParticlesToEmit = 28
        emitter.particleLifetime = 0.45
        emitter.particleSpeed = 120
        emitter.particleSpeedRange = 70
        emitter.emissionAngleRange = CGFloat.pi * 2
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -1.8
        emitter.particleScale = 0.08
        emitter.particleScaleRange = 0.04
        emitter.particleColor = SKColor(tileType.accentColor)
        emitter.particleBlendMode = .add
        return emitter
    }

    /// 配置麻将牌的立体牌身、中文牌面和耐久角标。
    private func configureVisuals() {
        let shadow = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height), cornerRadius: 9)
        shadow.fillColor = .black.withAlphaComponent(0.22)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 3, y: -4)
        shadow.zPosition = 0
        addChild(shadow)

        let side = SKShapeNode(rectOf: size, cornerRadius: 9)
        side.fillColor = SKColor(red: 0.43, green: 0.72, blue: 0.55, alpha: 1.0)
        side.strokeColor = .clear
        side.position = CGPoint(x: 2.5, y: -2.5)
        side.zPosition = 0.5
        addChild(side)

        bodyNode.fillColor = SKColor(red: 0.98, green: 0.95, blue: 0.84, alpha: 1.0)
        bodyNode.strokeColor = SKColor(red: 0.20, green: 0.43, blue: 0.28, alpha: 1.0)
        bodyNode.lineWidth = 1.4
        bodyNode.zPosition = 1
        addChild(bodyNode)

        let innerFrame = SKShapeNode(rectOf: CGSize(width: size.width * 0.78, height: size.height * 0.72), cornerRadius: 5)
        innerFrame.fillColor = .clear
        innerFrame.strokeColor = SKColor(red: 0.16, green: 0.38, blue: 0.24, alpha: 0.32)
        innerFrame.lineWidth = 1
        innerFrame.zPosition = 2
        addChild(innerFrame)

        let highlight = SKShapeNode(rectOf: CGSize(width: size.width * 0.66, height: 3), cornerRadius: 1.5)
        highlight.fillColor = .white.withAlphaComponent(0.65)
        highlight.strokeColor = .clear
        highlight.position = CGPoint(x: -size.width * 0.03, y: size.height * 0.36)
        highlight.zPosition = 2
        addChild(highlight)

        symbolNode.text = tileType.symbol
        symbolNode.fontColor = SKColor(tileType.accentColor)
        symbolNode.fontSize = symbolFontSize
        symbolNode.verticalAlignmentMode = .center
        symbolNode.horizontalAlignmentMode = .center
        symbolNode.zPosition = 3
        addChild(symbolNode)

        addTileFacePattern()

        durabilityNode.fontColor = .white
        durabilityNode.fontSize = 9
        durabilityNode.verticalAlignmentMode = .center
        durabilityNode.horizontalAlignmentMode = .center
        durabilityNode.position = CGPoint(x: size.width * 0.34, y: size.height * 0.28)
        durabilityNode.zPosition = 4
        addChild(durabilityNode)
        updateDurabilityLabel()
    }

    /// 配置被小球击中的静态物理体。
    private func configurePhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.tile
        physicsBody?.collisionBitMask = PhysicsCategory.ball
        physicsBody?.contactTestBitMask = PhysicsCategory.ball
        physicsBody?.restitution = 1.0
        physicsBody?.friction = 0
    }

    /// 刷新高耐久砖块的右上角标。
    private func updateDurabilityLabel() {
        durabilityNode.text = durability > 1 ? "\(durability)" : ""
        durabilityNode.isHidden = durability <= 1
    }

    /// 根据牌型绘制更接近中国麻将的牌面纹样。
    private func addTileFacePattern() {
        switch tileType {
        case .dot(let value):
            addDotPattern(count: value)
            symbolNode.isHidden = true
        case .bamboo(let value):
            addBambooPattern(count: value)
            symbolNode.isHidden = true
        case .character:
            symbolNode.fontSize = min(size.width, size.height) * 0.40
            symbolNode.position = CGPoint(x: 0, y: 0)
        case .wind, .dragon, .flower:
            symbolNode.fontSize = min(size.width, size.height) * 0.50
            symbolNode.position = CGPoint(x: 0, y: 0)
        }
    }

    /// 绘制筒子牌的圆形点阵。
    private func addDotPattern(count: Int) {
        for position in patternPositions(count: count) {
            let dot = SKShapeNode(circleOfRadius: size.width * 0.055)
            dot.fillColor = SKColor(tileType.accentColor)
            dot.strokeColor = SKColor(red: 0.10, green: 0.22, blue: 0.16, alpha: 0.75)
            dot.lineWidth = 0.8
            dot.position = position
            dot.zPosition = 3
            addChild(dot)
        }
    }

    /// 绘制条子牌的竹节纹样。
    private func addBambooPattern(count: Int) {
        for position in patternPositions(count: count) {
            let bamboo = SKShapeNode(rectOf: CGSize(width: size.width * 0.055, height: size.height * 0.18), cornerRadius: size.width * 0.025)
            bamboo.fillColor = SKColor(tileType.accentColor)
            bamboo.strokeColor = SKColor(red: 0.04, green: 0.30, blue: 0.12, alpha: 0.75)
            bamboo.lineWidth = 0.7
            bamboo.position = position
            bamboo.zPosition = 3
            addChild(bamboo)

            let joint = SKShapeNode(rectOf: CGSize(width: size.width * 0.085, height: 1.4), cornerRadius: 0.7)
            joint.fillColor = .white.withAlphaComponent(0.55)
            joint.strokeColor = .clear
            joint.position = position
            joint.zPosition = 4
            addChild(joint)
        }
    }

    /// 生成一到九张麻将基础牌面的紧凑布局位置。
    private func patternPositions(count: Int) -> [CGPoint] {
        let left = -size.width * 0.18
        let center: CGFloat = 0
        let right = size.width * 0.18
        let top = size.height * 0.18
        let middle: CGFloat = 0
        let bottom = -size.height * 0.14

        switch count {
        case 1:
            return [CGPoint(x: center, y: middle)]
        case 2:
            return [CGPoint(x: left, y: top), CGPoint(x: right, y: bottom)]
        case 3:
            return [CGPoint(x: left, y: top), CGPoint(x: center, y: middle), CGPoint(x: right, y: bottom)]
        case 4:
            return [CGPoint(x: left, y: top), CGPoint(x: right, y: top), CGPoint(x: left, y: bottom), CGPoint(x: right, y: bottom)]
        case 5:
            return patternPositions(count: 4) + [CGPoint(x: center, y: middle)]
        case 6:
            return [left, right].flatMap { x in [top, middle, bottom].map { CGPoint(x: x, y: $0) } }
        case 7:
            return patternPositions(count: 6) + [CGPoint(x: center, y: top)]
        case 8:
            return patternPositions(count: 6) + [CGPoint(x: center, y: top), CGPoint(x: center, y: bottom)]
        default:
            return [left, center, right].flatMap { x in [top, middle, bottom].map { CGPoint(x: x, y: $0) } }
        }
    }

    /// 根据牌型返回主符号的默认字号。
    private var symbolFontSize: CGFloat {
        min(size.width, size.height) * 0.34
    }
}
