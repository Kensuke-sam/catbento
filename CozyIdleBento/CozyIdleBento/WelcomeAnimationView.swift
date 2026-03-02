import SwiftUI

/// 🐱 起動時のお出迎え演出ビュー
/// 猫がダッシュで画面に登場し、プレイヤーを出迎える
struct WelcomeAnimationView: View {
    @Binding var showWelcome: Bool
    var timeSinceLastOpen: TimeInterval
    
    @State private var catPosition: CGFloat = -150
    @State private var catScale: CGFloat = 1.0
    @State private var showHearts = false
    @State private var showMessage = false
    @State private var bounceEffect = false
    @State private var showSparkles = false
    @State private var messageOpacity: Double = 0
    
    // 離れた時間に応じたリアクション
    private var reaction: WelcomeReaction {
        if timeSinceLastOpen < 60 { // 1分以内
            return .quick
        } else if timeSinceLastOpen < 3600 { // 1時間以内
            return .normal
        } else if timeSinceLastOpen < 86400 { // 24時間以内
            return .happy
        } else {
            return .excited // 1日以上
        }
    }
    
    var body: some View {
        ZStack {
            // 背景
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.95, blue: 0.88),
                    Color(red: 1.0, green: 0.92, blue: 0.85)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // キラキラ背景エフェクト
            if showSparkles {
                SparkleBackgroundEffect()
            }
            
            VStack(spacing: 0) {
                Spacer()
                
                // 猫の登場エリア
                ZStack {
                    // 猫本体
                    WelcomeCatCharacter(reaction: reaction, bouncing: bounceEffect)
                        .scaleEffect(catScale)
                        .offset(x: catPosition)
                    
                    // ハートエフェクト
                    if showHearts {
                        HeartsEffect(intensity: reaction.heartCount)
                    }
                }
                .frame(height: 200)
                
                // 挨拶メッセージ
                if showMessage {
                    VStack(spacing: 8) {
                        Text(reaction.greeting)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(Color(red: 0.6, green: 0.4, blue: 0.3))
                        
                        Text(reaction.subMessage)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(Color(red: 0.6, green: 0.4, blue: 0.3).opacity(0.7))
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.85))
                            .shadow(color: Color.orange.opacity(0.15), radius: 10, y: 4)
                    )
                    .opacity(messageOpacity)
                    .scaleEffect(messageOpacity > 0.5 ? 1.0 : 0.8)
                }
                
                Spacer()
                
                // タップで続行
                if showMessage {
                    Text("タップして始める")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.gray)
                        .opacity(0.6)
                        .padding(.bottom, 50)
                }
            }
        }
        .onAppear {
            startAnimation()
        }
        .onTapGesture {
            if showMessage {
                dismissAnimation()
            }
        }
    }
    
    private func startAnimation() {
        // 1. キラキラ背景
        withAnimation(.easeIn(duration: 0.3)) {
            showSparkles = true
        }
        
        // 2. 猫がダッシュで登場
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7, blendDuration: 0)) {
                catPosition = 0
            }
        }
        
        // 3. 猫のバウンス
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            bounceEffect = true
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        
        // 4. ハート出現
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation {
                showHearts = true
            }
        }
        
        // 5. メッセージ表示
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            showMessage = true
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                messageOpacity = 1.0
            }
        }
    }
    
    private func dismissAnimation() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        withAnimation(.easeOut(duration: 0.3)) {
            messageOpacity = 0
            catPosition = 200
            showSparkles = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showWelcome = false
        }
    }
}

// MARK: - リアクション定義

enum WelcomeReaction {
    case quick      // すぐ戻ってきた
    case normal     // 普通
    case happy      // 嬉しい
    case excited    // 大喜び
    
    var greeting: String {
        switch self {
        case .quick: return "もう戻ってきたにゃ？"
        case .normal: return "おかえりにゃ〜！"
        case .happy: return "おかえり！待ってたにゃ！"
        case .excited: return "ご主人様ぁ〜！！！"
        }
    }
    
    var subMessage: String {
        switch self {
        case .quick: return "嬉しいにゃ♪"
        case .normal: return "今日も一緒に遊ぼうにゃ"
        case .happy: return "やっと会えたにゃ〜♪"
        case .excited: return "寂しかったにゃ！もう離れないでにゃ！！"
        }
    }
    
