import SpriteKit

final class KitchenScene: SKScene {
    weak var gameState: GameState?

    private var catNode: SKNode!
    private var bentoNode: SKShapeNode!
    private var tailNode: SKNode!
    private var rightPawNode: SKNode!
    private var sparkleTimer: TimeInterval = 0

    // 茶色のアウトライン（イラスト風）
    private let outlineColor = SKColor(red: 0.45, green: 0.38, blue: 0.32, alpha: 1.0)

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0)

        setupKitchen()
        setupCat()
        setupBento()
    }

    // MARK: - キッチン

    private func setupKitchen() {
        let counter = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: 18), cornerRadius: 4)
        counter.position = CGPoint(x: size.width / 2, y: size.height * 0.30)
        counter.fillColor = SKColor(red: 0.78, green: 0.58, blue: 0.38, alpha: 1.0)
        counter.strokeColor = SKColor(red: 0.6, green: 0.42, blue: 0.25, alpha: 1.0)
        counter.lineWidth = 2
        addChild(counter)

        let legL = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legL.position = CGPoint(x: size.width * 0.15, y: size.height * 0.30 - 34)
        legL.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legL.strokeColor = .clear
        addChild(legL)

        let legR = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legR.position = CGPoint(x: size.width * 0.85, y: size.height * 0.30 - 34)
        legR.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legR.strokeColor = .clear
        addChild(legR)
    }

    // MARK: - 猫

    func refreshCat() {
        catNode?.removeFromParent()
        setupCat()
    }

    private struct CatColors {
        let body: SKColor
        let marking: SKColor?
    }

    private func catColors(for id: String) -> CatColors {
        switch id {
        case "saba":
            return CatColors(
                body: SKColor(red: 0.92, green: 0.90, blue: 0.88, alpha: 1.0),
                marking: SKColor(red: 0.5, green: 0.48, blue: 0.45, alpha: 0.5)
            )
        case "kuro":
            return CatColors(
                body: SKColor(red: 0.88, green: 0.88, blue: 0.90, alpha: 1.0),
                marking: SKColor(red: 0.55, green: 0.55, blue: 0.58, alpha: 0.4)
            )
        case "mike":
            return CatColors(
                body: SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0),
                marking: SKColor(red: 0.85, green: 0.6, blue: 0.35, alpha: 0.5)
            )
        default: // tama - 真っ白
            return CatColors(body: .white, marking: nil)
        }
    }

    private func setupCat() {
        let catType = gameState?.selectedCat ?? "tama"
        let colors = catColors(for: catType)

        catNode = SKNode()
        catNode.position = CGPoint(x: size.width * 0.35, y: size.height * 0.30 + 65)

        // --- しっぽ（後ろ側、右に伸びる） ---
        tailNode = buildTail(color: colors.body)
        tailNode.position = CGPoint(x: 25, y: -20)
        catNode.addChild(tailNode)

        // --- 体（シンプルな丸み） ---
        let body = SKShapeNode(ellipseOf: CGSize(width: 60, height: 50))
        body.position = CGPoint(x: 0, y: -15)
        body.fillColor = colors.body
        body.strokeColor = outlineColor
        body.lineWidth = 2.5
        catNode.addChild(body)

        // --- 頭（大きめの丸） ---
        let head = SKShapeNode(circleOfRadius: 32)
        head.position = CGPoint(x: 0, y: 22)
        head.fillColor = colors.body
        head.strokeColor = outlineColor
        head.lineWidth = 2.5
        head.zPosition = 1
        catNode.addChild(head)

        // 頭の模様
        if let mc = colors.marking {
            addHeadMarking(headY: 22, color: mc)
        }

        // --- 耳（三角、ピンク内側） ---
        let leftEar = buildEar(flipped: false, bodyColor: colors.body)
        leftEar.position = CGPoint(x: -20, y: 48)
        leftEar.zPosition = 0.5
        catNode.addChild(leftEar)

        let rightEar = buildEar(flipped: true, bodyColor: colors.body)
        rightEar.position = CGPoint(x: 20, y: 48)
        rightEar.zPosition = 0.5
        catNode.addChild(rightEar)

        // --- 目（シンプルな楕円、茶色） ---
        buildEye(at: CGPoint(x: -10, y: 22), parent: catNode)
        buildEye(at: CGPoint(x: 10, y: 22), parent: catNode)

        // --- ほっぺ（大きなピンク丸） ---
        let leftCheek = SKShapeNode(circleOfRadius: 10)
        leftCheek.position = CGPoint(x: -22, y: 14)
        leftCheek.fillColor = SKColor(red: 1.0, green: 0.8, blue: 0.85, alpha: 0.7)
        leftCheek.strokeColor = .clear
        leftCheek.zPosition = 2
        catNode.addChild(leftCheek)

        let rightCheek = SKShapeNode(circleOfRadius: 10)
        rightCheek.position = CGPoint(x: 22, y: 14)
        rightCheek.fillColor = SKColor(red: 1.0, green: 0.8, blue: 0.85, alpha: 0.7)
        rightCheek.strokeColor = .clear
        rightCheek.zPosition = 2
        catNode.addChild(rightCheek)

        // --- 鼻（小さなピンク楕円） ---
        let nose = SKShapeNode(ellipseOf: CGSize(width: 6, height: 5))
        nose.position = CGPoint(x: 0, y: 10)
        nose.fillColor = SKColor(red: 1.0, green: 0.75, blue: 0.8, alpha: 1.0)
        nose.strokeColor = .clear
        nose.zPosition = 2
        catNode.addChild(nose)

        // --- 口（小さなへの字） ---
        let mouthPath = CGMutablePath()
        mouthPath.move(to: CGPoint(x: -3, y: 5))
        mouthPath.addLine(to: CGPoint(x: 0, y: 3))
        mouthPath.addLine(to: CGPoint(x: 3, y: 5))
        let mouth = SKShapeNode(path: mouthPath)
        mouth.strokeColor = outlineColor
        mouth.lineWidth = 1.5
        mouth.lineCap = .round
        mouth.lineJoin = .round
        mouth.fillColor = .clear
        mouth.zPosition = 2
        catNode.addChild(mouth)

        // --- 前足（体の前に出す、シンプル） ---
        let leftPaw = buildSimplePaw(bodyColor: colors.body)
        leftPaw.position = CGPoint(x: -18, y: -25)
        leftPaw.zPosition = 2
        catNode.addChild(leftPaw)

        rightPawNode = buildSimplePaw(bodyColor: colors.body)
        rightPawNode.position = CGPoint(x: 18, y: -25)
        rightPawNode.zPosition = 2
        catNode.addChild(rightPawNode)

        // --- コック帽 ---
        let hat = buildChefHat()
        hat.position = CGPoint(x: 0, y: 52)
        hat.zPosition = 3
        catNode.addChild(hat)

        addChild(catNode)

        // --- アニメーション ---

        // ゆらゆら呼吸
        let breathe = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 1.3),
            SKAction.moveBy(x: 0, y: -3, duration: 1.3),
        ])
        catNode.run(SKAction.repeatForever(breathe))

        // 前足の調理モーション
        let cook = SKAction.sequence([
            SKAction.moveBy(x: 4, y: 2, duration: 0.3),
            SKAction.moveBy(x: -4, y: -2, duration: 0.3),
            SKAction.wait(forDuration: 1.0),
        ])
        rightPawNode.run(SKAction.repeatForever(cook))

        // しっぽゆらゆら
        let tailSwing = SKAction.sequence([
            SKAction.rotate(byAngle: 0.25, duration: 0.7),
            SKAction.rotate(byAngle: -0.25, duration: 0.7),
        ])
        tailNode.run(SKAction.repeatForever(tailSwing))
    }

    // MARK: - 猫パーツ

    private func buildEar(flipped: Bool, bodyColor: SKColor) -> SKNode {
        let ear = SKNode()
        let sign: CGFloat = flipped ? -1 : 1

        // 外耳（三角）
        let outerPath = CGMutablePath()
        outerPath.move(to: CGPoint(x: sign * -12, y: 0))
        outerPath.addLine(to: CGPoint(x: 0, y: 28))
        outerPath.addLine(to: CGPoint(x: sign * 12, y: 0))
        outerPath.closeSubpath()

        let outer = SKShapeNode(path: outerPath)
        outer.fillColor = bodyColor
        outer.strokeColor = outlineColor
        outer.lineWidth = 2.5
        ear.addChild(outer)

        // 内耳（ピンク三角）
        let innerPath = CGMutablePath()
        innerPath.move(to: CGPoint(x: sign * -7, y: 4))
        innerPath.addLine(to: CGPoint(x: 0, y: 20))
        innerPath.addLine(to: CGPoint(x: sign * 7, y: 4))
        innerPath.closeSubpath()

        let inner = SKShapeNode(path: innerPath)
        inner.fillColor = SKColor(red: 1.0, green: 0.82, blue: 0.86, alpha: 1.0)
        inner.strokeColor = .clear
        ear.addChild(inner)

        return ear
    }

    private func buildEye(at pos: CGPoint, parent: SKNode) {
        // シンプルな楕円の目（茶色）
        let eye = SKShapeNode(ellipseOf: CGSize(width: 8, height: 10))
        eye.position = pos
        eye.fillColor = outlineColor
        eye.strokeColor = .clear
        eye.zPosition = 2
        parent.addChild(eye)

        // 小さなハイライト
        let hl = SKShapeNode(circleOfRadius: 2)
        hl.position = CGPoint(x: pos.x - 1, y: pos.y + 2)
        hl.fillColor = .white
        hl.strokeColor = .clear
        hl.zPosition = 2.1
        parent.addChild(hl)
    }

    private func buildSimplePaw(bodyColor: SKColor) -> SKNode {
        let paw = SKNode()

        // 丸い前足
        let hand = SKShapeNode(ellipseOf: CGSize(width: 16, height: 14))
        hand.fillColor = bodyColor
        hand.strokeColor = outlineColor
        hand.lineWidth = 2
        paw.addChild(hand)

        return paw
    }

    private func buildTail(color: SKColor) -> SKNode {
        // S字カーブのしっぽ（右に伸びて先端が上を向く）
        let path = CGMutablePath()
        path.move(to: .zero)
        path.addCurve(
            to: CGPoint(x: 45, y: 25),
            control1: CGPoint(x: 15, y: -10),
            control2: CGPoint(x: 40, y: 0)
        )
        path.addCurve(
            to: CGPoint(x: 50, y: 40),
            control1: CGPoint(x: 48, y: 32),
            control2: CGPoint(x: 50, y: 40)
        )

        let tail = SKShapeNode(path: path)
        tail.strokeColor = outlineColor
        tail.lineWidth = 8
        tail.lineCap = .round
        tail.fillColor = .clear

        let fill = SKShapeNode(path: path)
        fill.strokeColor = color
        fill.lineWidth = 5
        fill.lineCap = .round
        fill.fillColor = .clear
        tail.addChild(fill)

        return tail
    }

    private func buildChefHat() -> SKNode {
        let hat = SKNode()

        // 帽子の上部（もこもこ部分）
        let puff1 = SKShapeNode(circleOfRadius: 10)
        puff1.position = CGPoint(x: -7, y: 14)
        puff1.fillColor = .white
        puff1.strokeColor = SKColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
        puff1.lineWidth = 1
        hat.addChild(puff1)

        let puff2 = SKShapeNode(circleOfRadius: 12)
        puff2.position = CGPoint(x: 5, y: 16)
        puff2.fillColor = .white
        puff2.strokeColor = SKColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
        puff2.lineWidth = 1
        hat.addChild(puff2)

        let puff3 = SKShapeNode(circleOfRadius: 9)
        puff3.position = CGPoint(x: -1, y: 22)
        puff3.fillColor = .white
        puff3.strokeColor = SKColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
        puff3.lineWidth = 1
        hat.addChild(puff3)

        // 帽子の帯
        let band = SKShapeNode(rectOf: CGSize(width: 32, height: 8), cornerRadius: 2)
        band.position = CGPoint(x: -1, y: 5)
        band.fillColor = .white
        band.strokeColor = SKColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1.0)
        band.lineWidth = 1.5
        hat.addChild(band)

        return hat
    }

    private func addHeadMarking(headY: CGFloat, color: SKColor) {
        // 額の模様（シンプルな楕円1つ）
        let mark = SKShapeNode(ellipseOf: CGSize(width: 18, height: 12))
        mark.position = CGPoint(x: 0, y: headY + 12)
        mark.fillColor = color
        mark.strokeColor = .clear
        mark.zPosition = 1.2
        catNode.addChild(mark)
    }

    // MARK: - 弁当

    private func setupBento() {
        bentoNode = SKShapeNode(rectOf: CGSize(width: 70, height: 45), cornerRadius: 8)
        bentoNode.position = CGPoint(x: size.width * 0.62, y: size.height * 0.30 + 28)
        bentoNode.fillColor = SKColor(red: 0.72, green: 0.53, blue: 0.35, alpha: 1.0)
        bentoNode.strokeColor = SKColor(red: 0.55, green: 0.38, blue: 0.22, alpha: 1.0)
        bentoNode.lineWidth = 2

        let divider = SKShapeNode(rectOf: CGSize(width: 2, height: 35))
        divider.position = CGPoint(x: 0, y: 0)
        divider.fillColor = SKColor(red: 0.6, green: 0.42, blue: 0.25, alpha: 1.0)
        divider.strokeColor = .clear
        bentoNode.addChild(divider)

        let rice = SKShapeNode(ellipseOf: CGSize(width: 28, height: 32))
        rice.position = CGPoint(x: -17, y: 0)
        rice.fillColor = SKColor(red: 1.0, green: 1.0, blue: 0.97, alpha: 1.0)
        rice.strokeColor = SKColor(red: 0.92, green: 0.92, blue: 0.88, alpha: 1.0)
        rice.lineWidth = 1
        bentoNode.addChild(rice)

        let okazu1 = SKShapeNode(circleOfRadius: 8)
        okazu1.position = CGPoint(x: 15, y: 8)
        okazu1.fillColor = SKColor(red: 0.95, green: 0.6, blue: 0.4, alpha: 1.0)
        okazu1.strokeColor = .clear
        bentoNode.addChild(okazu1)

        let okazu2 = SKShapeNode(circleOfRadius: 7)
        okazu2.position = CGPoint(x: 22, y: -6)
        okazu2.fillColor = SKColor(red: 1.0, green: 0.9, blue: 0.5, alpha: 1.0)
        okazu2.strokeColor = .clear
        bentoNode.addChild(okazu2)

        let okazu3 = SKShapeNode(circleOfRadius: 6)
        okazu3.position = CGPoint(x: 10, y: -8)
        okazu3.fillColor = SKColor(red: 0.45, green: 0.75, blue: 0.35, alpha: 1.0)
        okazu3.strokeColor = .clear
        bentoNode.addChild(okazu3)

        let ume = SKShapeNode(circleOfRadius: 4)
        ume.position = CGPoint(x: -17, y: 0)
        ume.fillColor = SKColor(red: 0.9, green: 0.25, blue: 0.3, alpha: 1.0)
        ume.strokeColor = .clear
        bentoNode.addChild(ume)

        addChild(bentoNode)
    }

    // MARK: - タップ → バフ

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        gameState?.activateBuff()
        showTapEffect(at: touches.first?.location(in: self) ?? catNode.position)
        showCatReaction()
    }

    private func showTapEffect(at position: CGPoint) {
        let label = SKLabelNode(text: "+50% ブースト!")
        label.fontSize = 18
        label.fontColor = SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
        label.fontName = "HiraginoSans-W6"
        label.position = position

        addChild(label)

        let rise = SKAction.moveBy(x: 0, y: 40, duration: 0.8)
        let fade = SKAction.fadeOut(withDuration: 0.8)
        let group = SKAction.group([rise, fade])
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    private func showCatReaction() {
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 10, duration: 0.1),
            SKAction.moveBy(x: 0, y: -10, duration: 0.12),
        ])
        catNode.run(jump)

        let heart = SKLabelNode(text: "\u{2665}")
        heart.fontSize = 22
        heart.fontColor = SKColor(red: 1.0, green: 0.5, blue: 0.6, alpha: 1.0)
        heart.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -15...15),
            y: catNode.position.y + 70
        )
        addChild(heart)

        let floatUp = SKAction.moveBy(x: CGFloat.random(in: -10...10), y: 35, duration: 0.7)
        let fadeOut = SKAction.fadeOut(withDuration: 0.7)
        let scale = SKAction.scale(to: 0.3, duration: 0.7)
        heart.run(SKAction.sequence([
            SKAction.group([floatUp, fadeOut, scale]),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        if gameState?.isBuffActive == true {
            sparkleTimer += 1.0 / 60.0
            if sparkleTimer > 0.25 {
                sparkleTimer = 0
                addSparkle()
            }
        }
    }

    private func addSparkle() {
        let sparkleColors = [
            SKColor.yellow,
            SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0),
            SKColor(red: 1.0, green: 0.7, blue: 0.8, alpha: 1.0),
        ]
        let sparkle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
        sparkle.fillColor = sparkleColors.randomElement() ?? .yellow
        sparkle.strokeColor = .clear
        sparkle.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -35...35),
            y: catNode.position.y + CGFloat.random(in: -20...60)
        )
        sparkle.alpha = 0.9
        sparkle.setScale(0.3)
        addChild(sparkle)

        let grow = SKAction.scale(to: 1.0, duration: 0.2)
        let fade = SKAction.fadeOut(withDuration: 0.5)
        let drift = SKAction.moveBy(x: CGFloat.random(in: -5...5), y: 15, duration: 0.7)
        sparkle.run(SKAction.sequence([
            grow,
            SKAction.group([fade, drift]),
            SKAction.removeFromParent()
        ]))
    }
}
