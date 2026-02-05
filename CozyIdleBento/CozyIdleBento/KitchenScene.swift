import SpriteKit

final class KitchenScene: SKScene {
    weak var gameState: GameState?

    private var catNode: SKNode!
    private var bentoNode: SKShapeNode!
    private var tailNode: SKNode!
    private var rightPawNode: SKNode!
    private var leftEyeNode: SKShapeNode?
    private var rightEyeNode: SKShapeNode?
    private var sparkleTimer: TimeInterval = 0
    private var blinkTimer: TimeInterval = 0

    // 撫でる機能
    private var isPetting = false
    private var petStartLocation: CGPoint?
    private var petDistance: CGFloat = 0
    private var lastPetTime: Date = .distantPast
    private var petHeartTimer: TimeInterval = 0

    // 茶色いアウトライン（イラスト風）
    private let outlineColor = SKColor(red: 0.35, green: 0.22, blue: 0.18, alpha: 1.0)
    private let catLineWidth: CGFloat = 3.5

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0)

        setupBackground()
        setupKitchen()
        setupCat()
        setupBento()
        startSteamAnimation()
    }

    // MARK: - 背景

    private func setupBackground() {
        // 窓
        let window = SKShapeNode(rectOf: CGSize(width: 80, height: 60), cornerRadius: 4)
        window.position = CGPoint(x: size.width * 0.75, y: size.height * 0.75)
        window.fillColor = SKColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0)
        window.strokeColor = SKColor(red: 0.6, green: 0.5, blue: 0.4, alpha: 1.0)
        window.lineWidth = 4
        addChild(window)

        // 窓の桟
        let windowBarV = SKShapeNode(rectOf: CGSize(width: 3, height: 60))
        windowBarV.fillColor = SKColor(red: 0.6, green: 0.5, blue: 0.4, alpha: 1.0)
        windowBarV.strokeColor = .clear
        window.addChild(windowBarV)

        let windowBarH = SKShapeNode(rectOf: CGSize(width: 80, height: 3))
        windowBarH.fillColor = SKColor(red: 0.6, green: 0.5, blue: 0.4, alpha: 1.0)
        windowBarH.strokeColor = .clear
        window.addChild(windowBarH)

        // カーテン（左）
        let curtainL = SKShapeNode(rectOf: CGSize(width: 15, height: 70))
        curtainL.position = CGPoint(x: -45, y: 0)
        curtainL.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.85, alpha: 0.9)
        curtainL.strokeColor = .clear
        window.addChild(curtainL)

        // カーテン（右）
        let curtainR = SKShapeNode(rectOf: CGSize(width: 15, height: 70))
        curtainR.position = CGPoint(x: 45, y: 0)
        curtainR.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.85, alpha: 0.9)
        curtainR.strokeColor = .clear
        window.addChild(curtainR)

        // 時計
        let clock = SKShapeNode(circleOfRadius: 22)
        clock.position = CGPoint(x: size.width * 0.2, y: size.height * 0.8)
        clock.fillColor = .white
        clock.strokeColor = SKColor(red: 0.5, green: 0.4, blue: 0.35, alpha: 1.0)
        clock.lineWidth = 3
        addChild(clock)

        // 時計の針
        let hourHand = SKShapeNode(rectOf: CGSize(width: 2, height: 10))
        hourHand.position = CGPoint(x: 0, y: 3)
        hourHand.fillColor = outlineColor
        hourHand.strokeColor = .clear
        hourHand.zRotation = -0.5
        clock.addChild(hourHand)

        let minuteHand = SKShapeNode(rectOf: CGSize(width: 1.5, height: 14))
        minuteHand.position = CGPoint(x: 0, y: 5)
        minuteHand.fillColor = outlineColor
        minuteHand.strokeColor = .clear
        minuteHand.zRotation = 0.8
        clock.addChild(minuteHand)

        // 棚
        let shelf = SKShapeNode(rectOf: CGSize(width: 60, height: 6), cornerRadius: 2)
        shelf.position = CGPoint(x: size.width * 0.15, y: size.height * 0.6)
        shelf.fillColor = SKColor(red: 0.65, green: 0.45, blue: 0.28, alpha: 1.0)
        shelf.strokeColor = SKColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)
        shelf.lineWidth = 1
        addChild(shelf)

        // 棚の上の瓶
        let jar = SKShapeNode(rectOf: CGSize(width: 14, height: 20), cornerRadius: 3)
        jar.position = CGPoint(x: size.width * 0.12, y: size.height * 0.6 + 13)
        jar.fillColor = SKColor(red: 0.9, green: 0.95, blue: 0.9, alpha: 0.8)
        jar.strokeColor = SKColor(red: 0.7, green: 0.75, blue: 0.7, alpha: 1.0)
        jar.lineWidth = 1
        addChild(jar)

        // もう一つの瓶
        let jar2 = SKShapeNode(rectOf: CGSize(width: 12, height: 16), cornerRadius: 2)
        jar2.position = CGPoint(x: size.width * 0.18, y: size.height * 0.6 + 11)
        jar2.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.85, alpha: 0.8)
        jar2.strokeColor = SKColor(red: 0.8, green: 0.75, blue: 0.65, alpha: 1.0)
        jar2.lineWidth = 1
        addChild(jar2)
    }

    // MARK: - キッチン

    private func setupKitchen() {
        let counter = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: 18), cornerRadius: 4)
        counter.position = CGPoint(x: size.width / 2, y: size.height * 0.28)
        counter.fillColor = SKColor(red: 0.78, green: 0.58, blue: 0.38, alpha: 1.0)
        counter.strokeColor = SKColor(red: 0.6, green: 0.42, blue: 0.25, alpha: 1.0)
        counter.lineWidth = 2
        addChild(counter)

        let legL = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legL.position = CGPoint(x: size.width * 0.15, y: size.height * 0.28 - 34)
        legL.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legL.strokeColor = .clear
        addChild(legL)

        let legR = SKShapeNode(rectOf: CGSize(width: 12, height: 50), cornerRadius: 2)
        legR.position = CGPoint(x: size.width * 0.85, y: size.height * 0.28 - 34)
        legR.fillColor = SKColor(red: 0.68, green: 0.48, blue: 0.3, alpha: 1.0)
        legR.strokeColor = .clear
        addChild(legR)
    }

    // MARK: - 猫

    func refreshCat() {
        catNode?.removeFromParent()
        setupCat()
    }

    private struct CatStyle {
        let baseColor: SKColor
        let markingColor: SKColor?
        let earColor: SKColor
    }

    private func catStyle(for id: String) -> CatStyle {
        switch id {
        case "saba":
            // サバトラ（イラストのようなグレー）
            return CatStyle(
                baseColor: .white,
                markingColor: SKColor(red: 0.65, green: 0.68, blue: 0.72, alpha: 1.0),
                earColor: SKColor(red: 0.7, green: 0.72, blue: 0.75, alpha: 1.0)
            )
        case "kuro":
            // 黒猫（ダークグレー）
            return CatStyle(
                baseColor: .white,
                markingColor: SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0),
                earColor: SKColor(red: 0.4, green: 0.4, blue: 0.42, alpha: 1.0)
            )
        case "mike":
            // 茶トラ（オレンジ系）
            return CatStyle(
                baseColor: .white,
                markingColor: SKColor(red: 0.9, green: 0.65, blue: 0.4, alpha: 1.0),
                earColor: SKColor(red: 0.92, green: 0.7, blue: 0.45, alpha: 1.0)
            )
        default:
            // たま（白猫・模様なし）
            return CatStyle(
                baseColor: .white,
                markingColor: nil,
                earColor: .white
            )
        }
    }

    private func setupCat() {
        let catType = gameState?.selectedCat ?? "tama"
        let style = catStyle(for: catType)

        catNode = SKNode()
        catNode.position = CGPoint(x: size.width * 0.35, y: size.height * 0.28 + 65)

        // しっぽ（ふっくらシルエット）
        tailNode = buildTail(color: style.markingColor ?? style.earColor)
        tailNode.position = CGPoint(x: 32, y: -18)
        catNode.addChild(tailNode)

        // 体（まるっと座った姿勢）
        let body = SKShapeNode(ellipseOf: CGSize(width: 58, height: 60))
        body.position = CGPoint(x: 0, y: -28)
        body.fillColor = style.baseColor
        body.strokeColor = outlineColor
        body.lineWidth = catLineWidth
        catNode.addChild(body)

        // 体の模様（右側の大きな斑）
        if let mc = style.markingColor {
            let bodyMark = SKShapeNode(ellipseOf: CGSize(width: 38, height: 48))
            bodyMark.position = CGPoint(x: 10, y: -30)
            bodyMark.fillColor = mc
            bodyMark.strokeColor = .clear
            bodyMark.zPosition = 0.1
            catNode.addChild(bodyMark)
        }

        // 頭（大きめで丸い）
        let headRadius: CGFloat = 34
        let headY: CGFloat = 28
        let head = SKShapeNode(circleOfRadius: headRadius)
        head.position = CGPoint(x: 0, y: headY)
        head.fillColor = style.baseColor
        head.strokeColor = outlineColor
        head.lineWidth = catLineWidth
        head.zPosition = 1
        catNode.addChild(head)

        // 顔の白い部分（小さめマズル）
        let muzzle = SKShapeNode(ellipseOf: CGSize(width: 26, height: 22))
        muzzle.position = CGPoint(x: 0, y: headY - 8)
        muzzle.fillColor = .white
        muzzle.strokeColor = .clear
        muzzle.zPosition = 1.05
        catNode.addChild(muzzle)

        // 顔の模様（グレーの部分）
        if let mc = style.markingColor {
            addFaceMarkings(headY: headY, headRadius: headRadius, color: mc)
        }

        // 耳
        let leftEar = buildRoundEar(flipped: false, outerColor: style.markingColor ?? style.earColor)
        leftEar.position = CGPoint(x: -23, y: headY + headRadius - 6)
        leftEar.zPosition = 0.5
        catNode.addChild(leftEar)

        let rightEar = buildRoundEar(flipped: true, outerColor: style.markingColor ?? style.earColor)
        rightEar.position = CGPoint(x: 23, y: headY + headRadius - 6)
        rightEar.zPosition = 0.5
        catNode.addChild(rightEar)

        // 目（小さめドット）
        leftEyeNode = buildSimpleEye(at: CGPoint(x: -12, y: headY + 2))
        catNode.addChild(leftEyeNode!)

        rightEyeNode = buildSimpleEye(at: CGPoint(x: 12, y: headY + 2))
        catNode.addChild(rightEyeNode!)

        // 鼻（小さなドット）
        let nose = buildSimpleNose()
        nose.position = CGPoint(x: 0, y: headY - 6)
        nose.zPosition = 2
        catNode.addChild(nose)

        // 口（小さめのw）
        let mouth = buildSimpleMouth()
        mouth.position = CGPoint(x: 0, y: headY - 12)
        mouth.zPosition = 2
        catNode.addChild(mouth)

        // ひげ
        buildWhiskers(side: -1, baseY: headY - 4)
        buildWhiskers(side: 1, baseY: headY - 4)

        // 前足（シンプル）
        let leftPaw = buildSimplePaw(color: style.baseColor)
        leftPaw.position = CGPoint(x: -12, y: -56)
        leftPaw.zPosition = 2
        catNode.addChild(leftPaw)

        rightPawNode = buildSimplePaw(color: style.baseColor)
        rightPawNode.position = CGPoint(x: 12, y: -56)
        rightPawNode.zPosition = 2
        catNode.addChild(rightPawNode)

        // コック帽
        let hat = buildChefHat()
        hat.position = CGPoint(x: 0, y: headY + headRadius + 4)
        hat.zPosition = 3
        catNode.addChild(hat)

        addChild(catNode)

        // アニメーション（ゆったり呼吸）
        let breathe = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 1.5),
            SKAction.moveBy(x: 0, y: -3, duration: 1.5),
        ])
        catNode.run(SKAction.repeatForever(breathe))

        // 料理アニメーション
        let cook = SKAction.sequence([
            SKAction.moveBy(x: 3, y: 2, duration: 0.25),
            SKAction.moveBy(x: -3, y: -2, duration: 0.25),
            SKAction.wait(forDuration: 0.8),
        ])
        rightPawNode.run(SKAction.repeatForever(cook))

        // しっぽ揺れ
        let tailSwing = SKAction.sequence([
            SKAction.rotate(byAngle: 0.15, duration: 0.6),
            SKAction.rotate(byAngle: -0.15, duration: 0.6),
        ])
        tailNode.run(SKAction.repeatForever(tailSwing))
    }

    // MARK: - 猫パーツ

    private func buildRoundEar(flipped: Bool, outerColor: SKColor) -> SKNode {
        let ear = SKNode()
        let sign: CGFloat = flipped ? -1 : 1

        // ぷっくりした三角形の外耳
        let outerPath = CGMutablePath()
        outerPath.move(to: CGPoint(x: sign * -13, y: 0))
        outerPath.addQuadCurve(to: CGPoint(x: sign * 0, y: 26), control: CGPoint(x: sign * -10, y: 22))
        outerPath.addQuadCurve(to: CGPoint(x: sign * 13, y: 0), control: CGPoint(x: sign * 10, y: 22))
        outerPath.addQuadCurve(to: CGPoint(x: sign * -13, y: 0), control: CGPoint(x: sign * 0, y: -4))
        outerPath.closeSubpath()

        let outer = SKShapeNode(path: outerPath)
        outer.fillColor = outerColor
        outer.strokeColor = outlineColor
        outer.lineWidth = catLineWidth
        ear.addChild(outer)

        // ピンクの内耳
        let innerPath = CGMutablePath()
        innerPath.move(to: CGPoint(x: sign * -6, y: 6))
        innerPath.addQuadCurve(to: CGPoint(x: sign * 0, y: 18), control: CGPoint(x: sign * -4, y: 14))
        innerPath.addQuadCurve(to: CGPoint(x: sign * 6, y: 6), control: CGPoint(x: sign * 4, y: 14))
        innerPath.addQuadCurve(to: CGPoint(x: sign * -6, y: 6), control: CGPoint(x: sign * 0, y: 3))
        innerPath.closeSubpath()

        let inner = SKShapeNode(path: innerPath)
        inner.fillColor = SKColor(red: 0.95, green: 0.75, blue: 0.75, alpha: 1.0)
        inner.strokeColor = .clear
        ear.addChild(inner)

        return ear
    }

    // イラスト風のシンプルな目
    private func buildSimpleEye(at pos: CGPoint) -> SKShapeNode {
        let eye = SKShapeNode(ellipseOf: CGSize(width: 8, height: 10))
        eye.position = pos
        eye.fillColor = outlineColor
        eye.strokeColor = .clear
        eye.zPosition = 2
        return eye
    }

    // イラスト風のシンプルな鼻
    private func buildSimpleNose() -> SKShapeNode {
        let nose = SKShapeNode(circleOfRadius: 2.2)
        nose.fillColor = outlineColor
        nose.strokeColor = .clear
        return nose
    }

    // イラスト風のシンプルな口（小さめのw）
    private func buildSimpleMouth() -> SKNode {
        let mouth = SKNode()

        let path = CGMutablePath()
        path.move(to: CGPoint(x: -6, y: 0))
        path.addQuadCurve(to: CGPoint(x: -1, y: -4), control: CGPoint(x: -4, y: -4))
        path.addQuadCurve(to: CGPoint(x: 1, y: -4), control: CGPoint(x: 0, y: -3))
        path.addQuadCurve(to: CGPoint(x: 6, y: 0), control: CGPoint(x: 4, y: -4))

        let mouthShape = SKShapeNode(path: path)
        mouthShape.strokeColor = outlineColor
        mouthShape.lineWidth = 2.4
        mouthShape.lineCap = .round
        mouthShape.fillColor = .clear
        mouth.addChild(mouthShape)

        return mouth
    }

    // イラスト風のシンプルな足
    private func buildSimplePaw(color: SKColor) -> SKNode {
        let paw = SKNode()

        let foot = SKShapeNode(ellipseOf: CGSize(width: 16, height: 11))
        foot.fillColor = color
        foot.strokeColor = outlineColor
        foot.lineWidth = catLineWidth
        paw.addChild(foot)

        return paw
    }

    private func buildCuteEye(at pos: CGPoint) -> SKShapeNode {
        // 目全体のコンテナ
        let eyeContainer = SKShapeNode()
        eyeContainer.position = pos
        eyeContainer.zPosition = 2

        // 白目（大きめの楕円）
        let whiteEye = SKShapeNode(ellipseOf: CGSize(width: 20, height: 22))
        whiteEye.fillColor = .white
        whiteEye.strokeColor = outlineColor
        whiteEye.lineWidth = 1.5
        eyeContainer.addChild(whiteEye)

        // 瞳（グラデーション風に2層）
        let outerPupil = SKShapeNode(circleOfRadius: 9)
        outerPupil.position = CGPoint(x: 0, y: -1)
        outerPupil.fillColor = SKColor(red: 0.15, green: 0.15, blue: 0.18, alpha: 1.0)
        outerPupil.strokeColor = .clear
        outerPupil.name = "pupil"
        eyeContainer.addChild(outerPupil)

        // 瞳孔
        let innerPupil = SKShapeNode(circleOfRadius: 5)
        innerPupil.position = CGPoint(x: 0, y: -1)
        innerPupil.fillColor = SKColor(red: 0.05, green: 0.05, blue: 0.08, alpha: 1.0)
        innerPupil.strokeColor = .clear
        innerPupil.name = "pupil"
        eyeContainer.addChild(innerPupil)

        // 大きなハイライト
        let highlight1 = SKShapeNode(circleOfRadius: 4)
        highlight1.position = CGPoint(x: -3, y: 3)
        highlight1.fillColor = .white
        highlight1.strokeColor = .clear
        highlight1.name = "eyeHighlight"
        eyeContainer.addChild(highlight1)

        // 小さなハイライト
        let highlight2 = SKShapeNode(circleOfRadius: 2)
        highlight2.position = CGPoint(x: 3, y: -2)
        highlight2.fillColor = SKColor(white: 1.0, alpha: 0.8)
        highlight2.strokeColor = .clear
        highlight2.name = "eyeHighlight"
        eyeContainer.addChild(highlight2)

        return eyeContainer
    }

    private func buildBlinkableEye(at pos: CGPoint) -> SKShapeNode {
        let eye = SKShapeNode(circleOfRadius: 7)
        eye.position = pos
        eye.fillColor = SKColor(red: 0.2, green: 0.2, blue: 0.22, alpha: 1.0)
        eye.strokeColor = .clear
        eye.zPosition = 2
        return eye
    }

    private func addEyeHighlights(at pos: CGPoint) {
        let hl1 = SKShapeNode(circleOfRadius: 2.5)
        hl1.position = CGPoint(x: pos.x - 2, y: pos.y + 2)
        hl1.fillColor = .white
        hl1.strokeColor = .clear
        hl1.zPosition = 2.1
        hl1.name = "eyeHighlight"
        catNode.addChild(hl1)

        let hl2 = SKShapeNode(circleOfRadius: 1.2)
        hl2.position = CGPoint(x: pos.x + 2, y: pos.y - 1)
        hl2.fillColor = SKColor(white: 1.0, alpha: 0.7)
        hl2.strokeColor = .clear
        hl2.zPosition = 2.1
        hl2.name = "eyeHighlight"
        catNode.addChild(hl2)
    }

    private func performBlink() {
        guard let leftEye = leftEyeNode, let rightEye = rightEyeNode else { return }

        let squish = SKAction.scaleY(to: 0.1, duration: 0.08)
        let restore = SKAction.scaleY(to: 1.0, duration: 0.08)
        let blink = SKAction.sequence([squish, restore])

        // 目全体を縮める（コンテナごと）
        leftEye.run(blink)
        rightEye.run(blink)
    }

    private func buildCuteNose() -> SKShapeNode {
        // 小さくて丸い鼻
        let nose = SKShapeNode(ellipseOf: CGSize(width: 8, height: 6))
        nose.fillColor = SKColor(red: 1.0, green: 0.7, blue: 0.75, alpha: 1.0)
        nose.strokeColor = SKColor(red: 0.85, green: 0.55, blue: 0.6, alpha: 1.0)
        nose.lineWidth = 1

        // 鼻のハイライト
        let highlight = SKShapeNode(circleOfRadius: 1.5)
        highlight.position = CGPoint(x: -1.5, y: 1)
        highlight.fillColor = SKColor(white: 1.0, alpha: 0.6)
        highlight.strokeColor = .clear
        nose.addChild(highlight)

        return nose
    }

    private func buildCuteMouth() -> SKNode {
        let mouth = SKNode()

        // ω型の口（猫らしく）
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -8, y: 0))
        path.addQuadCurve(to: CGPoint(x: -2, y: -5), control: CGPoint(x: -5, y: -4))
        path.addQuadCurve(to: CGPoint(x: 2, y: -5), control: CGPoint(x: 0, y: -2))
        path.addQuadCurve(to: CGPoint(x: 8, y: 0), control: CGPoint(x: 5, y: -4))

        let mouthShape = SKShapeNode(path: path)
        mouthShape.strokeColor = SKColor(red: 0.3, green: 0.25, blue: 0.25, alpha: 1.0)
        mouthShape.lineWidth = 2
        mouthShape.lineCap = .round
        mouthShape.fillColor = .clear
        mouth.addChild(mouthShape)

        return mouth
    }

    private func buildCutePaw(color: SKColor) -> SKNode {
        let paw = SKNode()

        // メインの肉球（大きめ）
        let hand = SKShapeNode(ellipseOf: CGSize(width: 18, height: 14))
        hand.fillColor = color
        hand.strokeColor = outlineColor
        hand.lineWidth = 2
        paw.addChild(hand)

        // 肉球のピンク部分（中央）
        let mainPad = SKShapeNode(ellipseOf: CGSize(width: 8, height: 6))
        mainPad.position = CGPoint(x: 0, y: -1)
        mainPad.fillColor = SKColor(red: 1.0, green: 0.75, blue: 0.8, alpha: 0.8)
        mainPad.strokeColor = .clear
        paw.addChild(mainPad)

        // 小さな肉球（上部に3つ）
        for i in -1...1 {
            let smallPad = SKShapeNode(circleOfRadius: 2)
            smallPad.position = CGPoint(x: CGFloat(i) * 4, y: 4)
            smallPad.fillColor = SKColor(red: 1.0, green: 0.75, blue: 0.8, alpha: 0.8)
            smallPad.strokeColor = .clear
            paw.addChild(smallPad)
        }

        return paw
    }

    private func buildNose() -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 2))
        path.addLine(to: CGPoint(x: -4, y: -3))
        path.addQuadCurve(to: CGPoint(x: 4, y: -3), control: CGPoint(x: 0, y: -5))
        path.closeSubpath()

        let nose = SKShapeNode(path: path)
        nose.fillColor = SKColor(red: 0.25, green: 0.22, blue: 0.2, alpha: 1.0)
        nose.strokeColor = .clear
        return nose
    }

    private func buildMouth() -> SKNode {
        let mouth = SKNode()

        let leftPath = CGMutablePath()
        leftPath.move(to: CGPoint(x: 0, y: 2))
        leftPath.addQuadCurve(to: CGPoint(x: -6, y: -2), control: CGPoint(x: -3, y: 0))
        let left = SKShapeNode(path: leftPath)
        left.strokeColor = outlineColor
        left.lineWidth = 1.5
        left.lineCap = .round
        left.fillColor = .clear
        mouth.addChild(left)

        let rightPath = CGMutablePath()
        rightPath.move(to: CGPoint(x: 0, y: 2))
        rightPath.addQuadCurve(to: CGPoint(x: 6, y: -2), control: CGPoint(x: 3, y: 0))
        let right = SKShapeNode(path: rightPath)
        right.strokeColor = outlineColor
        right.lineWidth = 1.5
        right.lineCap = .round
        right.fillColor = .clear
        mouth.addChild(right)

        return mouth
    }

    private func buildWhiskers(side: CGFloat, baseY: CGFloat) {
        let baseX = side * 17

        for i in 0..<3 {
            let yOffset = CGFloat(i - 1) * 5
            let angle = CGFloat(i - 1) * 0.15 * side
            let path = CGMutablePath()
            path.move(to: CGPoint(x: baseX, y: baseY + yOffset))
            // シンプルな真っ直ぐなひげ
            path.addLine(to: CGPoint(
                x: baseX + side * 18,
                y: baseY + yOffset + angle * 10
            ))

            let whisker = SKShapeNode(path: path)
            whisker.strokeColor = outlineColor
            whisker.lineWidth = 2.5
            whisker.lineCap = .round
            whisker.zPosition = 2
            catNode.addChild(whisker)
        }
    }

    private func addFaceMarkings(headY: CGFloat, headRadius: CGFloat, color: SKColor) {
        // 頭頂部のグレー模様（中央に白い筋を残す）
        let topMarkPath = CGMutablePath()
        let sideY = headY + headRadius * 0.1
        let topY = headY + headRadius * 0.95
        topMarkPath.move(to: CGPoint(x: -headRadius * 0.95, y: sideY))
        topMarkPath.addQuadCurve(
            to: CGPoint(x: 0, y: topY),
            control: CGPoint(x: -headRadius * 0.85, y: headY + headRadius * 0.9)
        )
        topMarkPath.addQuadCurve(
            to: CGPoint(x: headRadius * 0.95, y: sideY),
            control: CGPoint(x: headRadius * 0.85, y: headY + headRadius * 0.9)
        )
        topMarkPath.addQuadCurve(
            to: CGPoint(x: -headRadius * 0.95, y: sideY),
            control: CGPoint(x: 0, y: headY - headRadius * 0.2)
        )
        topMarkPath.closeSubpath()

        let topMark = SKShapeNode(path: topMarkPath)
        topMark.fillColor = color
        topMark.strokeColor = .clear
        topMark.zPosition = 1.02
        catNode.addChild(topMark)

        // 中央の白い筋（ベース色で上から塗る）
        let stripePath = CGMutablePath()
        stripePath.move(to: CGPoint(x: 0, y: topY))
        stripePath.addQuadCurve(
            to: CGPoint(x: -headRadius * 0.2, y: headY + headRadius * 0.05),
            control: CGPoint(x: -headRadius * 0.18, y: headY + headRadius * 0.45)
        )
        stripePath.addQuadCurve(
            to: CGPoint(x: headRadius * 0.2, y: headY + headRadius * 0.05),
            control: CGPoint(x: 0, y: headY - headRadius * 0.08)
        )
        stripePath.addQuadCurve(
            to: CGPoint(x: 0, y: topY),
            control: CGPoint(x: headRadius * 0.18, y: headY + headRadius * 0.45)
        )
        stripePath.closeSubpath()

        let stripe = SKShapeNode(path: stripePath)
        stripe.fillColor = .white
        stripe.strokeColor = .clear
        stripe.zPosition = 1.03
        catNode.addChild(stripe)
    }

    private func buildPaw(color: SKColor) -> SKNode {
        let paw = SKNode()
        let hand = SKShapeNode(ellipseOf: CGSize(width: 16, height: 12))
        hand.fillColor = color
        hand.strokeColor = outlineColor
        hand.lineWidth = 2
        paw.addChild(hand)
        return paw
    }

    private func buildTail(color: SKColor) -> SKNode {
        let tailContainer = SKNode()

        // ぷっくりしたしっぽ（塗りつぶし形状）
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: 0, y: 6))
        tailPath.addCurve(
            to: CGPoint(x: 48, y: 40),
            control1: CGPoint(x: 18, y: 0),
            control2: CGPoint(x: 40, y: 18)
        )
        tailPath.addQuadCurve(to: CGPoint(x: 38, y: 48), control: CGPoint(x: 50, y: 50))
        tailPath.addCurve(
            to: CGPoint(x: 4, y: 16),
            control1: CGPoint(x: 34, y: 34),
            control2: CGPoint(x: 12, y: 16)
        )
        tailPath.closeSubpath()

        let tail = SKShapeNode(path: tailPath)
        tail.fillColor = color
        tail.strokeColor = outlineColor
        tail.lineWidth = catLineWidth
        tailContainer.addChild(tail)

        return tailContainer
    }

    private func buildChefHat() -> SKNode {
        let hat = SKNode()

        // ふわふわの帽子部分
        let puff1 = SKShapeNode(circleOfRadius: 13)
        puff1.position = CGPoint(x: -10, y: 18)
        puff1.fillColor = .white
        puff1.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1.0)
        puff1.lineWidth = 1.5
        hat.addChild(puff1)

        let puff2 = SKShapeNode(circleOfRadius: 15)
        puff2.position = CGPoint(x: 6, y: 20)
        puff2.fillColor = .white
        puff2.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1.0)
        puff2.lineWidth = 1.5
        hat.addChild(puff2)

        let puff3 = SKShapeNode(circleOfRadius: 12)
        puff3.position = CGPoint(x: -2, y: 28)
        puff3.fillColor = .white
        puff3.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1.0)
        puff3.lineWidth = 1.5
        hat.addChild(puff3)

        // 帽子のバンド部分
        let band = SKShapeNode(rectOf: CGSize(width: 42, height: 10), cornerRadius: 3)
        band.position = CGPoint(x: -1, y: 5)
        band.fillColor = .white
        band.strokeColor = SKColor(red: 0.82, green: 0.82, blue: 0.82, alpha: 1.0)
        band.lineWidth = 2
        hat.addChild(band)

        return hat
    }

    // MARK: - 弁当

    private func setupBento() {
        bentoNode = SKShapeNode(rectOf: CGSize(width: 70, height: 45), cornerRadius: 8)
        bentoNode.position = CGPoint(x: size.width * 0.62, y: size.height * 0.28 + 28)
        bentoNode.fillColor = SKColor(red: 0.72, green: 0.53, blue: 0.35, alpha: 1.0)
        bentoNode.strokeColor = SKColor(red: 0.55, green: 0.38, blue: 0.22, alpha: 1.0)
        bentoNode.lineWidth = 2

        let divider = SKShapeNode(rectOf: CGSize(width: 2, height: 35))
        divider.position = .zero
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

    private func startSteamAnimation() {
        let steamAction = SKAction.run { [weak self] in
            self?.addSteam()
        }
        let wait = SKAction.wait(forDuration: 0.8)
        let sequence = SKAction.sequence([steamAction, wait])
        run(SKAction.repeatForever(sequence))
    }

    private func addSteam() {
        let steam = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...5))
        steam.position = CGPoint(
            x: bentoNode.position.x + CGFloat.random(in: -20...20),
            y: bentoNode.position.y + 25
        )
        steam.fillColor = SKColor(white: 1.0, alpha: 0.4)
        steam.strokeColor = .clear
        steam.zPosition = 10
        addChild(steam)

        let rise = SKAction.moveBy(x: CGFloat.random(in: -8...8), y: 30, duration: 1.5)
        let fade = SKAction.fadeOut(withDuration: 1.5)
        let grow = SKAction.scale(to: 1.5, duration: 1.5)
        let group = SKAction.group([rise, fade, grow])
        steam.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    // MARK: - タップ・撫でる

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // 猫の範囲内かチェック
        let catBounds = CGRect(
            x: catNode.position.x - 60,
            y: catNode.position.y - 70,
            width: 120,
            height: 140
        )

        if catBounds.contains(location) {
            isPetting = true
            petStartLocation = location
            petDistance = 0
        } else {
            // 猫以外をタップ→従来のブースト
            gameState?.activateBuff()
            showTapEffect(at: location)
        }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isPetting, let touch = touches.first, let startLoc = petStartLocation else { return }
        let location = touch.location(in: self)

        // 移動距離を累積
        petDistance += abs(location.x - startLoc.x) + abs(location.y - startLoc.y)
        petStartLocation = location

        // 一定距離で「撫でた」と判定
        if petDistance > 30 {
            petDistance = 0
            performPet()
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isPetting && petDistance < 10 {
            // 短いタップだった場合はブースト
            gameState?.activateBuff()
            showCatReaction()
        }
        isPetting = false
        petStartLocation = nil
        petDistance = 0
        showNormalEyes()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isPetting = false
        petStartLocation = nil
        petDistance = 0
        showNormalEyes()
    }

    // MARK: - 撫でる

    private func performPet() {
        // 連続撫でを制限（0.1秒に1回）
        let now = Date()
        guard now.timeIntervalSince(lastPetTime) > 0.1 else { return }
        lastPetTime = now

        // GameStateに通知
        gameState?.petCat()

        // うっとり目に
        showHappyEyes()

        // 触覚フィードバック
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()

        // ハートを射出
        addPetHeart()

        // 時々ゴロゴロ表示
        if Int.random(in: 0...3) == 0 {
            showPurrEffect()
        }

        // 気持ちよさそうに揺れる
        let sway = SKAction.sequence([
            SKAction.rotate(byAngle: 0.03, duration: 0.1),
            SKAction.rotate(byAngle: -0.06, duration: 0.2),
            SKAction.rotate(byAngle: 0.03, duration: 0.1),
        ])
        catNode.run(sway)
    }

    private func showHappyEyes() {
        // 目を細める（幸せそうに）
        leftEyeNode?.yScale = 0.3
        rightEyeNode?.yScale = 0.3
    }

    private func showNormalEyes() {
        // 通常の目に戻す
        let restore = SKAction.scaleY(to: 1.0, duration: 0.2)
        leftEyeNode?.run(restore)
        rightEyeNode?.run(restore)
    }

    private func addPetHeart() {
        let hearts = ["❤️", "💕", "💗", "💖", "🧡"]
        let heart = SKLabelNode(text: hearts.randomElement())
        heart.fontSize = CGFloat.random(in: 16...24)
        heart.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -30...30),
            y: catNode.position.y + CGFloat.random(in: 40...70)
        )
        heart.zPosition = 100
        addChild(heart)

        let rise = SKAction.moveBy(x: CGFloat.random(in: -20...20), y: 50, duration: 0.8)
        let fade = SKAction.fadeOut(withDuration: 0.8)
        let wiggle = SKAction.sequence([
            SKAction.rotate(byAngle: 0.2, duration: 0.1),
            SKAction.rotate(byAngle: -0.4, duration: 0.2),
            SKAction.rotate(byAngle: 0.2, duration: 0.1),
        ])
        heart.run(SKAction.sequence([
            SKAction.group([rise, fade, SKAction.repeatForever(wiggle)]),
            SKAction.removeFromParent()
        ]))
    }

    private func showPurrEffect() {
        let purr = SKLabelNode(text: "ゴロゴロ♪")
        purr.fontSize = 14
        purr.fontName = "HiraginoSans-W6"
        purr.fontColor = SKColor(red: 1.0, green: 0.6, blue: 0.7, alpha: 1.0)
        purr.position = CGPoint(
            x: catNode.position.x + 50,
            y: catNode.position.y + 20
        )
        purr.zPosition = 100
        addChild(purr)

        let fadeInOut = SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.wait(forDuration: 0.8),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ])
        let float = SKAction.moveBy(x: 10, y: 15, duration: 1.3)
        purr.alpha = 0
        purr.run(SKAction.group([fadeInOut, float]))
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
        label.run(SKAction.sequence([SKAction.group([rise, fade]), SKAction.removeFromParent()]))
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
            y: catNode.position.y + 80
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
        // バフ中のキラキラ
        let isAnyBoostActive = gameState?.isBuffActive == true || gameState?.isTreatBoostActive == true
        let isFeverActive = gameState?.isFeverActive == true
        if isAnyBoostActive || isFeverActive {
            sparkleTimer += 1.0 / 60.0
            let interval = isFeverActive ? 0.08 : 0.15
            if sparkleTimer > interval {
                sparkleTimer = 0
                addSparkle(isFever: isFeverActive)
            }
        }

        // 瞬きタイマー
        blinkTimer += 1.0 / 60.0
        if blinkTimer > 3.0 + Double.random(in: 0...2) {
            blinkTimer = 0
            performBlink()
        }
    }

    private func addSparkle(isFever: Bool) {
        let sparkleColors = isFever
            ? [
                SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0),
                SKColor(red: 1.0, green: 0.5, blue: 0.7, alpha: 1.0),
                SKColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1.0),
            ]
            : [
                SKColor.yellow,
                SKColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0),
                SKColor(red: 1.0, green: 0.7, blue: 0.8, alpha: 1.0),
            ]
        let sparkle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
        sparkle.fillColor = sparkleColors.randomElement() ?? .yellow
        sparkle.strokeColor = .clear
        sparkle.position = CGPoint(
            x: catNode.position.x + CGFloat.random(in: -40...40),
            y: catNode.position.y + CGFloat.random(in: -30...70)
        )
        sparkle.alpha = 0.9
        sparkle.setScale(0.3)
        addChild(sparkle)

        let grow = SKAction.scale(to: 1.0, duration: 0.2)
        let fade = SKAction.fadeOut(withDuration: 0.5)
        let drift = SKAction.moveBy(x: CGFloat.random(in: -5...5), y: 15, duration: 0.7)
        sparkle.run(SKAction.sequence([grow, SKAction.group([fade, drift]), SKAction.removeFromParent()]))
    }
}
