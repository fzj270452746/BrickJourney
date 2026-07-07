import SpriteKit
import SwiftUI

/// Displays a falling collectible power-up and its SpriteKit physics body.
final class PowerUpNode: SKNode {
    let type: PowerUpType
    private let size = CGSize(width: 42, height: 26)

    /// Creates a generated capsule marker for a specific power-up type.
    init(type: PowerUpType) {
        self.type = type
        super.init()
        name = "powerUp"
        configureVisuals()
        configurePhysics()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Builds the power-up capsule and text mark.
    private func configureVisuals() {
        let capsule = SKShapeNode(rectOf: size, cornerRadius: size.height / 2)
        capsule.fillColor = SKColor(type.color)
        capsule.strokeColor = .white
        capsule.lineWidth = 2
        capsule.glowWidth = 1
        addChild(capsule)

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = type.shortCode
        label.fontSize = 13
        label.fontColor = .black
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: 0, y: -1)
        addChild(label)
    }

    /// Configures a falling dynamic physics body collected by the paddle.
    private func configurePhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = false
        physicsBody?.velocity = CGVector(dx: 0, dy: -120)
        physicsBody?.categoryBitMask = PhysicsCategory.powerUp
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.contactTestBitMask = PhysicsCategory.paddle
    }
}
