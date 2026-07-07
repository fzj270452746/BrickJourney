import SpriteKit

/// 表示带有霓虹发光效果的弹跳小球。
final class BallNode: SKShapeNode {
    var isFireBall = false {
        didSet { updateFireState() }
    }

    /// 创建带稳定反弹物理行为的圆形小球。
    init(radius: CGFloat) {
        super.init()
        path = CGPath(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2), transform: nil)
        fillColor = SKColor(red: 0.93, green: 0.99, blue: 1.0, alpha: 1.0)
        strokeColor = SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 1.0)
        lineWidth = 2
        glowWidth = 5
        configurePhysics(radius: radius)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// 使用随机归一化向上向量发射小球。
    func launch(speed: CGFloat) {
        let xVelocity = CGFloat.random(in: -0.55...0.55)
        let vector = CGVector(dx: xVelocity, dy: 1.0).normalized
        physicsBody?.velocity = CGVector(dx: vector.dx * speed, dy: vector.dy * speed)
    }

    /// 保持目标球速并避免长时间水平或垂直循环。
    func normalizeVelocity(targetSpeed: CGFloat) {
        guard let body = physicsBody else { return }
        var velocity = body.velocity
        if abs(velocity.dx) < targetSpeed * 0.18 {
            velocity.dx = (velocity.dx >= 0 ? 1 : -1) * targetSpeed * 0.22
        }
        if abs(velocity.dy) < targetSpeed * 0.22 {
            velocity.dy = (velocity.dy >= 0 ? 1 : -1) * targetSpeed * 0.26
        }
        let normalized = velocity.normalized
        body.velocity = CGVector(dx: normalized.dx * targetSpeed, dy: normalized.dy * targetSpeed)
    }

    /// 配置小球的物理碰撞体。
    private func configurePhysics(radius: CGFloat) {
        physicsBody = SKPhysicsBody(circleOfRadius: radius)
        physicsBody?.isDynamic = true
        physicsBody?.allowsRotation = false
        physicsBody?.affectedByGravity = false
        physicsBody?.categoryBitMask = PhysicsCategory.ball
        physicsBody?.collisionBitMask = PhysicsCategory.wall | PhysicsCategory.paddle | PhysicsCategory.tile
        physicsBody?.contactTestBitMask = PhysicsCategory.tile | PhysicsCategory.paddle | PhysicsCategory.bottom
        physicsBody?.restitution = 1.0
        physicsBody?.friction = 0
        physicsBody?.linearDamping = 0
    }

    /// 根据火球道具状态更新视觉效果。
    private func updateFireState() {
        fillColor = isFireBall ? SKColor(red: 1.0, green: 0.48, blue: 0.18, alpha: 1.0) : SKColor(red: 0.93, green: 0.99, blue: 1.0, alpha: 1.0)
        strokeColor = isFireBall ? SKColor(red: 1.0, green: 0.82, blue: 0.28, alpha: 1.0) : SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 1.0)
        glowWidth = isFireBall ? 9 : 5
    }
}

extension CGVector {
    /// 返回用于速度计算的安全归一化向量。
    var normalized: CGVector {
        let length = sqrt(dx * dx + dy * dy)
        guard length > 0 else { return CGVector(dx: 0, dy: 1) }
        return CGVector(dx: dx / length, dy: dy / length)
    }
}
