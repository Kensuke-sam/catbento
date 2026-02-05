import SpriteKit

final class KitchenScene: SKScene {
    weak var gameState: GameState?

    private var catNode: SKShapeNode!
    private var bentoNode: SKShapeNode!
    private var sparkleTimer: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0) // warm cream

        setupKitchen()
        setupCat()
        setupBento()
    }

    private func setupKitchen() {
        // Counter / table
        let counter = SKShapeNode(rectOf: CGSize(width: size.width * 0.8, height: 20))
        counter.position = CGPoint(x: size.width / 2, y: size.height * 0.35)
        counter.fillColor = SKColor(red: 0.72, green: 0.53, blue: 0.35, alpha: 1.0)
        counter.strokeColor = SKColor(red: 0.55, green: 0.38, blue: 0.22, alpha: 1.0)
        counter.lineWidth = 2
        addChild(counter)
    }

    private func setupCat() {
        // Cat body (circle)
        catNode = SKShapeNode(circleOfRadius: 40)
        catNode.position = CGPoint(x: size.width * 0.35, y: size.height * 0.35 + 50)
        catNode.fillColor = .white
        catNode.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
        catNode.lineWidth = 2

        // Left ear
        let leftEar = SKShapeNode(path: earPath(flipped: false))
        leftEar.position = CGPoint(x: -25, y: 35)
        leftEar.fillColor = .white
        leftEar.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
        leftEar.lineWidth = 2
        catNode.addChild(leftEar)

        // Right ear
        let rightEar = SKShapeNode(path: earPath(flipped: true))
        rightEar.position = CGPoint(x: 25, y: 35)
        rightEar.fillColor = .white
        rightEar.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
        rightEar.lineWidth = 2
        catNode.addChild(rightEar)

        // Eyes
        let leftEye = SKShapeNode(circleOfRadius: 4)
        leftEye.position = CGPoint(x: -12, y: 5)
        leftEye.fillColor = .black
        leftEye.strokeColor = .clear
        catNode.addChild(leftEye)

        let rightEye = SKShapeNode(circleOfRadius: 4)
        rightEye.position = CGPoint(x: 12, y: 5)
        rightEye.fillColor = .black
        rightEye.strokeColor = .clear
        catNode.addChild(rightEye)

        // Mouth
        let mouth = SKLabelNode(text: "w")
        mouth.fontSize = 14
        mouth.fontColor = SKColor(red: 1.0, green: 0.6, blue: 0.7, alpha: 1.0)
        mouth.position = CGPoint(x: 0, y: -15)
        mouth.fontName = "Helvetica-Bold"
        catNode.addChild(mouth)

        addChild(catNode)

        // Idle bobbing animation
        let bob = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 5, duration: 0.8),
            SKAction.moveBy(x: 0, y: -5, duration: 0.8),
        ])
        catNode.run(SKAction.repeatForever(bob))
    }

    private func setupBento() {
        // Bento box (rounded rect)
        bentoNode = SKShapeNode(rectOf: CGSize(width: 60, height: 40), cornerRadius: 6)
        bentoNode.position = CGPoint(x: size.width * 0.6, y: size.height * 0.35 + 30)
        bentoNode.fillColor = SKColor(red: 0.72, green: 0.53, blue: 0.35, alpha: 1.0)
        bentoNode.strokeColor = SKColor(red: 0.55, green: 0.38, blue: 0.22, alpha: 1.0)
        bentoNode.lineWidth = 2

        // Rice inside bento
        let rice = SKShapeNode(rectOf: CGSize(width: 25, height: 30), cornerRadius: 3)
        rice.position = CGPoint(x: -12, y: 0)
        rice.fillColor = SKColor(red: 1.0, green: 1.0, blue: 0.95, alpha: 1.0)
        rice.strokeColor = SKColor(red: 0.9, green: 0.9, blue: 0.85, alpha: 1.0)
        bentoNode.addChild(rice)

        // Okazu (side dish) placeholder
        let okazu = SKShapeNode(rectOf: CGSize(width: 25, height: 30), cornerRadius: 3)
        okazu.position = CGPoint(x: 12, y: 0)
        okazu.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.7, alpha: 1.0)
        okazu.strokeColor = SKColor(red: 0.9, green: 0.75, blue: 0.6, alpha: 1.0)
        bentoNode.addChild(okazu)

        addChild(bentoNode)
    }

    private func earPath(flipped: Bool) -> CGPath {
        let path = CGMutablePath()
        if flipped {
            path.move(to: CGPoint(x: -8, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 8, y: 0))
        } else {
            path.move(to: CGPoint(x: -8, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 8, y: 0))
        }
        path.closeSubpath()
        return path
    }

    // MARK: - Touch → Buff

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        gameState?.activateBuff()
        showTapEffect(at: touches.first?.location(in: self) ?? catNode.position)
    }

    private func showTapEffect(at position: CGPoint) {
        let label = SKLabelNode(text: "+50% Boost!")
        label.fontSize = 18
        label.fontColor = SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
        label.fontName = "Helvetica-Bold"
        label.position = position

        addChild(label)

        let rise = SKAction.moveBy(x: 0, y: 40, duration: 0.8)
        let fade = SKAction.fadeOut(withDuration: 0.8)
        let group = SKAction.group([rise, fade])
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        // Sparkle particles when buff is active
        if gameState?.isBuffActive == true {
            sparkleTimer += 1.0 / 60.0
            if sparkleTimer > 0.3 {
                sparkleTimer = 0
                addSparkle()
            }
        }
    }

    private func addSparkle() {
        let sparkle = SKShapeNode(circleOfRadius: 3)
        sparkle.fillColor = .yellow
        sparkle.strokeColor = .clear
        sparkle.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -50...50),
            y: catNode.position.y + CGFloat.random(in: -30...30)
        )
        sparkle.alpha = 0.8
        addChild(sparkle)

        let fade = SKAction.fadeOut(withDuration: 0.5)
        sparkle.run(SKAction.sequence([fade, SKAction.removeFromParent()]))
    }
}
