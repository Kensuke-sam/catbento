import SwiftUI

// MARK: - カスタム絵文字システム

/// アプリ全体で使用するオリジナル絵文字
/// 使用例: CatEmoji(.coin) または CatEmoji("coin")
struct CatEmoji: View {
    let type: EmojiType
    var size: CGFloat = 20
    
    init(_ type: EmojiType, size: CGFloat = 20) {
        self.type = type
        self.size = size
    }
    
    init(_ name: String, size: CGFloat = 20) {
        self.type = EmojiType(rawValue: name) ?? .cat
        self.size = size
    }
    
    var body: some View {
        ZStack {
            type.backgroundShape
                .frame(width: size * 1.2, height: size * 1.2)
            
            Image(systemName: type.symbolName)
                .font(.system(size: size * type.iconScale, weight: type.weight))
                .foregroundStyle(type.gradient)
                .shadow(color: type.glowColor, radius: type.shouldGlow ? 4 : 0)
        }
        .frame(width: size * 1.3, height: size * 1.3)
    }
}

// MARK: - 絵文字タイプ定義

enum EmojiType: String, CaseIterable {
    // 通貨系
    case coin = "coin"
    case gem = "gem"
    case ticket = "ticket"
    
    // アクション系
    case treat = "treat"
    case gift = "gift"
    case gacha = "gacha"
    case list = "list"
    case bag = "bag"
    
    // エフェクト系
    case fire = "fire"
    case bolt = "bolt"
    case sparkle = "sparkle"
    case star = "star"
    case party = "party"
    case confetti = "confetti"
    case rainbow = "rainbow"
    case magic = "magic"
    case clover = "clover"
    
    // 感情系
    case heart = "heart"
    case love = "love"
    case heartgift = "heartgift"
    
    // 猫系
    case cat = "cat"
    case catface = "catface"
    case paw = "paw"
    case sleepy = "sleepy"
    case sleep = "sleep"
    case zzz = "zzz"
    case thought = "thought"
    case wink = "wink"
    case surprise = "surprise"
    case cool = "cool"
    
    // 動物・自然
    case butterfly = "butterfly"
    case goldfish = "goldfish"
    case fish = "fish"
    case flower = "flower"
    case sunflower = "sunflower"
    case sun = "sun"
    case cloud = "cloud"
    case feather = "feather"
    
    // アイテム系
    case crown = "crown"
    case trophy = "trophy"
    case ribbon = "ribbon"
    case box = "box"
    case letter = "letter"
    case chat = "chat"
    case note = "note"
    case calendar = "calendar"
    case timer = "timer"
    case hourglass = "hourglass"
    case game = "game"
    case toy = "toy"
    case dice = "dice"
    case camera = "camera"
    case photo = "photo"
    
    // ジェスチャー系
    case hand = "hand"
    case peace = "peace"
    case up = "up"
    case spin = "spin"
    case twirl = "twirl"
    case flip = "flip"
    case dance = "dance"
    case yawn = "yawn"
    case circus = "circus"
    
    // 建物・場所
    case home = "home"
    case tree = "tree"
    case moon = "moon"
    case cake = "cake"
    case pumpkin = "pumpkin"
    case ghost = "ghost"
    case santa = "santa"
    case melon = "melon"
    case rocket = "rocket"
    
