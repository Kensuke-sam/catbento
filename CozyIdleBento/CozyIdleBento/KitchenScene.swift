import SpriteKit

final class KitchenScene: SKScene {
    weak var gameState: GameState?

    private var catNode: SKNode!
    private var bentoNode: SKShapeNode!
    private var pawNode: SKShapeNode!
    private var sparkleTimer: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0)

        setupKitchen()
        setupCat()
        setupBento()
    }

    // MARK: - キッチン

    private func setupKitchen() {
        // カウンター
        let counter = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: 18), cornerRadius: 4)
        counter.position = CGPoint(x: size.width / 2, y: size.height * 0.32)
        counter.fillColor = SKColor(red: 0.78, green: 0.58, blue: 0.38, alpha: 1.0)
        counter.strokeColor = SKColor(red: 0.6, green: 0.42, blue: 0.25, alpha: 1.0)
        counter.lineWidth = 2
        addChild(counter)

        // カウンター脚
        let legL = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legL.position = CGPoint(x: size.width * 0.15, y: size.height * 0.32 - 34)
        legL.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legL.strokeColor = .clear
        addChild(legL)

        let legR = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legR.position = CGPoint(x: size.width * 0.85, y: size.height * 0.32 - 34)
        legR.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legR.strokeColor = .clear
        addChild(legR)
    }

    // MARK: - 猫

    private func setupCat() {
        catNode = SKNode()
        catNode.position = CGPoint(x: size.width * 0.35, y: size.height * 0.32 + 55)

        // --- しっぽ（体の後ろ）---
        let tail = buildTail()
        tail.position = CGPoint(x: -42, y: -10)
        catNode.addChild(tail)

        // --- 体（楕円） ---
        let body = SKShapeNode(ellipseOf: CGSize(width: 90, height: 80))
        body.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        body.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        body.lineWidth = 2
        catNode.addChild(body)

        // お腹の白い部分
        let belly = SKShapeNode(ellipseOf: CGSize(width: 50, height: 40))
        belly.position = CGPoint(x: 0, y: -8)
        belly.fillColor = .white
        belly.strokeColor = .clear
        catNode.addChild(belly)

        // --- 頭（体より少し上に重ねる） ---
        let head = SKShapeNode(circleOfRadius: 38)
        head.position = CGPoint(x: 0, y: 30)
        head.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        head.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        head.lineWidth = 2
        catNode.addChild(head)

        // --- 耳 ---
        let leftEar = buildEar(flipped: false)
        leftEar.position = CGPoint(x: -22, y: 62)
        catNode.addChild(leftEar)

        let rightEar = buildEar(flipped: true)
        rightEar.position = CGPoint(x: 22, y: 62)
        catNode.addChild(rightEar)

        // --- 目（大きめ＋ハイライト） ---
        buildEye(at: CGPoint(x: -13, y: 32), parent: catNode)
        buildEye(at: CGPoint(x: 13, y: 32), parent: catNode)

        // --- 鼻（小さなピンク三角） ---
        let nose = buildNose()
        nose.position = CGPoint(x: 0, y: 22)
        catNode.addChild(nose)

        // --- 口（ω） ---
        let mouth = SKLabelNode(text: "\u{03C9}")
        mouth.fontSize = 12
        mouth.fontColor = SKColor(red: 0.85, green: 0.55, blue: 0.6, alpha: 1.0)
        mouth.position = CGPoint(x: 0, y: 12)
        mouth.fontName = "Helvetica"
        mouth.verticalAlignmentMode = .center
        catNode.addChild(mouth)

        // --- ほっぺ（チーク） ---
        let leftCheek = SKShapeNode(ellipseOf: CGSize(width: 14, height: 9))
        leftCheek.position = CGPoint(x: -24, y: 24)
        leftCheek.fillColor = SKColor(red: 1.0, green: 0.7, blue: 0.75, alpha: 0.5)
        leftCheek.strokeColor = .clear
        catNode.addChild(leftCheek)

        let rightCheek = SKShapeNode(ellipseOf: CGSize(width: 14, height: 9))
        rightCheek.position = CGPoint(x: 24, y: 24)
        rightCheek.fillColor = SKColor(red: 1.0, green: 0.7, blue: 0.75, alpha: 0.5)
        rightCheek.strokeColor = .clear
        catNode.addChild(rightCheek)

        // --- ひげ ---
        buildWhiskers(side: -1, parent: catNode) // 左
        buildWhiskers(side: 1, parent: catNode)  // 右

        // --- コック帽 ---
        let hat = buildChefHat()
        hat.position = CGPoint(x: 0, y: 72)
        catNode.addChild(hat)

        // --- 前足（右手：調理アクション用） ---
        pawNode = SKShapeNode(ellipseOf: CGSize(width: 18, height: 14))
        pawNode.position = CGPoint(x: 30, y: -15)
        pawNode.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        pawNode.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        pawNode.lineWidth = 1.5
        catNode.addChild(pawNode)

        // 肉球（前足の上に小さい丸）
        let padMain = SKShapeNode(circleOfRadius: 3)
        padMain.position = CGPoint(x: 0, y: 1)
        padMain.fillColor = SKColor(red: 1.0, green: 0.72, blue: 0.77, alpha: 0.8)
        padMain.strokeColor = .clear
        pawNode.addChild(padMain)

        let padL = SKShapeNode(circleOfRadius: 1.8)
        padL.position = CGPoint(x: -4, y: 5)
        padL.fillColor = SKColor(red: 1.0, green: 0.72, blue: 0.77, alpha: 0.7)
        padL.strokeColor = .clear
        pawNode.addChild(padL)

        let padR = SKShapeNode(circleOfRadius: 1.8)
        padR.position = CGPoint(x: 4, y: 5)
        padR.fillColor = SKColor(red: 1.0, green: 0.72, blue: 0.77, alpha: 0.7)
        padR.strokeColor = .clear
        pawNode.addChild(padR)

        // 左足（固定）
        let leftPaw = SKShapeNode(ellipseOf: CGSize(width: 18, height: 14))
        leftPaw.position = CGPoint(x: -30, y: -15)
        leftPaw.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        leftPaw.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        leftPaw.lineWidth = 1.5
        catNode.addChild(leftPaw)

        addChild(catNode)

        // --- アニメーション ---
        // ゆらゆら呼吸
        let breathe = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 4, duration: 1.0),
            SKAction.moveBy(x: 0, y: -4, duration: 1.0),
        ])
        catNode.run(SKAction.repeatForever(breathe))

        // 前足の調理モーション
        let cook = SKAction.sequence([
            SKAction.moveBy(x: 8, y: 3, duration: 0.4),
            SKAction.moveBy(x: -8, y: -3, duration: 0.4),
            SKAction.wait(forDuration: 1.2),
        ])
        pawNode.run(SKAction.repeatForever(cook))

        // しっぽゆらゆら
        let tailSwing = SKAction.sequence([
            SKAction.rotate(byAngle: 0.3, duration: 0.6),
            SKAction.rotate(byAngle: -0.3, duration: 0.6),
        ])
        tail.run(SKAction.repeatForever(tailSwing))
    }

    // MARK: - 猫パーツ

    private func buildEar(flipped: Bool) -> SKNode {
        let ear = SKNode()
        let sign: CGFloat = flipped ? 1 : -1

        // 外耳
        let outerPath = CGMutablePath()
        outerPath.move(to: CGPoint(x: sign * -12, y: 0))
        outerPath.addCurve(
            to: CGPoint(x: sign * 12, y: 0),
            control1: CGPoint(x: sign * -6, y: 28),
            control2: CGPoint(x: sign * 6, y: 28)
        )
        outerPath.closeSubpath()
        let outer = SKShapeNode(path: outerPath)
        outer.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        outer.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        outer.lineWidth = 2
        ear.addChild(outer)

        // 内耳（ピンク）
        let innerPath = CGMutablePath()
        innerPath.move(to: CGPoint(x: sign * -7, y: 3))
        innerPath.addCurve(
            to: CGPoint(x: sign * 7, y: 3),
            control1: CGPoint(x: sign * -3, y: 22),
            control2: CGPoint(x: sign * 3, y: 22)
        )
        innerPath.closeSubpath()
        let inner = SKShapeNode(path: innerPath)
        inner.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.82, alpha: 0.6)
        inner.strokeColor = .clear
        ear.addChild(inner)

        return ear
    }

    private func buildEye(at position: CGPoint, parent: SKNode) {
        // 目の白（大きめ）
        let eyeWhite = SKShapeNode(ellipseOf: CGSize(width: 16, height: 18))
        eyeWhite.position = position
        eyeWhite.fillColor = .white
        eyeWhite.strokeColor = .clear
        parent.addChild(eyeWhite)

        // 瞳（黒）
        let pupil = SKShapeNode(ellipseOf: CGSize(width: 11, height: 14))
        pupil.position = CGPoint(x: position.x, y: position.y - 1)
        pupil.fillColor = SKColor(red: 0.15, green: 0.15, blue: 0.2, alpha: 1.0)
        pupil.strokeColor = .clear
        parent.addChild(pupil)

        // ハイライト（大）
        let hl1 = SKShapeNode(circleOfRadius: 3.5)
        hl1.position = CGPoint(x: position.x - 2, y: position.y + 3)
        hl1.fillColor = .white
        hl1.strokeColor = .clear
        parent.addChild(hl1)

        // ハイライト（小）
        let hl2 = SKShapeNode(circleOfRadius: 1.8)
        hl2.position = CGPoint(x: position.x + 3, y: position.y - 2)
        hl2.fillColor = SKColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.7)
        hl2.strokeColor = .clear
        parent.addChild(hl2)
    }

    private func buildNose() -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 3))
        path.addLine(to: CGPoint(x: -3.5, y: -2))
        path.addQuadCurve(to: CGPoint(x: 3.5, y: -2), control: CGPoint(x: 0, y: -4))
        path.closeSubpath()

        let nose = SKShapeNode(path: path)
        nose.fillColor = SKColor(red: 1.0, green: 0.65, blue: 0.7, alpha: 1.0)
        nose.strokeColor = .clear
        return nose
    }

    private func buildWhiskers(side: CGFloat, parent: SKNode) {
        let baseX = side * 20
        let baseY: CGFloat = 24

        for i in 0..<3 {
            let angle: CGFloat = CGFloat(i - 1) * 0.2
            let path = CGMutablePath()
            path.move(to: CGPoint(x: baseX, y: baseY))
            path.addLine(to: CGPoint(
                x: baseX + side * 22,
                y: baseY + CGFloat(i - 1) * 5 + sin(angle) * 3
            ))

            let whisker = SKShapeNode(path: path)
            whisker.strokeColor = SKColor(red: 0.8, green: 0.78, blue: 0.75, alpha: 0.6)
            whisker.lineWidth = 1.0
            parent.addChild(whisker)
        }
    }

    private func buildChefHat() -> SKNode {
        let hat = SKNode()

        // 帽子の上部（もこもこ部分）
        let puff1 = SKShapeNode(circleOfRadius: 12)
        puff1.position = CGPoint(x: -8, y: 16)
        puff1.fillColor = .white
        puff1.strokeColor = SKColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0)
        puff1.lineWidth = 1
        hat.addChild(puff1)

        let puff2 = SKShapeNode(circleOfRadius: 14)
        puff2.position = CGPoint(x: 5, y: 18)
        puff2.fillColor = .white
        puff2.strokeColor = SKColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0)
        puff2.lineWidth = 1
        hat.addChild(puff2)

        let puff3 = SKShapeNode(circleOfRadius: 11)
        puff3.position = CGPoint(x: -2, y: 24)
        puff3.fillColor = .white
        puff3.strokeColor = SKColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1.0)
        puff3.lineWidth = 1
        hat.addChild(puff3)

        // 帽子の帯
        let band = SKShapeNode(rectOf: CGSize(width: 36, height: 10), cornerRadius: 2)
        band.position = CGPoint(x: -1, y: 6)
        band.fillColor = .white
        band.strokeColor = SKColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
        band.lineWidth = 1.5
        hat.addChild(band)

        return hat
    }

    private func buildTail() -> SKNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addCurve(
            to: CGPoint(x: -20, y: 35),
            control1: CGPoint(x: -8, y: 10),
            control2: CGPoint(x: -25, y: 20)
        )
        path.addCurve(
            to: CGPoint(x: -8, y: 45),
            control1: CGPoint(x: -15, y: 42),
            control2: CGPoint(x: -8, y: 45)
        )

        let tail = SKShapeNode(path: path)
        tail.strokeColor = SKColor(red: 0.85, green: 0.82, blue: 0.8, alpha: 1.0)
        tail.lineWidth = 8
        tail.lineCap = .round
        tail.fillColor = .clear

        // しっぽの毛色
        let tailFill = SKShapeNode(path: path)
        tailFill.strokeColor = SKColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 1.0)
        tailFill.lineWidth = 6
        tailFill.lineCap = .round
        tailFill.fillColor = .clear
        tail.addChild(tailFill)

        return tail
    }

    // MARK: - 弁当

    private func setupBento() {
        bentoNode = SKShapeNode(rectOf: CGSize(width: 70, height: 45), cornerRadius: 8)
        bentoNode.position = CGPoint(x: size.width * 0.62, y: size.height * 0.32 + 28)
        bentoNode.fillColor = SKColor(red: 0.72, green: 0.53, blue: 0.35, alpha: 1.0)
        bentoNode.strokeColor = SKColor(red: 0.55, green: 0.38, blue: 0.22, alpha: 1.0)
        bentoNode.lineWidth = 2

        // 仕切り
        let divider = SKShapeNode(rectOf: CGSize(width: 2, height: 35))
        divider.position = CGPoint(x: 0, y: 0)
        divider.fillColor = SKColor(red: 0.6, green: 0.42, blue: 0.25, alpha: 1.0)
        divider.strokeColor = .clear
        bentoNode.addChild(divider)

        // ごはん
        let rice = SKShapeNode(ellipseOf: CGSize(width: 28, height: 32))
        rice.position = CGPoint(x: -17, y: 0)
        rice.fillColor = SKColor(red: 1.0, green: 1.0, blue: 0.97, alpha: 1.0)
        rice.strokeColor = SKColor(red: 0.92, green: 0.92, blue: 0.88, alpha: 1.0)
        rice.lineWidth = 1
        bentoNode.addChild(rice)

        // おかず（丸いの複数）
        let okazu1 = SKShapeNode(circleOfRadius: 8)
        okazu1.position = CGPoint(x: 15, y: 8)
        okazu1.fillColor = SKColor(red: 0.95, green: 0.6, blue: 0.4, alpha: 1.0) // しゃけ色
        okazu1.strokeColor = .clear
        bentoNode.addChild(okazu1)

        let okazu2 = SKShapeNode(circleOfRadius: 7)
        okazu2.position = CGPoint(x: 22, y: -6)
        okazu2.fillColor = SKColor(red: 1.0, green: 0.9, blue: 0.5, alpha: 1.0) // 卵色
        okazu2.strokeColor = .clear
        bentoNode.addChild(okazu2)

        let okazu3 = SKShapeNode(circleOfRadius: 6)
        okazu3.position = CGPoint(x: 10, y: -8)
        okazu3.fillColor = SKColor(red: 0.45, green: 0.75, blue: 0.35, alpha: 1.0) // ブロッコリー色
        okazu3.strokeColor = .clear
        bentoNode.addChild(okazu3)

        // 梅干し（ごはんの上）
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
        // タップでぴょんと跳ねる
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 12, duration: 0.12),
            SKAction.moveBy(x: 0, y: -12, duration: 0.15),
        ])
        catNode.run(jump)

        // ハートを出す
        let heart = SKLabelNode(text: "\u{2665}")
        heart.fontSize = 22
        heart.fontColor = SKColor(red: 1.0, green: 0.5, blue: 0.6, alpha: 1.0)
        heart.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -15...15),
            y: catNode.position.y + 50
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
        let sparkle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
        sparkle.fillColor = [
            SKColor.yellow,
            SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0),
            SKColor(red: 1.0, green: 0.7, blue: 0.8, alpha: 1.0),
        ].randomElement()!
        sparkle.strokeColor = .clear
        sparkle.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -55...55),
            y: catNode.position.y + CGFloat.random(in: -20...40)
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
