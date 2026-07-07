import SpriteKit

/// 表示玩家在底部控制的霓虹挡条。
final class PaddleNode: SKShapeNode {
    private(set) var baseSize: CGSize

    /// 创建带有霓虹描边的圆角挡条。
    init(size: CGSize) {
        baseSize = size
        super.init()
        path = CGPath(roundedRect: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height), cornerWidth: size.height / 2, cornerHeight: size.height / 2, transform: nil)
        fillColor = SKColor(red: 0.08, green: 0.12, blue: 0.24, alpha: 0.92)
        strokeColor = SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 1.0)
        lineWidth = 2.4
        glowWidth = 4
        configurePhysics(size: size)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 平滑移动挡条并限制在可玩区域内。
    func move(to xPosition: CGFloat, sceneWidth: CGFloat) {
        let halfWidth = frame.width / 2
        let clampedX = min(max(xPosition, halfWidth + 12), sceneWidth - halfWidth - 12)
        position.x = clampedX
    }

    /// 道具生效时临时加宽挡条。
    func setWide(_ isWide: Bool) {
        xScale = isWide ? 1.45 : 1.0
        physicsBody = nil
        configurePhysics(size: CGSize(width: baseSize.width * xScale, height: baseSize.height))
    }

    /// 配置挡条的物理碰撞体。
    private func configurePhysics(size: CGSize) {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.paddle
        physicsBody?.collisionBitMask = PhysicsCategory.ball
        physicsBody?.contactTestBitMask = PhysicsCategory.ball | PhysicsCategory.powerUp
        physicsBody?.restitution = 1.05
        physicsBody?.friction = 0
    }
}