    var heartCount: Int {
        switch self {
        case .quick: return 2
        case .normal: return 4
        case .happy: return 6
        case .excited: return 10
        }
    }
}

// MARK: - 猫キャラクター

struct WelcomeCatCharacter: View {
    let reaction: WelcomeReaction
    var bouncing: Bool
    
    @State private var eyesClosed = false
    @State private var tailWag = false
    
    var body: some View {
        ZStack {
            // 体
            Ellipse()
                .fill(Color.white)
                .frame(width: 90, height: 70)
                .overlay(
                    Ellipse()
                        .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2)
                )
                .offset(y: 40)
            
            // 頭
            Circle()
                .fill(Color.white)
                .frame(width: 80, height: 80)
                .overlay(
                    Circle()
                        .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2)
                )
            
            // 耳
            EarShape()
                .fill(Color.white)
                .frame(width: 30, height: 35)
                .overlay(EarShape().stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2))
                .offset(x: -25, y: -35)
            
            EarShape()
                .fill(Color.white)
                .frame(width: 30, height: 35)
                .scaleEffect(x: -1)
                .overlay(
                    EarShape()
                        .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2)
                        .scaleEffect(x: -1)
                )
                .offset(x: 25, y: -35)
            
            // 耳の中ピンク
            EarShape()
                .fill(Color(red: 1.0, green: 0.8, blue: 0.8))
                .frame(width: 16, height: 20)
                .offset(x: -25, y: -32)
            
            EarShape()
                .fill(Color(red: 1.0, green: 0.8, blue: 0.8))
                .frame(width: 16, height: 20)
                .scaleEffect(x: -1)
                .offset(x: 25, y: -32)
            
            // 目
            Group {
                if eyesClosed {
                    // 閉じた目（幸せそう）
                    Arc()
                        .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2)
                        .frame(width: 14, height: 8)
                        .offset(x: -15, y: -2)
                    
                    Arc()
                        .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2)
                        .frame(width: 14, height: 8)
                        .offset(x: 15, y: -2)
                } else {
                    // 開いた目(左)
                    ZStack {
                        // 白目
                        Circle()
                            .fill(Color.white)
                            .frame(width: 16, height: 16)
                        // 虹彩
                        Circle()
                            .fill(Color(red: 0.4, green: 0.6, blue: 0.4))
                            .frame(width: 10, height: 10)
                        // 瞳孔
                        Circle()
                            .fill(Color(red: 0.15, green: 0.15, blue: 0.18))
                            .frame(width: 5, height: 5)
                        // ハイライト
                        Circle()
                            .fill(Color.white)
                            .frame(width: 4, height: 4)
                            .offset(x: -2, y: -2)
                    }
                    .overlay(
                        Circle()
                            .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 1)
                    )
                    .offset(x: -15, y: -2)
                    
                    // 開いた目(右)
                    ZStack {
                        // 白目
                        Circle()
                            .fill(Color.white)
                            .frame(width: 16, height: 16)
                        // 虹彩
                        Circle()
                            .fill(Color(red: 0.4, green: 0.6, blue: 0.4))
                            .frame(width: 10, height: 10)
                        // 瞳孔
                        Circle()
                            .fill(Color(red: 0.15, green: 0.15, blue: 0.18))
                            .frame(width: 5, height: 5)
                        // ハイライト
                        Circle()
                            .fill(Color.white)
                            .frame(width: 4, height: 4)
                            .offset(x: -2, y: -2)
                    }
                    .overlay(
                        Circle()
                            .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 1)
                    )
                    .offset(x: 15, y: -2)
                }
            }
            
            // 鼻
            Triangle()
                .fill(Color(red: 1.0, green: 0.7, blue: 0.75))
                .frame(width: 10, height: 8)
                .offset(y: 10)
            
            // 口
            CatMouthShape()
                .stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 1.5)
                .frame(width: 20, height: 8)
                .offset(y: 18)
            
            // ヒゲ
            WhiskersView()
                .offset(y: 10)
            
            // しっぽ
            CatTailShape()
                .fill(Color.white)
                .frame(width: 50, height: 60)
                .overlay(CatTailShape().stroke(Color(red: 0.35, green: 0.22, blue: 0.18), lineWidth: 2))
                .rotationEffect(.degrees(tailWag ? 15 : -15))
                .offset(x: 55, y: 30)
        }
        .offset(y: bouncing ? -10 : 0)
        .animation(
            bouncing ? .easeInOut(duration: 0.4).repeatForever(autoreverses: true) : .default,
            value: bouncing
        )
        .onChange(of: bouncing) { _, newValue in
            if newValue {
                eyesClosed = true
                withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
                    tailWag = true
                }
            }
        }
    }
}

