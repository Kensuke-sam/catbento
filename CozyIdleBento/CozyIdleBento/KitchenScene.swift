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
    
    // サプライズ行動タイマー
    private var surpriseActionTimer: TimeInterval = 0
    private var lastUpdateTime: TimeInterval?
    private var nextBlinkInterval: TimeInterval = Double.random(in: 3...5)
    private var nextSurpriseInterval: TimeInterval = Double.random(in: 15...30)

    // 茶色いアウトライン（やや細め）
    private let outlineColor = SKColor(red: 0.35, green: 0.22, blue: 0.18, alpha: 1.0)
    private let catLineWidth: CGFloat = 2.8

    override func didMove(to view: SKView) {
        updateBackgroundForTimeOfDay()

        setupBackground()
        setupKitchen()
        setupCat()
        setupBento()
        startSteamAnimation()
    }
    
    // メモリ管理: シーンが破棄される前のクリーンアップ
    override func willMove(from view: SKView) {
        removeAllActions()
        removeAllChildren()
        catNode = nil
        bentoNode = nil
        tailNode = nil
        rightPawNode = nil
        leftEyeNode = nil
        rightEyeNode = nil
    }

    // MARK: - 時間帯による背景色

    private func updateBackgroundForTimeOfDay() {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5...7: // 朝焼け
            backgroundColor = SKColor(red: 1.0, green: 0.94, blue: 0.90, alpha: 1.0)
        case 8...16: // 昼
            backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0)
        case 17...19: // 夕方
            backgroundColor = SKColor(red: 1.0, green: 0.92, blue: 0.88, alpha: 1.0)
        case 20...23, 0...4: // 夜
            backgroundColor = SKColor(red: 0.85, green: 0.88, blue: 0.95, alpha: 1.0)
        default:
            backgroundColor = SKColor(red: 1.0, green: 0.97, blue: 0.92, alpha: 1.0)
        }
    }

    private func windowSkyColor() -> SKColor {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5...7: // 朝焼け（ピンク）
            return SKColor(red: 1.0, green: 0.85, blue: 0.88, alpha: 1.0)
        case 8...16: // 昼（水色）
            return SKColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0)
        case 17...19: // 夕方（オレンジ）
            return SKColor(red: 1.0, green: 0.85, blue: 0.75, alpha: 1.0)
        case 20...23, 0...4: // 夜（紺色）
            return SKColor(red: 0.3, green: 0.35, blue: 0.55, alpha: 1.0)
        default:
            return SKColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0)
        }
    }

    // MARK: - 背景

    private func setupBackground() {
        // 窓（時間帯による色変化）
        let window = SKShapeNode(rectOf: CGSize(width: 80, height: 60), cornerRadius: 4)
        window.position = CGPoint(x: size.width * 0.75, y: size.height * 0.75)
        window.fillColor = windowSkyColor()
        window.strokeColor = SKColor(red: 0.6, green: 0.5, blue: 0.4, alpha: 1.0)
        window.lineWidth = 4
        window.name = "window"
        addChild(window)
        
        // 夜なら星を追加
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 20 || hour <= 4 {
            addStarsToWindow(window)
        }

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

    private func addStarsToWindow(_ window: SKShapeNode) {
        // 小さな星を窓に追加
        let starPositions: [CGPoint] = [
            CGPoint(x: -25, y: 15),
            CGPoint(x: 15, y: 20),
            CGPoint(x: -10, y: -10),
            CGPoint(x: 25, y: -5),
            CGPoint(x: 5, y: 10),
        ]
        
        for (index, pos) in starPositions.enumerated() {
            // オリジナル星（4角形のダイヤモンド）
            let starSize = CGFloat.random(in: 3...6)
            let star = SKShapeNode()
            let starPath = CGMutablePath()
            starPath.move(to: CGPoint(x: 0, y: starSize))
            starPath.addLine(to: CGPoint(x: starSize * 0.3, y: 0))
            starPath.addLine(to: CGPoint(x: 0, y: -starSize))
            starPath.addLine(to: CGPoint(x: -starSize * 0.3, y: 0))
            starPath.closeSubpath()
            star.path = starPath
            star.fillColor = SKColor(red: 1.0, green: 1.0, blue: 0.9, alpha: 0.9)
            star.strokeColor = .clear
            star.position = pos
            star.zPosition = 0.5
            window.addChild(star)
            
            // 瞬きアニメーション
            let delay = SKAction.wait(forDuration: Double(index) * 0.3)
            let twinkle = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.3, duration: 0.8),
                SKAction.fadeAlpha(to: 1.0, duration: 0.8),
            ])
            star.run(SKAction.sequence([delay, SKAction.repeatForever(twinkle)]))
        }
        
        // オリジナル月（三日月シェイプ）
        let moon = SKShapeNode()
        let moonPath = CGMutablePath()
        let moonRadius: CGFloat = 8
        moonPath.addArc(center: .zero, radius: moonRadius, startAngle: -.pi * 0.3, endAngle: .pi * 0.3, clockwise: false)
        moonPath.addArc(center: CGPoint(x: 4, y: 0), radius: moonRadius * 0.7, startAngle: .pi * 0.4, endAngle: -.pi * 0.4, clockwise: true)
        moonPath.closeSubpath()
        moon.path = moonPath
        moon.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.7, alpha: 1.0)
        moon.strokeColor = .clear
        moon.position = CGPoint(x: -20, y: 18)
        moon.zPosition = 0.4
        window.addChild(moon)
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
            // サバトラ（参考イラストに寄せたグレー）
            return CatStyle(
                baseColor: .white,
                markingColor: SKColor(red: 0.68, green: 0.7, blue: 0.73, alpha: 1.0),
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
        catNode.position = CGPoint(x: size.width * 0.35, y: size.height * 0.28 + 62)

        // しっぽ（細長め）
        tailNode = buildTail(color: style.markingColor ?? style.earColor)
        tailNode.position = CGPoint(x: 34, y: -22)
        catNode.addChild(tailNode)

        // 体（長めで自然な比率）
        let body = SKShapeNode(ellipseOf: CGSize(width: 60, height: 80))
        body.position = CGPoint(x: 0, y: -34)
        body.fillColor = style.baseColor
        body.strokeColor = outlineColor
        body.lineWidth = catLineWidth
        catNode.addChild(body)

        // 体の模様（右側の大きな斑）
        if let mc = style.markingColor {
            let bodyMark = SKShapeNode(ellipseOf: CGSize(width: 32, height: 50))
            bodyMark.position = CGPoint(x: 14, y: -34)
            bodyMark.fillColor = mc
            bodyMark.strokeColor = .clear
            bodyMark.zPosition = 0.1
            catNode.addChild(bodyMark)
        }

        // 頭（体に対して小さめ）
        let headRadius: CGFloat = 30
        let headY: CGFloat = 24
        let head = SKShapeNode(circleOfRadius: headRadius)
        head.position = CGPoint(x: 0, y: headY)
        head.fillColor = style.baseColor
        head.strokeColor = outlineColor
        head.lineWidth = catLineWidth
        head.zPosition = 1
        catNode.addChild(head)

        // 顔の白い部分（控えめなマズル）
        let muzzle = SKShapeNode(ellipseOf: CGSize(width: 24, height: 16))
        muzzle.position = CGPoint(x: 0, y: headY - 6)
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
        leftEar.position = CGPoint(x: -22, y: headY + headRadius - 4)
        leftEar.zPosition = 0.5
        catNode.addChild(leftEar)

        let rightEar = buildRoundEar(flipped: true, outerColor: style.markingColor ?? style.earColor)
        rightEar.position = CGPoint(x: 22, y: headY + headRadius - 4)
        rightEar.zPosition = 0.5
        catNode.addChild(rightEar)

        // 目（アーモンド形＋縦長の瞳孔）
        leftEyeNode = buildSimpleEye(at: CGPoint(x: -12, y: headY + 3))
        catNode.addChild(leftEyeNode!)

        rightEyeNode = buildSimpleEye(at: CGPoint(x: 12, y: headY + 3))
        catNode.addChild(rightEyeNode!)

        // 鼻（小さな三角）
        let nose = buildSimpleNose()
        nose.position = CGPoint(x: 0, y: headY - 6)
        nose.zPosition = 2
        catNode.addChild(nose)

        // 口（控えめな曲線）
        let mouth = buildSimpleMouth()
        mouth.position = CGPoint(x: 0, y: headY - 11)
        mouth.zPosition = 2
        catNode.addChild(mouth)

        // ひげ
        buildWhiskers(side: -1, baseY: headY - 9)
        buildWhiskers(side: 1, baseY: headY - 9)

        // 前足（細め）
        let leftPaw = buildSimplePaw(color: style.baseColor)
        leftPaw.position = CGPoint(x: -10, y: -74)
        leftPaw.zPosition = 2
        catNode.addChild(leftPaw)

        rightPawNode = buildSimplePaw(color: style.baseColor)
        rightPawNode.position = CGPoint(x: 10, y: -74)
        rightPawNode.zPosition = 2
        catNode.addChild(rightPawNode)

        // コック帽
        let hat = buildChefHat()
        hat.position = CGPoint(x: 0, y: headY + headRadius + 1)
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

        // 角を少し尖らせた外耳
        let outerPath = CGMutablePath()
        outerPath.move(to: CGPoint(x: sign * -13, y: 0))
        outerPath.addQuadCurve(to: CGPoint(x: sign * 0, y: 26), control: CGPoint(x: sign * -8, y: 24))
        outerPath.addQuadCurve(to: CGPoint(x: sign * 13, y: 0), control: CGPoint(x: sign * 8, y: 24))
        outerPath.addQuadCurve(to: CGPoint(x: sign * -13, y: 0), control: CGPoint(x: sign * 0, y: -2))
        outerPath.closeSubpath()

        let outer = SKShapeNode(path: outerPath)
        outer.fillColor = outerColor
        outer.strokeColor = outlineColor
        outer.lineWidth = catLineWidth
        ear.addChild(outer)

        // ピンクの内耳
        let innerPath = CGMutablePath()
        innerPath.move(to: CGPoint(x: sign * -5, y: 6))
        innerPath.addQuadCurve(to: CGPoint(x: sign * 0, y: 18), control: CGPoint(x: sign * -3, y: 16))
        innerPath.addQuadCurve(to: CGPoint(x: sign * 5, y: 6), control: CGPoint(x: sign * 3, y: 16))
        innerPath.addQuadCurve(to: CGPoint(x: sign * -5, y: 6), control: CGPoint(x: sign * 0, y: 4))
        innerPath.closeSubpath()

        let inner = SKShapeNode(path: innerPath)
        inner.fillColor = SKColor(red: 0.95, green: 0.75, blue: 0.75, alpha: 1.0)
        inner.strokeColor = .clear
        ear.addChild(inner)

        return ear
    }

    // 可愛らしい丸い目
    private func buildSimpleEye(at pos: CGPoint) -> SKShapeNode {
        let eye = SKShapeNode()
        eye.position = pos
        eye.zPosition = 2

        // 白目(丸い楕円)
        let sclera = SKShapeNode(ellipseOf: CGSize(width: 14, height: 16))
        sclera.fillColor = SKColor(red: 0.98, green: 0.98, blue: 0.95, alpha: 1.0)
        sclera.strokeColor = outlineColor
        sclera.lineWidth = 1.2
        eye.addChild(sclera)

        // 虹彩(やや大きめの円)
        let iris = SKShapeNode(circleOfRadius: 5.5)
        iris.position = CGPoint(x: 0, y: -1)
        iris.fillColor = SKColor(red: 0.4, green: 0.6, blue: 0.4, alpha: 1.0)
        iris.strokeColor = .clear
        eye.addChild(iris)

        // 瞳孔(小さな円)
        let pupil = SKShapeNode(circleOfRadius: 2.5)
        pupil.position = CGPoint(x: 0, y: -1)
        pupil.fillColor = SKColor(red: 0.1, green: 0.1, blue: 0.12, alpha: 1.0)
        pupil.strokeColor = .clear
        eye.addChild(pupil)

        // 大きなハイライト(キラキラ感)
        let highlight1 = SKShapeNode(circleOfRadius: 2.0)
        highlight1.position = CGPoint(x: -1.5, y: 1.5)
        highlight1.fillColor = .white
        highlight1.strokeColor = .clear
        eye.addChild(highlight1)

        // 小さなハイライト
        let highlight2 = SKShapeNode(circleOfRadius: 1.0)
        highlight2.position = CGPoint(x: 1.5, y: -2)
        highlight2.fillColor = SKColor(white: 1.0, alpha: 0.7)
        highlight2.strokeColor = .clear
        eye.addChild(highlight2)

        return eye
    }

    // 小さな三角の鼻
    private func buildSimpleNose() -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 3))
        path.addLine(to: CGPoint(x: -3.2, y: -2))
        path.addQuadCurve(to: CGPoint(x: 3.2, y: -2), control: CGPoint(x: 0, y: -4))
        path.closeSubpath()

        let nose = SKShapeNode(path: path)
        nose.fillColor = SKColor(red: 0.92, green: 0.68, blue: 0.68, alpha: 1.0)
        nose.strokeColor = SKColor(red: 0.75, green: 0.5, blue: 0.5, alpha: 1.0)
        nose.lineWidth = 1.0
        return nose
    }

    // 控えめな口
    private func buildSimpleMouth() -> SKNode {
        let mouth = SKNode()

        let philtrumPath = CGMutablePath()
        philtrumPath.move(to: CGPoint(x: 0, y: 2))
        philtrumPath.addLine(to: CGPoint(x: 0, y: -2))
        let philtrum = SKShapeNode(path: philtrumPath)
        philtrum.strokeColor = outlineColor
        philtrum.lineWidth = 1.4
        philtrum.lineCap = .round
        mouth.addChild(philtrum)

        let leftPath = CGMutablePath()
        leftPath.move(to: CGPoint(x: 0, y: -2))
        leftPath.addQuadCurve(to: CGPoint(x: -5, y: -4), control: CGPoint(x: -2.5, y: -2.5))
        let left = SKShapeNode(path: leftPath)
        left.strokeColor = outlineColor
        left.lineWidth = 1.6
        left.lineCap = .round
        left.fillColor = .clear
        mouth.addChild(left)

        let rightPath = CGMutablePath()
        rightPath.move(to: CGPoint(x: 0, y: -2))
        rightPath.addQuadCurve(to: CGPoint(x: 5, y: -4), control: CGPoint(x: 2.5, y: -2.5))
        let right = SKShapeNode(path: rightPath)
        right.strokeColor = outlineColor
        right.lineWidth = 1.6
        right.lineCap = .round
        right.fillColor = .clear
        mouth.addChild(right)

        return mouth
    }

    // イラスト風のシンプルな足
    private func buildSimplePaw(color: SKColor) -> SKNode {
        let paw = SKNode()

        let leg = SKShapeNode(rectOf: CGSize(width: 10, height: 20), cornerRadius: 4)
        leg.position = CGPoint(x: 0, y: 4)
        leg.fillColor = color
        leg.strokeColor = outlineColor
        leg.lineWidth = catLineWidth
        paw.addChild(leg)

        let foot = SKShapeNode(ellipseOf: CGSize(width: 12, height: 6))
        foot.position = CGPoint(x: 0, y: -8)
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
        let baseX = side * 11

        for i in 0..<3 {
            let yOffset = CGFloat(i - 1) * 4
            let angle = CGFloat(i - 1) * 0.08 * side
            let path = CGMutablePath()
            path.move(to: CGPoint(x: baseX, y: baseY + yOffset))
            // シンプルな真っ直ぐなひげ
            path.addLine(to: CGPoint(
                x: baseX + side * 18,
                y: baseY + yOffset + angle * 10
            ))

            let whisker = SKShapeNode(path: path)
            whisker.strokeColor = outlineColor
            whisker.lineWidth = 2.0
            whisker.lineCap = .round
            whisker.zPosition = 2
            catNode.addChild(whisker)
        }
    }

    private func addFaceMarkings(headY: CGFloat, headRadius: CGFloat, color: SKColor) {
        // 頭頂部のグレー模様（中央に白い筋を残す）
        let topMarkPath = CGMutablePath()
        let sideY = headY + headRadius * 0.08
        let topY = headY + headRadius * 0.98
        topMarkPath.move(to: CGPoint(x: -headRadius * 0.98, y: sideY))
        topMarkPath.addQuadCurve(
            to: CGPoint(x: 0, y: topY),
            control: CGPoint(x: -headRadius * 0.8, y: headY + headRadius * 0.95)
        )
        topMarkPath.addQuadCurve(
            to: CGPoint(x: headRadius * 0.98, y: sideY),
            control: CGPoint(x: headRadius * 0.8, y: headY + headRadius * 0.95)
        )
        topMarkPath.addQuadCurve(
            to: CGPoint(x: -headRadius * 0.98, y: sideY),
            control: CGPoint(x: 0, y: headY - headRadius * 0.3)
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
            to: CGPoint(x: -headRadius * 0.22, y: headY - headRadius * 0.05),
            control: CGPoint(x: -headRadius * 0.2, y: headY + headRadius * 0.45)
        )
        stripePath.addQuadCurve(
            to: CGPoint(x: headRadius * 0.22, y: headY - headRadius * 0.05),
            control: CGPoint(x: 0, y: headY - headRadius * 0.12)
        )
        stripePath.addQuadCurve(
            to: CGPoint(x: 0, y: topY),
            control: CGPoint(x: headRadius * 0.2, y: headY + headRadius * 0.45)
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

        // しっぽ（細長め・ゆるいカーブ）
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: 0, y: 4))
        tailPath.addCurve(
            to: CGPoint(x: 58, y: 24),
            control1: CGPoint(x: 20, y: -4),
            control2: CGPoint(x: 48, y: 0)
        )
        tailPath.addCurve(
            to: CGPoint(x: 46, y: 60),
            control1: CGPoint(x: 72, y: 44),
            control2: CGPoint(x: 62, y: 68)
        )
        tailPath.addCurve(
            to: CGPoint(x: 30, y: 56),
            control1: CGPoint(x: 40, y: 64),
            control2: CGPoint(x: 34, y: 60)
        )
        tailPath.addCurve(
            to: CGPoint(x: 10, y: 22),
            control1: CGPoint(x: 22, y: 46),
            control2: CGPoint(x: 16, y: 30)
        )
        tailPath.addQuadCurve(to: CGPoint(x: 0, y: 4), control: CGPoint(x: 2, y: 10))
        tailPath.closeSubpath()

        let tail = SKShapeNode(path: tailPath)
        tail.fillColor = color
        tail.strokeColor = outlineColor
        tail.lineWidth = catLineWidth
        tailContainer.addChild(tail)
        tailContainer.setScale(0.92)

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
        // コンボを加算
        gameState?.incrementCombo()

        // コンボ表示
        if let combo = gameState?.currentCombo, combo > 0 && combo % 10 == 0 {
            showComboEffect(combo: combo)
        }

        // うっとり目に
        showHappyEyes()

        // 触覚フィードバック（コンボと気分に応じて変化）
        let combo = gameState?.currentCombo ?? 0
        let isFever = gameState?.isFeverActive == true
        
        if isFever {
            // フィーバー中は強めのフィードバック
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred(intensity: 0.8)
        } else if combo >= 50 {
            // 高コンボ時は力強いフィードバック
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred(intensity: 1.0)
        } else if combo >= 20 {
            // 中コンボ時はミディアム
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred(intensity: 0.6)
        } else {
            // 通常時はソフト
            let generator = UIImpactFeedbackGenerator(style: .soft)
            generator.impactOccurred()
        }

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
        let hearts = ["â¤ï¸", "â¤ï¸", "â¤ï¸", "â¤ï¸", "â¤ï¸"]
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
        // 気分に応じた擬音語バリエーション
        let catMood = gameState?.catMood ?? .happy
        let purrVariants: [(text: String, color: SKColor)]
        
        switch catMood {
        case .happy, .playful:
            purrVariants = [
                ("ゴロゴロ♪", SKColor(red: 1.0, green: 0.6, blue: 0.7, alpha: 1.0)),
                ("にゃー♡", SKColor(red: 1.0, green: 0.5, blue: 0.6, alpha: 1.0)),
                ("ご機嫌♪", SKColor(red: 0.9, green: 0.7, blue: 0.3, alpha: 1.0)),
            ]
        case .excited:
            purrVariants = [
                ("わーい！", SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)),
                ("大好き♡", SKColor(red: 1.0, green: 0.4, blue: 0.5, alpha: 1.0)),
                ("にゃにゃ！", SKColor(red: 0.9, green: 0.6, blue: 0.8, alpha: 1.0)),
            ]
        case .loving:
            purrVariants = [
                ("スリスリ♡", SKColor(red: 1.0, green: 0.5, blue: 0.7, alpha: 1.0)),
                ("だいすき♡", SKColor(red: 1.0, green: 0.4, blue: 0.55, alpha: 1.0)),
                ("ゴロにゃん", SKColor(red: 0.95, green: 0.6, blue: 0.65, alpha: 1.0)),
            ]
        case .sleepy:
            purrVariants = [
                ("ふにゃ〜", SKColor(red: 0.7, green: 0.7, blue: 0.9, alpha: 1.0)),
                ("むにゃ…", SKColor(red: 0.6, green: 0.6, blue: 0.85, alpha: 1.0)),
                ("zzZ…", SKColor(red: 0.65, green: 0.65, blue: 0.88, alpha: 1.0)),
            ]
        case .hungry:
            purrVariants = [
                ("おなかへった", SKColor(red: 0.9, green: 0.7, blue: 0.5, alpha: 1.0)),
                ("ごはん…", SKColor(red: 0.85, green: 0.65, blue: 0.45, alpha: 1.0)),
                ("にゃ〜ん", SKColor(red: 0.88, green: 0.68, blue: 0.5, alpha: 1.0)),
            ]
        }
        
        let variant = purrVariants.randomElement() ?? purrVariants[0]
        
        let purr = SKLabelNode(text: variant.text)
        purr.fontSize = 14
        purr.fontName = "HiraginoSans-W6"
        purr.fontColor = variant.color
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

    private func showComboEffect(combo: Int) {
        // コンボ数表示
        let comboLabel = SKLabelNode(text: "\(combo) COMBO!")
        comboLabel.fontSize = 28
        comboLabel.fontName = "HiraginoSans-W7"
        comboLabel.fontColor = SKColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0)
        comboLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.65)
        comboLabel.zPosition = 150
        comboLabel.setScale(0.3)
        addChild(comboLabel)

        // ポップアニメーション
        let pop = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1),
        ])
        let wait = SKAction.wait(forDuration: 0.8)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let rise = SKAction.moveBy(x: 0, y: 30, duration: 1.25)

        comboLabel.run(SKAction.sequence([
            pop,
            SKAction.group([wait, rise]),
            fadeOut,
            SKAction.removeFromParent()
        ]))

        // マイルストーン時は追加エフェクト
        if ComboConfig.milestones.contains(combo) {
            showMilestoneEffect(combo: combo)
        }
        
        // 100コンボ達成時はレインボーリングエフェクト
        if combo == 100 {
            showRainbowExplosion()
        }

        // 触覚フィードバック
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    private func showRainbowExplosion() {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let rainbowColors: [SKColor] = [
            .red, .orange, .yellow, .green, .cyan, .blue, .purple
        ]
        
        // レインボーリング
        for (index, color) in rainbowColors.enumerated() {
            let ring = SKShapeNode(circleOfRadius: 20)
            ring.strokeColor = color
            ring.fillColor = .clear
            ring.lineWidth = 3
            ring.position = center
            ring.zPosition = 160
            ring.setScale(0)
            addChild(ring)
            
            let delay = SKAction.wait(forDuration: Double(index) * 0.05)
            let expand = SKAction.scale(to: 8, duration: 0.6)
            let fade = SKAction.fadeOut(withDuration: 0.4)
            
            ring.run(SKAction.sequence([
                delay,
                SKAction.group([expand, fade]),
                SKAction.removeFromParent()
            ]))
        }
        
        // レインボースター飛散
        for i in 0..<12 {
            let angle = CGFloat(i) * (.pi * 2 / 12)
            let star = SKShapeNode()
            let starPath = CGMutablePath()
            let starSize: CGFloat = 10
            for j in 0..<5 {
                let outerAngle = CGFloat(j) * (.pi * 2 / 5) - .pi / 2
                let innerAngle = outerAngle + .pi / 5
                let outerPoint = CGPoint(x: cos(outerAngle) * starSize, y: sin(outerAngle) * starSize)
                let innerPoint = CGPoint(x: cos(innerAngle) * starSize * 0.4, y: sin(innerAngle) * starSize * 0.4)
                if j == 0 {
                    starPath.move(to: outerPoint)
                } else {
                    starPath.addLine(to: outerPoint)
                }
                starPath.addLine(to: innerPoint)
            }
            starPath.closeSubpath()
            star.path = starPath
            star.fillColor = rainbowColors[i % rainbowColors.count]
            star.strokeColor = .clear
            star.position = center
            star.zPosition = 161
            addChild(star)
            
            let targetX = center.x + cos(angle) * 150
            let targetY = center.y + sin(angle) * 150
            let fly = SKAction.move(to: CGPoint(x: targetX, y: targetY), duration: 0.5)
            let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.5)
            let fade = SKAction.fadeOut(withDuration: 0.3)
            
            star.run(SKAction.sequence([
                SKAction.group([fly, rotate]),
                fade,
                SKAction.removeFromParent()
            ]))
        }
        
        // 強い触覚フィードバック
        let heavy = UIImpactFeedbackGenerator(style: .heavy)
        heavy.impactOccurred()
    }

    private func showMilestoneEffect(combo: Int) {
        // 画面全体にキラキラ
        for _ in 0..<15 {
            let sparkle = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...8))
            sparkle.fillColor = [
                SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0),
                SKColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1.0),
                SKColor(red: 1.0, green: 0.5, blue: 0.8, alpha: 1.0),
            ].randomElement() ?? SKColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)
            sparkle.strokeColor = .clear
            sparkle.position = CGPoint(
                x: CGFloat.random(in: 50...(size.width - 50)),
                y: CGFloat.random(in: size.height * 0.3...(size.height * 0.8))
            )
            sparkle.zPosition = 140
            sparkle.setScale(0)
            addChild(sparkle)

            let delay = SKAction.wait(forDuration: Double.random(in: 0...0.3))
            let grow = SKAction.scale(to: 1.0, duration: 0.2)
            let fade = SKAction.fadeOut(withDuration: 0.5)
            let drift = SKAction.moveBy(
                x: CGFloat.random(in: -30...30),
                y: CGFloat.random(in: 20...50),
                duration: 0.7
            )

            sparkle.run(SKAction.sequence([
                delay,
                grow,
                SKAction.group([fade, drift]),
                SKAction.removeFromParent()
            ]))
        }

        // ボーナステキスト
        let bonusLabel = SKLabelNode(text: "ð BONUS!")
        bonusLabel.fontSize = 20
        bonusLabel.fontName = "HiraginoSans-W6"
        bonusLabel.fontColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0)
        bonusLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.55)
        bonusLabel.zPosition = 151
        bonusLabel.alpha = 0
        addChild(bonusLabel)

        let fadeIn = SKAction.fadeIn(withDuration: 0.2)
        let wait = SKAction.wait(forDuration: 1.0)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        bonusLabel.run(SKAction.sequence([
            fadeIn, wait, fadeOut,
            SKAction.removeFromParent()
        ]))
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

    private var coinSpawnTimer: TimeInterval = 0

    override func update(_ currentTime: TimeInterval) {
        let delta = deltaTime(for: currentTime)
        guard delta > 0 else { return }

        // バフ中のキラキラ
        let isAnyBoostActive = gameState?.isBuffActive == true || gameState?.isTreatBoostActive == true
        let isFeverActive = gameState?.isFeverActive == true
        if isAnyBoostActive || isFeverActive {
            sparkleTimer += delta
            let interval = isFeverActive ? 0.08 : 0.15
            if sparkleTimer > interval {
                sparkleTimer = 0
                addSparkle(isFever: isFeverActive)
            }
        }

        // 瞬きタイマー
        blinkTimer += delta
        if blinkTimer > nextBlinkInterval {
            blinkTimer = 0
            nextBlinkInterval = Double.random(in: 3...5)
            performBlink()
        }

        // コインが飛び出すアニメーション（レートに応じて頻度変化）
        let currentRate = gameState?.currentRate ?? 0.4
        let coinInterval = max(0.3, 2.0 / currentRate)
        coinSpawnTimer += delta
        if coinSpawnTimer > coinInterval {
            coinSpawnTimer = 0
            spawnCoinFromBento(isFever: isFeverActive)
        }
        
        // サプライズ行動（ランダムで猿が動く）
        surpriseActionTimer += delta
        if surpriseActionTimer > nextSurpriseInterval {
            surpriseActionTimer = 0
            nextSurpriseInterval = Double.random(in: 15...30)
            performSurpriseAction()
        }
    }

    private func deltaTime(for currentTime: TimeInterval) -> TimeInterval {
        guard let lastUpdateTime else {
            self.lastUpdateTime = currentTime
            return 0
        }

        self.lastUpdateTime = currentTime
        let rawDelta = currentTime - lastUpdateTime
        return max(0, min(rawDelta, 0.25))
    }
    
    // MARK: - サプライズ行動
    
    private func performSurpriseAction() {
        let action = Int.random(in: 0...3)
        
        switch action {
        case 0:
            performYawn()
        case 1:
            performStretch()
        case 2:
            performEarTwitch()
        default:
            performTailWag()
        }
    }
    
    private func performYawn() {
        // あくびアニメーション
        let yawnLabel = SKLabelNode(text: "ふぁ〜あ")
        yawnLabel.fontSize = 14
        yawnLabel.fontName = "HiraginoSans-W6"
        yawnLabel.fontColor = SKColor(red: 0.9, green: 0.7, blue: 0.8, alpha: 1.0)
        yawnLabel.position = CGPoint(x: catNode.position.x + 40, y: catNode.position.y + 30)
        yawnLabel.zPosition = 100
        yawnLabel.alpha = 0
        addChild(yawnLabel)
        
        // 口を開ける（猫ノードを少し拡大）
        let openMouth = SKAction.sequence([
            SKAction.scaleY(to: 1.1, duration: 0.4),
            SKAction.wait(forDuration: 0.8),
            SKAction.scaleY(to: 1.0, duration: 0.3)
        ])
        catNode.run(openMouth)
        
        let textAnim = SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.wait(forDuration: 1.0),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ])
        yawnLabel.run(textAnim)
    }
    
    private func performStretch() {
        // 伸びアニメーション
        let stretchLabel = SKLabelNode(text: "のび〜")
        stretchLabel.fontSize = 14
        stretchLabel.fontName = "HiraginoSans-W6"
        stretchLabel.fontColor = SKColor(red: 0.6, green: 0.8, blue: 0.7, alpha: 1.0)
        stretchLabel.position = CGPoint(x: catNode.position.x + 40, y: catNode.position.y + 20)
        stretchLabel.zPosition = 100
        stretchLabel.alpha = 0
        addChild(stretchLabel)
        
        // 体を伸ばす
        let stretch = SKAction.sequence([
            SKAction.group([
                SKAction.scaleX(to: 1.15, duration: 0.5),
                SKAction.scaleY(to: 0.9, duration: 0.5)
            ]),
            SKAction.wait(forDuration: 0.5),
            SKAction.group([
                SKAction.scaleX(to: 1.0, duration: 0.4),
                SKAction.scaleY(to: 1.0, duration: 0.4)
            ])
        ])
        catNode.run(stretch)
        
        let textAnim = SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.2),
            SKAction.wait(forDuration: 1.0),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ])
        stretchLabel.run(textAnim)
    }
    
    private func performEarTwitch() {
        // 耳ピク（小さな動き）
        let twitch = SKAction.sequence([
            SKAction.rotate(byAngle: 0.05, duration: 0.05),
            SKAction.rotate(byAngle: -0.1, duration: 0.1),
            SKAction.rotate(byAngle: 0.05, duration: 0.05)
        ])
        catNode.run(SKAction.repeat(twitch, count: 2))
    }
    
    private func performTailWag() {
        // しっぽ振り
        guard let tail = tailNode else { return }
        let wag = SKAction.sequence([
            SKAction.rotate(byAngle: 0.3, duration: 0.15),
            SKAction.rotate(byAngle: -0.6, duration: 0.3),
            SKAction.rotate(byAngle: 0.3, duration: 0.15)
        ])
        tail.run(SKAction.repeat(wag, count: 3))
    }

    private func spawnCoinFromBento(isFever: Bool) {
        // オリジナルコインアイコン（シェイプベース）
        let coinSize = isFever ? CGFloat.random(in: 10...14) : CGFloat.random(in: 7...11)
        let coin = SKShapeNode(circleOfRadius: coinSize)
        
        if isFever {
            // フィーバー時はゴールデン
            coin.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0)
            coin.strokeColor = SKColor(red: 0.9, green: 0.7, blue: 0.1, alpha: 1.0)
            coin.lineWidth = 2
            
            // 内側の円
            let innerRing = SKShapeNode(circleOfRadius: coinSize * 0.6)
            innerRing.fillColor = .clear
            innerRing.strokeColor = SKColor(red: 0.95, green: 0.75, blue: 0.15, alpha: 0.8)
            innerRing.lineWidth = 1.5
            coin.addChild(innerRing)
        } else {
            // 通常コイン
            coin.fillColor = SKColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 1.0)
            coin.strokeColor = SKColor(red: 0.85, green: 0.7, blue: 0.2, alpha: 1.0)
            coin.lineWidth = 1.5
        }
        
        coin.position = CGPoint(
            x: bentoNode.position.x + CGFloat.random(in: -25...25),
            y: bentoNode.position.y + 15
        )
        coin.zPosition = 15
        coin.alpha = 0
        addChild(coin)

        // アニメーション
        let fadeIn = SKAction.fadeIn(withDuration: 0.15)
        let rise = SKAction.moveBy(
            x: CGFloat.random(in: -15...15),
            y: CGFloat.random(in: 35...55),
            duration: isFever ? 0.6 : 0.8
        )
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let scaleUp = SKAction.scale(to: isFever ? 1.3 : 1.1, duration: 0.2)
        let scaleDown = SKAction.scale(to: 0.7, duration: 0.6)
        let rotate = SKAction.rotate(byAngle: CGFloat.random(in: -0.3...0.3), duration: 0.8)

        let animation = SKAction.sequence([
            fadeIn,
            SKAction.group([rise, SKAction.sequence([scaleUp, scaleDown]), rotate]),
            fadeOut,
            SKAction.removeFromParent()
        ])

        // フィーバー時は追加キラキラ
        if isFever && Int.random(in: 0...2) == 0 {
            let goldSparkle = SKShapeNode(circleOfRadius: 3)
            goldSparkle.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0)
            goldSparkle.strokeColor = .clear
            goldSparkle.position = coin.position
            goldSparkle.zPosition = 14
            addChild(goldSparkle)
            
            let sparkleAnim = SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: CGFloat.random(in: -20...20), y: 40, duration: 0.5),
                    SKAction.fadeOut(withDuration: 0.5),
                    SKAction.scale(to: 0.3, duration: 0.5)
                ]),
                SKAction.removeFromParent()
            ])
            goldSparkle.run(sparkleAnim)
        }

        coin.run(animation)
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
