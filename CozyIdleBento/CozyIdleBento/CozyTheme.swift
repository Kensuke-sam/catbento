import SwiftUI

// MARK: - Cozy Theme

/// アプリ全体で使う暖色パレット
enum CozyColor {
    static let cream = Color(red: 0.99, green: 0.96, blue: 0.91)
    static let warmBrown = Color(red: 0.45, green: 0.32, blue: 0.22)
    static let lightBrown = Color(red: 0.72, green: 0.58, blue: 0.44)
    static let softPink = Color(red: 0.95, green: 0.75, blue: 0.72)
    static let mutedGreen = Color(red: 0.6, green: 0.78, blue: 0.58)
    static let warmOrange = Color(red: 0.95, green: 0.7, blue: 0.4)
    static let softYellow = Color(red: 1.0, green: 0.93, blue: 0.7)
    static let accent = Color(red: 0.88, green: 0.5, blue: 0.4)
}

/// 暖かみのある背景グラデーション
struct CozyBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                CozyColor.cream,
                Color(red: 0.98, green: 0.94, blue: 0.88)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

// MARK: - 共通カードスタイル

struct CozyCardModifier: ViewModifier {
    var padding: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.white.opacity(0.75))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: CozyColor.warmBrown.opacity(0.08), radius: 4, y: 2)
    }
}

extension View {
    func cozyCard(padding: CGFloat = 12) -> some View {
        modifier(CozyCardModifier(padding: padding))
    }
}

// MARK: - 共通アクションボタン

struct CozyActionButton: View {
    let icon: EmojiType
    let label: String
    var hasBadge: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    CatEmoji(icon, size: 22)
                        .frame(width: 44, height: 44)
                        .background(Color.white.opacity(0.8))
                        .clipShape(Circle())
                        .shadow(color: CozyColor.warmBrown.opacity(0.1), radius: 2, y: 1)

                    if hasBadge {
                        Circle()
                            .fill(.red)
                            .frame(width: 10, height: 10)
                            .offset(x: 2, y: -2)
                    }
                }

                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(CozyColor.warmBrown)
            }
        }
    }
}

#Preview("Theme") {
    ZStack {
        CozyBackground()

        VStack(spacing: 16) {
            Text("Cozy Theme")
                .font(.title.bold())
                .foregroundStyle(CozyColor.warmBrown)

            HStack(spacing: 12) {
                CozyActionButton(icon: .treat, label: "おやつ", hasBadge: false) {}
                CozyActionButton(icon: .gift, label: "ログボ", hasBadge: true) {}
                CozyActionButton(icon: .list, label: "ミッション") {}
                CozyActionButton(icon: .gacha, label: "スピン") {}
            }
            .cozyCard()

            Text("カードの中のテキスト")
                .cozyCard()
        }
        .padding()
    }
}