// MARK: - ハートエフェクト

struct HeartsEffect: View {
    let intensity: Int
    
    @State private var hearts: [FloatingHeart] = []
    
    var body: some View {
        ZStack {
            ForEach(hearts) { heart in
                CatEmoji(.heart, size: heart.size)
                    .offset(x: heart.x, y: heart.y)
                    .opacity(heart.opacity)
            }
        }
        .onAppear {
            generateHearts()
        }
    }
    
    private func generateHearts() {
        for i in 0..<intensity {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) {
                let heart = FloatingHeart(
                    id: UUID(),
                    x: CGFloat.random(in: -80...80),
                    y: 0,
                    size: CGFloat.random(in: 16...28),
                    opacity: 1.0
                )
                hearts.append(heart)
                
                withAnimation(.easeOut(duration: 1.5)) {
                    if let index = hearts.firstIndex(where: { $0.id == heart.id }) {
                        hearts[index].y = -150
                        hearts[index].opacity = 0
                    }
                }
            }
        }
    }
}

struct FloatingHeart: Identifiable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
}

// MARK: - キラキラ背景

struct SparkleBackgroundEffect: View {
    @State private var sparkles: [Sparkle] = []
    
    var body: some View {
        ZStack {
            ForEach(sparkles) { sparkle in
                Image(systemName: "sparkle")
                    .font(.system(size: sparkle.size))
                    .foregroundStyle(sparkle.color)
                    .offset(x: sparkle.x, y: sparkle.y)
                    .opacity(sparkle.opacity)
            }
        }
        .onAppear {
            generateSparkles()
        }
    }
    
    private func generateSparkles() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        
        for _ in 0..<20 {
            let sparkle = Sparkle(
                id: UUID(),
                x: CGFloat.random(in: -screenWidth/2...screenWidth/2),
                y: CGFloat.random(in: -screenHeight/2...screenHeight/2),
                size: CGFloat.random(in: 10...20),
                color: [Color.yellow, Color.orange, Color.pink].randomElement() ?? Color.yellow,
                opacity: 0
            )
            sparkles.append(sparkle)
        }
        
        for i in 0..<sparkles.count {
            let delay = Double.random(in: 0...1)
            withAnimation(.easeInOut(duration: 1).delay(delay).repeatForever(autoreverses: true)) {
                sparkles[i].opacity = Double.random(in: 0.3...0.8)
            }
        }
    }
}

struct Sparkle: Identifiable {
    let id: UUID
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var color: Color
    var opacity: Double
}

// MARK: - カスタムシェイプ

struct EarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.midY * 0.5)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.midY * 0.5)
        )
        return path
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Arc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.maxY),
            radius: rect.width / 2,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        return path
    }
}

struct CatMouthShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX * 0.5, y: rect.midY)
        )
        path.move(to: CGPoint(x: rect.midX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX * 1.5, y: rect.midY)
        )
        return path
    }
}

struct CatTailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX * 0.7, y: rect.minY),
            control: CGPoint(x: rect.maxX, y: rect.midY)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + 10, y: rect.maxY),
            control: CGPoint(x: rect.midX * 0.5, y: rect.minY + 20)
        )
        return path
    }
}

struct WhiskersView: View {
    var body: some View {
        ZStack {
            // 左ヒゲ
            ForEach(0..<3) { i in
                Rectangle()
                    .fill(Color(red: 0.35, green: 0.22, blue: 0.18))
                    .frame(width: 25, height: 1.5)
                    .rotationEffect(.degrees(Double(i - 1) * 10))
                    .offset(x: -30, y: CGFloat(i - 1) * 6)
            }
            
            // 右ヒゲ
            ForEach(0..<3) { i in
                Rectangle()
                    .fill(Color(red: 0.35, green: 0.22, blue: 0.18))
                    .frame(width: 25, height: 1.5)
                    .rotationEffect(.degrees(Double(1 - i) * 10))
                    .offset(x: 30, y: CGFloat(i - 1) * 6)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    WelcomeAnimationView(
        showWelcome: .constant(true),
        timeSinceLastOpen: 3600 * 24 // 1日
    )
}