    // SF Symbol名
    var symbolName: String {
        switch self {
        case .coin: return "circle.fill"
        case .gem: return "diamond.fill"
        case .ticket: return "ticket.fill"
        case .treat: return "leaf.fill"
        case .gift: return "gift.fill"
        case .gacha: return "sparkle.magnifyingglass"
        case .list: return "list.bullet.clipboard.fill"
        case .bag: return "bag.fill"
        case .fire: return "flame.fill"
        case .bolt: return "bolt.fill"
        case .sparkle: return "sparkles"
        case .star: return "star.fill"
        case .party: return "party.popper.fill"
        case .confetti: return "party.popper"
        case .rainbow: return "rainbow"
        case .magic: return "wand.and.stars"
        case .clover: return "leaf.fill"
        case .heart: return "heart.fill"
        case .love: return "heart.circle.fill"
        case .heartgift: return "heart.rectangle.fill"
        case .cat: return "cat.fill"
        case .catface: return "face.smiling.inverse"
        case .paw: return "pawprint.fill"
        case .sleepy: return "moon.zzz.fill"
        case .sleep: return "zzz"
        case .zzz: return "zzz"
        case .thought: return "bubble.left.and.bubble.right.fill"
        case .wink: return "eye.fill"
        case .surprise: return "exclamationmark.circle.fill"
        case .cool: return "sunglasses.fill"
        case .butterfly: return "leaf.arrow.triangle.circlepath"
        case .goldfish: return "fish.fill"
        case .fish: return "fish.fill"
        case .flower: return "camera.macro"
        case .sunflower: return "sun.max.fill"
        case .sun: return "sun.max.fill"
        case .cloud: return "cloud.fill"
        case .feather: return "wind"
        case .crown: return "crown.fill"
        case .trophy: return "trophy.fill"
        case .ribbon: return "gift.circle.fill"
        case .box: return "shippingbox.fill"
        case .letter: return "envelope.fill"
        case .chat: return "bubble.left.fill"
        case .note: return "music.note"
        case .calendar: return "calendar"
        case .timer: return "timer"
        case .hourglass: return "hourglass"
        case .game: return "gamecontroller.fill"
        case .toy: return "wand.and.rays"
        case .dice: return "dice.fill"
        case .camera: return "camera.fill"
        case .photo: return "photo.fill"
        case .hand: return "hand.raised.fill"
        case .peace: return "hand.raised.fingers.spread.fill"
        case .up: return "arrow.up.circle.fill"
        case .spin: return "arrow.triangle.2.circlepath"
        case .twirl: return "arrow.trianglehead.counterclockwise.rotate.90"
        case .flip: return "arrow.uturn.up.circle.fill"
        case .dance: return "figure.dance"
        case .yawn: return "moon.stars.fill"
        case .circus: return "star.circle.fill"
        case .home: return "house.fill"
        case .tree: return "tree.fill"
        case .moon: return "moon.fill"
        case .cake: return "birthday.cake.fill"
        case .pumpkin: return "leaf.fill"
        case .ghost: return "theatermasks.fill"
        case .santa: return "snowflake"
        case .melon: return "drop.circle.fill"
        case .rocket: return "airplane"
        }
    }
    
