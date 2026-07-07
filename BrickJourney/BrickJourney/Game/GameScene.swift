import SpriteKit
import SwiftUI

/// Runs the core brick breaker gameplay, physics, collisions, particles, and arcade power-ups.
final class GameScene: SKScene, SKPhysicsContactDelegate {
    private let gameState: GameState
    private let settings: SettingsManager
    private let levelGenerator = LevelGenerator()
    private var levelData: LevelData
    private var paddle: PaddleNode?
    private var balls: [BallNode] = []
    private var targetBallSpeed: CGFloat = 320
    private var lastTileHitTime: TimeInterval = 0
    private var comboCount = 0
    private var scoreMultiplier = 1
    private var powerUpChance = 0.22
    private var isCompletingLevel = false
    private var lastElapsedRefreshTime: TimeInterval = 0
    private var hasReportedGameOver = false

    /// 当前局所采用的玩法模式。
    private var mode: GameMode { gameState.mode }

    /// Creates a SpriteKit game scene connected to shared SwiftUI state.
    init(size: CGSize, gameState: GameState, settings: SettingsManager) {
        self.gameState = gameState
        self.settings = settings
        self.levelData = levelGenerator.generate(level: gameState.level)
        super.init(size: size)
        scaleMode = .resizeFill
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Prepares physics, level tiles, paddle, and the initial ball.
    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.03, green: 0.04, blue: 0.13, alpha: 1.0)
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self
        targetBallSpeed = levelData.startingBallSpeed
        powerUpChance = levelData.powerUpChance
        addBackground()
        addBoundaries()
        addPaddle()
        addTiles()
        resetBalls()
        startTileDescentIfNeeded()
    }

    /// Keeps gameplay paused while SwiftUI shows non-playing screens.
    override func update(_ currentTime: TimeInterval) {
        isPaused = gameState.screen != .playing
        reportGameOverFeedbackIfNeeded()
        guard gameState.screen == .playing else { return }
        refreshGameDuration(currentTime)
        checkTimeLimit()
        balls.forEach { $0.normalizeVelocity(targetSpeed: targetBallSpeed) }
        handleLostBalls()
        cleanupPowerUps()
    }

    /// 限时模式到点后结束本局。
    private func checkTimeLimit() {
        guard gameState.isTimeExpired else { return }
        balls.forEach { $0.removeFromParent() }
        balls.removeAll()
        gameState.endGame()
    }

    /// 无论因何进入游戏结束，仅播放一次结束反馈。
    private func reportGameOverFeedbackIfNeeded() {
        guard gameState.screen == .gameOver, hasReportedGameOver == false else { return }
        hasReportedGameOver = true
        SoundManager.shared.playEffect(.gameOver, settings: settings)
        SoundManager.shared.stopMusic()
        HapticsManager.shared.notify(.error, settings: settings)
    }

    /// Handles drag movement for responsive paddle control.
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, gameState.screen == .playing else { return }
        let location = touch.location(in: self)
        paddle?.move(to: location.x, sceneWidth: size.width)
    }

    /// Handles first touch movement as a paddle reposition action.
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesMoved(touches, with: event)
    }

    /// Routes SpriteKit physics contacts to gameplay handlers.
    func didBegin(_ contact: SKPhysicsContact) {
        let categories = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask

        if categories == (PhysicsCategory.ball | PhysicsCategory.tile) {
            handleBallTileContact(contact)
        } else if categories == (PhysicsCategory.ball | PhysicsCategory.paddle) {
            handleBallPaddleContact(contact)
        } else if categories == (PhysicsCategory.powerUp | PhysicsCategory.paddle) {
            handlePowerUpPaddleContact(contact)
        }
    }

    /// 添加蓝紫霓虹风格的层次背景。
    private func addBackground() {
        let gradient = SKShapeNode(rect: CGRect(origin: .zero, size: size))
        gradient.fillColor = SKColor(red: 0.04, green: 0.05, blue: 0.15, alpha: 1.0)
        gradient.strokeColor = .clear
        gradient.zPosition = -10
        addChild(gradient)

        addNeonRibbons()
        addMahjongWatermarks()
        addDiamondStars()
    }

    /// 添加几条柔和的霓虹曲线，替代原来的圆形光斑。
    private func addNeonRibbons() {
        let ribbonColors = [
            SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 0.22),
            SKColor(red: 0.74, green: 0.52, blue: 1.0, alpha: 0.18),
            SKColor(red: 1.0, green: 0.72, blue: 0.34, alpha: 0.12)
        ]

        for index in 0..<3 {
            let path = CGMutablePath()
            let y = size.height * (0.20 + CGFloat(index) * 0.24)
            path.move(to: CGPoint(x: -size.width * 0.12, y: y))
            path.addCurve(
                to: CGPoint(x: size.width * 1.12, y: y + size.height * 0.08),
                control1: CGPoint(x: size.width * 0.25, y: y + size.height * 0.18),
                control2: CGPoint(x: size.width * 0.70, y: y - size.height * 0.16)
            )

            let ribbon = SKShapeNode(path: path)
            ribbon.strokeColor = ribbonColors[index]
            ribbon.lineWidth = 2.2
            ribbon.glowWidth = 8
            ribbon.lineCap = .round
            ribbon.zPosition = -9.4
            addChild(ribbon)
        }
    }

    /// 添加半透明麻将牌轮廓暗纹，强化主题但不干扰主体玩法。
    private func addMahjongWatermarks() {
        let tileSize = CGSize(width: 34, height: 46)
        let positions = [
            CGPoint(x: size.width * 0.16, y: size.height * 0.72),
            CGPoint(x: size.width * 0.84, y: size.height * 0.64),
            CGPoint(x: size.width * 0.24, y: size.height * 0.34),
            CGPoint(x: size.width * 0.76, y: size.height * 0.25)
        ]

        for (index, position) in positions.enumerated() {
            let tile = SKShapeNode(rectOf: tileSize, cornerRadius: 8)
            tile.fillColor = SKColor(red: 0.16, green: 0.20, blue: 0.38, alpha: 0.10)
            tile.strokeColor = index.isMultiple(of: 2)
                ? SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 0.18)
                : SKColor(red: 0.74, green: 0.52, blue: 1.0, alpha: 0.16)
            tile.lineWidth = 1.2
            tile.glowWidth = 3
            tile.position = position
            tile.zRotation = [-0.22, 0.18, 0.28, -0.16][index]
            tile.zPosition = -9.2
            addChild(tile)

            let inner = SKShapeNode(rectOf: CGSize(width: tileSize.width * 0.68, height: tileSize.height * 0.66), cornerRadius: 4)
            inner.fillColor = .clear
            inner.strokeColor = SKColor.white.withAlphaComponent(0.08)
            inner.lineWidth = 0.8
            inner.zPosition = -9.1
            tile.addChild(inner)
        }
    }

    /// 添加菱形星芒和细小刻线，营造更精致的空间感。
    private func addDiamondStars() {
        for index in 0..<18 {
            let side = CGFloat.random(in: 4...8)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: side))
            path.addLine(to: CGPoint(x: side * 0.72, y: 0))
            path.addLine(to: CGPoint(x: 0, y: -side))
            path.addLine(to: CGPoint(x: -side * 0.72, y: 0))
            path.closeSubpath()

            let star = SKShapeNode(path: path)
            star.fillColor = [
                SKColor(red: 0.44, green: 0.90, blue: 1.0, alpha: 0.18),
                SKColor(red: 0.74, green: 0.52, blue: 1.0, alpha: 0.16),
                SKColor(red: 1.0, green: 0.78, blue: 0.36, alpha: 0.14)
            ].randomElement() ?? SKColor.white.withAlphaComponent(0.14)
            star.strokeColor = .clear
            star.position = CGPoint(
                x: CGFloat.random(in: 18...size.width - 18),
                y: CGFloat(index) / 18.0 * size.height + CGFloat.random(in: -16...16)
            )
            star.zRotation = CGFloat.random(in: -0.6...0.6)
            star.zPosition = -9
            addChild(star)
        }
    }

    /// Adds top and side walls while leaving the bottom open for life loss.
    private func addBoundaries() {
        addWall(from: CGPoint(x: 0, y: size.height - 1), to: CGPoint(x: size.width, y: size.height - 1))
        addWall(from: CGPoint(x: 1, y: 0), to: CGPoint(x: 1, y: size.height))
        addWall(from: CGPoint(x: size.width - 1, y: 0), to: CGPoint(x: size.width - 1, y: size.height))
    }

    /// Adds one static wall segment to the physics world.
    private func addWall(from start: CGPoint, to end: CGPoint) {
        let wall = SKNode()
        wall.physicsBody = SKPhysicsBody(edgeFrom: start, to: end)
        wall.physicsBody?.categoryBitMask = PhysicsCategory.wall
        wall.physicsBody?.collisionBitMask = PhysicsCategory.ball
        wall.physicsBody?.contactTestBitMask = PhysicsCategory.none
        addChild(wall)
    }

    /// Adds the player paddle above the bottom safe interaction area.
    private func addPaddle() {
        let paddleSize = CGSize(width: min(size.width * 0.28, 120), height: 18)
        let paddle = PaddleNode(size: paddleSize)
        paddle.position = CGPoint(x: size.width / 2, y: 82)
        paddle.zPosition = 5
        self.paddle = paddle
        addChild(paddle)
    }

    /// 根据 HUD 和挡板安全区放置当前 levelData 的麻将砖块阵列。
    private func addTiles() {
        let columns = 8
        let maxRow = CGFloat(levelData.tiles.map(\.row).max() ?? 0)
        let hudReservedHeight = min(max(size.height * 0.22, 210), 250)
        let topCenterY = size.height - hudReservedHeight
        let paddleSafeY = (paddle?.position.y ?? 82) + 130
        let availableTileHeight = max(topCenterY - paddleSafeY, 140)
        let verticalSpacingLimit = max(maxRow > 0 ? availableTileHeight / maxRow : 56, 36)
        let horizontalTileWidth = min((size.width - 44) / CGFloat(columns), 42)
        let verticalTileWidth = max((verticalSpacingLimit - 5) / 1.16, 26)
        let tileWidth = min(horizontalTileWidth, verticalTileWidth)
        let tileSize = CGSize(width: tileWidth, height: tileWidth * 1.16)
        let spacingX = tileSize.width + 5
        let spacingY = max(tileSize.height + 4, min(tileSize.height + 7, verticalSpacingLimit))
        let totalWidth = CGFloat(columns - 1) * spacingX
        let startX = (size.width - totalWidth) / 2
        let startY = topCenterY

        for tileData in levelData.tiles {
            let tile = TileNode(tileType: tileData.type, size: tileSize, durability: tileData.durability)
            tile.position = CGPoint(
                x: startX + CGFloat(tileData.column) * spacingX,
                y: startY - CGFloat(tileData.row) * spacingY
            )
            tile.zPosition = 3
            addChild(tile)
        }
    }

    /// Removes current balls and launches a fresh starter ball.
    private func resetBalls() {
        balls.forEach { $0.removeFromParent() }
        balls.removeAll()
        spawnBall(at: CGPoint(x: size.width / 2, y: 122), speed: targetBallSpeed)
    }

    /// Creates and launches a new ball at the supplied position.
    private func spawnBall(at position: CGPoint, speed: CGFloat) {
        let ball = BallNode(radius: 8)
        ball.position = position
        ball.zPosition = 6
        addChild(ball)
        ball.launch(speed: speed)
        balls.append(ball)
    }

    /// Applies damage, score, combo, drops, and completion checks when a ball hits a tile.
    private func handleBallTileContact(_ contact: SKPhysicsContact) {
        guard let tile = node(from: contact, category: PhysicsCategory.tile) as? TileNode,
              let ball = node(from: contact, category: PhysicsCategory.ball) as? BallNode else { return }

        let damage = ball.isFireBall ? 2 : 1
        let destroyed = tile.applyDamage(damage)
        if destroyed {
            destroy(tile: tile, at: contact.contactPoint)
        } else {
            SoundManager.shared.playEffect(.tile, settings: settings)
        }
    }

    /// Adjusts bounce angle from the paddle based on hit position.
    private func handleBallPaddleContact(_ contact: SKPhysicsContact) {
        guard let ball = node(from: contact, category: PhysicsCategory.ball) as? BallNode,
              let paddle = paddle else { return }
        let offset = (ball.position.x - paddle.position.x) / max(paddle.frame.width / 2, 1)
        let dx = max(min(offset, 0.9), -0.9) * targetBallSpeed * 0.85
        let dy = sqrt(max(targetBallSpeed * targetBallSpeed - dx * dx, 0))
        ball.physicsBody?.velocity = CGVector(dx: dx, dy: abs(dy))
    }

    /// Collects a falling power-up when it touches the paddle.
    private func handlePowerUpPaddleContact(_ contact: SKPhysicsContact) {
        guard let powerUp = node(from: contact, category: PhysicsCategory.powerUp) as? PowerUpNode else { return }
        apply(powerUp: powerUp.type)
        showCollectionBurst(at: powerUp.position, color: SKColor(powerUp.type.color))
        powerUp.removeFromParent()
        SoundManager.shared.playEffect(.powerUp, settings: settings)
        HapticsManager.shared.impact(.medium, settings: settings)
    }

    /// Removes a destroyed tile and creates scoring effects.
    private func destroy(tile: TileNode, at point: CGPoint) {
        let now = CACurrentMediaTime()
        comboCount = now - lastTileHitTime < 1.35 ? comboCount + 1 : 1
        lastTileHitTime = now
        gameState.registerCombo(comboCount)

        let comboMultiplier = 1 + min(comboCount - 1, 5)
        let earned = tile.scoreValue * comboMultiplier * scoreMultiplier * mode.scoreMultiplier
        gameState.addScore(earned)
        showScorePopup("+\(earned)", at: tile.position)

        let emitter = tile.makeBreakEmitter()
        emitter.position = tile.position
        addChild(emitter)
        emitter.run(SKAction.sequence([SKAction.wait(forDuration: 0.7), SKAction.removeFromParent()]))

        maybeDropPowerUp(from: tile)
        if tile.scoreValue >= 200 {
            shakeScreen()
        }

        tile.removeFromParent()
        targetBallSpeed = min(targetBallSpeed + 5, 720)
        SoundManager.shared.playEffect(.tile, settings: settings)
        HapticsManager.shared.impact(.light, settings: settings)
        checkLevelCompletion()
    }

    /// Randomly drops a power-up from a destroyed tile.
    private func maybeDropPowerUp(from tile: TileNode) {
        guard Double.random(in: 0...1) < powerUpChance else { return }
        let type = PowerUpType.allCases.randomElement() ?? .widerPaddle
        let node = PowerUpNode(type: type)
        node.position = tile.position
        node.zPosition = 4
        addChild(node)
    }

    /// Applies a collected power-up and schedules temporary effects.
    private func apply(powerUp: PowerUpType) {
        gameState.showPowerUp(powerUp.title)
        switch powerUp {
        case .widerPaddle:
            paddle?.setWide(true)
            run(.sequence([.wait(forDuration: 9), .run { [weak self] in self?.paddle?.setWide(false) }]))
        case .slowerBall:
            targetBallSpeed = max(targetBallSpeed * 0.78, 260)
        case .extraLife:
            gameState.addLife()
        case .multiBall:
            let seeds = balls.map(\.position)
            for seed in seeds.prefix(2) {
                spawnBall(at: seed, speed: targetBallSpeed)
            }
        case .scoreMultiplier:
            scoreMultiplier = 2
            run(.sequence([.wait(forDuration: 10), .run { [weak self] in self?.scoreMultiplier = 1 }]))
        case .fireBall:
            balls.forEach { $0.isFireBall = true }
            run(.sequence([.wait(forDuration: 8), .run { [weak self] in self?.balls.forEach { $0.isFireBall = false } }]))
        }
    }

    /// Shows animated score text above a destroyed tile.
    private func showScorePopup(_ text: String, at position: CGPoint) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = text
        label.fontSize = 18
        label.fontColor = .white
        label.position = position
        label.zPosition = 20
        addChild(label)
        label.run(.sequence([
            .group([.moveBy(x: 0, y: 32, duration: 0.55), .fadeOut(withDuration: 0.55)]),
            .removeFromParent()
        ]))
    }

    /// Displays a particle burst when the paddle catches a power-up.
    private func showCollectionBurst(at position: CGPoint, color: SKColor) {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = 120
        emitter.numParticlesToEmit = 20
        emitter.particleLifetime = 0.35
        emitter.particleSpeed = 90
        emitter.emissionAngleRange = CGFloat.pi * 2
        emitter.particleScale = 0.06
        emitter.particleColor = color
        emitter.particleBlendMode = .add
        emitter.position = position
        addChild(emitter)
        emitter.run(.sequence([.wait(forDuration: 0.5), .removeFromParent()]))
    }

    /// Adds a light camera shake for special high-value tile breaks.
    private func shakeScreen() {
        guard action(forKey: "shake") == nil else { return }
        let shake = SKAction.sequence([
            .moveBy(x: 5, y: 0, duration: 0.03),
            .moveBy(x: -10, y: 0, duration: 0.05),
            .moveBy(x: 5, y: 0, duration: 0.03)
        ])
        run(shake, withKey: "shake")
    }

    /// 刷新 HUD 中展示的本局游戏用时。
    private func refreshGameDuration(_ currentTime: TimeInterval) {
        guard currentTime - lastElapsedRefreshTime >= 0.2 else { return }
        lastElapsedRefreshTime = currentTime
        gameState.refreshElapsedTime()
    }

    /// 处理越过下边界的小球：多球模式下仅移除掉落的球；全部落下后按模式扣命或补球。
    private func handleLostBalls() {
        guard gameState.screen == .playing else { return }

        balls.removeAll { ball in
            guard ball.position.y < -30 else { return false }
            ball.removeFromParent()
            return true
        }

        guard balls.isEmpty else { return }

        if mode.hasUnlimitedLives {
            respawnBall()
            return
        }

        SoundManager.shared.playEffect(.lifeLost, settings: settings)
        HapticsManager.shared.impact(.heavy, settings: settings)
        gameState.loseLife()

        // 仍有剩余生命时补发新球，结束反馈由 update 统一处理。
        if gameState.screen == .playing {
            respawnBall()
        }
    }

    /// 在挡板上方补发一颗新球。
    private func respawnBall() {
        paddle?.setWide(false)
        spawnBall(at: CGPoint(x: size.width / 2, y: 122), speed: targetBallSpeed)
    }

    /// Removes missed power-ups below the scene.
    private func cleanupPowerUps() {
        children
            .compactMap { $0 as? PowerUpNode }
            .filter { $0.position.y < -40 }
            .forEach { $0.removeFromParent() }
    }

    /// 清空整屏后按模式推进：原地刷新牌阵，或弹出过关结算页。
    private func checkLevelCompletion() {
        guard isCompletingLevel == false else { return }
        let remainingTiles = children.contains { $0 is TileNode }
        guard remainingTiles == false else { return }

        if mode.regeneratesBoardOnClear {
            regenerateBoardInPlace()
        } else {
            isCompletingLevel = true
            SoundManager.shared.playEffect(.levelComplete, settings: settings)
            HapticsManager.shared.notify(.success, settings: settings)
            showLevelCompleteBurst()
            run(.sequence([.wait(forDuration: 0.8), .run { [weak self] in self?.gameState.completeLevel() }]))
        }
    }

    /// 限时/无尽/禅意模式：不离开对局，原地生成更高难度的新牌阵并加分。
    private func regenerateBoardInPlace() {
        gameState.advanceBoardInPlace()
        levelData = levelGenerator.generate(level: gameState.level)
        powerUpChance = levelData.powerUpChance
        // 保留当前球速带来的手感，同时不低于新关卡的基础球速。
        targetBallSpeed = min(max(targetBallSpeed, levelData.startingBallSpeed), 720)
        addTiles()
        showLevelCompleteBurst()
        SoundManager.shared.playEffect(.levelComplete, settings: settings)
        HapticsManager.shared.notify(.success, settings: settings)
    }

    /// 无尽模式下启动砖块随时间缓慢下落。
    private func startTileDescentIfNeeded() {
        guard mode.hasDescendingTiles else { return }
        let wait = SKAction.wait(forDuration: mode.descentInterval)
        let step = SKAction.run { [weak self] in self?.descendTiles() }
        run(.repeatForever(.sequence([wait, step])), withKey: "tileDescent")
    }

    /// 让全部砖块下移一格，触及挡板上方危险线时判负。
    private func descendTiles() {
        guard gameState.screen == .playing else { return }
        let tiles = children.compactMap { $0 as? TileNode }
        guard tiles.isEmpty == false else { return }

        let delta: CGFloat = 20
        tiles.forEach { $0.run(.moveBy(x: 0, y: -delta, duration: 0.35)) }

        let dangerY = (paddle?.position.y ?? 82) + 46
        if let lowest = tiles.map({ $0.position.y }).min(), lowest - delta <= dangerY {
            balls.forEach { $0.removeFromParent() }
            balls.removeAll()
            removeAction(forKey: "tileDescent")
            gameState.endGame()
        }
    }

    /// Creates a celebratory burst for level completion.
    private func showLevelCompleteBurst() {
        for index in 0..<5 {
            let emitter = SKEmitterNode()
            emitter.particleBirthRate = 180
            emitter.numParticlesToEmit = 36
            emitter.particleLifetime = 0.55
            emitter.particleSpeed = 150
            emitter.emissionAngleRange = CGFloat.pi * 2
            emitter.particleScale = 0.08
            emitter.particleColor = [.cyan, .systemPink, .systemYellow, .systemGreen, .systemOrange][index]
            emitter.particleBlendMode = .add
            emitter.position = CGPoint(x: size.width * CGFloat(index + 1) / 6.0, y: size.height * 0.55)
            addChild(emitter)
            emitter.run(.sequence([.wait(forDuration: 0.8), .removeFromParent()]))
        }
    }

    /// Finds the SpriteKit node attached to a physics body category in a contact.
    private func node(from contact: SKPhysicsContact, category: UInt32) -> SKNode? {
        if contact.bodyA.categoryBitMask == category {
            return contact.bodyA.node
        }
        if contact.bodyB.categoryBitMask == category {
            return contact.bodyB.node
        }
        return nil
    }
}