    // グラデーション
    var gradient: some ShapeStyle {
        switch self {
        case .coin:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .gem:
            return AnyShapeStyle(LinearGradient(colors: [.cyan, .blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .ticket:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing))
        case .treat:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .red], startPoint: .top, endPoint: .bottom))
        case .gift:
            return AnyShapeStyle(LinearGradient(colors: [.red, .pink], startPoint: .top, endPoint: .bottom))
        case .gacha:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
        case .fire:
            return AnyShapeStyle(LinearGradient(colors: [.red, .orange, .yellow], startPoint: .bottom, endPoint: .top))
        case .bolt:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
        case .sparkle:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .star:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
        case .party, .confetti:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .purple, .blue], startPoint: .leading, endPoint: .trailing))
        case .rainbow:
            return AnyShapeStyle(LinearGradient(colors: [.red, .orange, .yellow, .green, .blue, .purple], startPoint: .leading, endPoint: .trailing))
        case .magic:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .blue, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .clover:
            return AnyShapeStyle(LinearGradient(colors: [.green, .teal], startPoint: .top, endPoint: .bottom))
        case .heart, .love, .heartgift:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .red], startPoint: .top, endPoint: .bottom))
        case .cat, .catface, .paw:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .brown], startPoint: .top, endPoint: .bottom))
        case .sleepy, .sleep, .zzz:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .indigo], startPoint: .top, endPoint: .bottom))
        case .thought:
            return AnyShapeStyle(LinearGradient(colors: [.blue.opacity(0.7), .purple.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
        case .butterfly:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .goldfish:
            return AnyShapeStyle(LinearGradient(colors: [.red, .orange, .yellow], startPoint: .leading, endPoint: .trailing))
        case .fish:
            return AnyShapeStyle(LinearGradient(colors: [.blue, .teal], startPoint: .leading, endPoint: .trailing))
        case .flower:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .purple], startPoint: .top, endPoint: .bottom))
        case .sunflower, .sun:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
        case .cloud:
            return AnyShapeStyle(LinearGradient(colors: [.white, .gray.opacity(0.3)], startPoint: .top, endPoint: .bottom))
        case .feather:
            return AnyShapeStyle(LinearGradient(colors: [.teal, .cyan], startPoint: .leading, endPoint: .trailing))
        case .crown:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
        case .trophy:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange, .brown], startPoint: .top, endPoint: .bottom))
        case .ribbon:
            return AnyShapeStyle(LinearGradient(colors: [.red, .pink], startPoint: .leading, endPoint: .trailing))
        case .box:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .brown], startPoint: .top, endPoint: .bottom))
        case .letter:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .red], startPoint: .top, endPoint: .bottom))
        case .chat:
            return AnyShapeStyle(LinearGradient(colors: [.blue, .cyan], startPoint: .top, endPoint: .bottom))
        case .note:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
        case .calendar:
            return AnyShapeStyle(LinearGradient(colors: [.red, .orange], startPoint: .top, endPoint: .bottom))
        case .timer, .hourglass:
            return AnyShapeStyle(LinearGradient(colors: [.blue, .teal], startPoint: .top, endPoint: .bottom))
        case .game:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
        case .toy:
            return AnyShapeStyle(LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .dice:
            return AnyShapeStyle(LinearGradient(colors: [.white, .gray], startPoint: .top, endPoint: .bottom))
        case .camera, .photo:
            return AnyShapeStyle(LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom))
        case .hand, .peace:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .pink], startPoint: .top, endPoint: .bottom))
        case .up, .flip:
            return AnyShapeStyle(LinearGradient(colors: [.green, .teal], startPoint: .bottom, endPoint: .top))
        case .spin, .twirl:
            return AnyShapeStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
        case .dance:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing))
        case .yawn:
            return AnyShapeStyle(LinearGradient(colors: [.purple, .blue], startPoint: .top, endPoint: .bottom))
        case .circus:
            return AnyShapeStyle(LinearGradient(colors: [.red, .yellow], startPoint: .top, endPoint: .bottom))
        case .home:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .brown], startPoint: .top, endPoint: .bottom))
        case .tree:
            return AnyShapeStyle(LinearGradient(colors: [.green, .brown], startPoint: .top, endPoint: .bottom))
        case .moon:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .cake:
            return AnyShapeStyle(LinearGradient(colors: [.pink, .red, .orange], startPoint: .top, endPoint: .bottom))
        case .pumpkin:
            return AnyShapeStyle(LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom))
        case .ghost:
            return AnyShapeStyle(LinearGradient(colors: [.white, .gray], startPoint: .top, endPoint: .bottom))
        case .santa:
            return AnyShapeStyle(LinearGradient(colors: [.white, .cyan], startPoint: .top, endPoint: .bottom))
        case .melon:
            return AnyShapeStyle(LinearGradient(colors: [.green, .red], startPoint: .top, endPoint: .bottom))
        case .rocket:
            return AnyShapeStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
        case .wink:
            return AnyShapeStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom))
        case .surprise:
            return AnyShapeStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
        case .cool:
            return AnyShapeStyle(LinearGradient(colors: [.black, .gray], startPoint: .top, endPoint: .bottom))
        default:
            return AnyShapeStyle(LinearGradient(colors: [.gray, .secondary], startPoint: .top, endPoint: .bottom))
        }
    }
    
    // アイコンスケール
    var iconScale: CGFloat {
        switch self {
        case .coin, .gem, .heart, .star, .paw:
            return 0.75
        case .sparkle, .party, .rainbow:
            return 0.65
        default:
            return 0.7
        }
    }
    
    // フォントウェイト
    var weight: Font.Weight {
        switch self {
        case .fire, .bolt, .star, .crown:
            return .bold
        default:
            return .semibold
        }
    }
    
    // 輝きエフェクト
    var shouldGlow: Bool {
        switch self {
        case .gem, .sparkle, .star, .crown, .rainbow, .goldfish:
            return true
        default:
            return false
        }
    }
    
    var glowColor: Color {
        switch self {
        case .gem: return .cyan.opacity(0.6)
        case .sparkle: return .yellow.opacity(0.6)
        case .star: return .yellow.opacity(0.5)
        case .crown: return .yellow.opacity(0.5)
        case .rainbow: return .purple.opacity(0.4)
        case .goldfish: return .orange.opacity(0.5)
        default: return .clear
        }
    }
    
    // 背景シェイプ
    @ViewBuilder
    var backgroundShape: some View {
        switch self {
        case .coin:
            Circle()
                .fill(Color.yellow.opacity(0.15))
        case .gem:
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.cyan.opacity(0.1))
        case .heart, .love:
            Circle()
                .fill(Color.pink.opacity(0.1))
        case .fire, .bolt:
            Circle()
                .fill(Color.orange.opacity(0.1))
        case .star, .crown:
            Circle()
                .fill(Color.yellow.opacity(0.1))
        default:
            Color.clear
        }
    }
}

// MARK: - 便利な拡張

extension View {
    /// 絵文字付きテキスト
    func withEmoji(_ emoji: EmojiType, size: CGFloat = 16) -> some View {
        HStack(spacing: 4) {
            CatEmoji(emoji, size: size)
            self
        }
    }
}

// MARK: - プレビュー

#Preview("カスタム絵文字一覧") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 16) {
            ForEach(EmojiType.allCases, id: \.rawValue) { emoji in
                VStack(spacing: 4) {
                    CatEmoji(emoji, size: 32)
                    Text(emoji.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(8)
                .background(Color.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
    }
}
