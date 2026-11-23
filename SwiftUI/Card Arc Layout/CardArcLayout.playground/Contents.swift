import SwiftUI

// MARK: - Card Model

enum Suit: String, CaseIterable {
    case hearts = "h", diamonds = "d", clubs = "c", spades = "s"
}

enum Rank: String, CaseIterable {
    case two = "2", three = "3", four = "4", five = "5", six = "6"
    case seven = "7", eight = "8", nine = "9", ten = "10"
    case jack = "j", queen = "q", king = "k", ace = "a"
}

struct PlayingCard: Identifiable {
    let id = UUID()
    let rank: Rank
    let suit: Suit

    var imageName: String { "\(rank.rawValue)\(suit.rawValue)" }
}

// MARK: - Card Size (matches green-circle table cards)

struct CardSize {
    static let table  = CGSize(width: 65,  height: 92)   // كروت الطاولة
    static let hand   = CGSize(width: 122, height: 171)  // كروت اليد
}

// MARK: - High-Quality Card View

struct CardView: View {
    let card: PlayingCard
    var size: CGSize = CardSize.hand

    var body: some View {
        Image(card.imageName)
            .resizable()
            .interpolation(.high)
            .antialiased(true)
            .aspectRatio(contentMode: .fill)
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: size.width * 0.08, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 4, x: 1, y: 2)
    }
}

// MARK: - Arc Hand Layout

struct CardArcView: View {
    let cards: [PlayingCard]
    let cardSize: CGSize

    private let areaWidth: CGFloat = 430
    private let centerY: CGFloat = 400

    var body: some View {
        ZStack {
            ArcGuide()
                .stroke(.yellow, style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .frame(width: areaWidth, height: 80)
                .position(x: areaWidth / 2, y: centerY - 95)

            ForEach(Array(cards.enumerated()), id: \.element.id) { i, card in
                let layout = cardLayout(index: i, count: cards.count)

                CardView(card: card, size: cardSize)
                    .rotationEffect(.degrees(layout.angle), anchor: .top)
                    .position(x: layout.x, y: centerY)
                    .zIndex(Double(i))
            }
        }
        .frame(width: areaWidth, height: 650)
    }

    private func cardLayout(index: Int, count: Int) -> (x: CGFloat, angle: Double) {
        let leftX: CGFloat  = 53
        let rightX: CGFloat = 377
        let step  = (rightX - leftX) / CGFloat(max(count - 1, 1))
        let x     = leftX + CGFloat(index) * step

        let maxAngle = 16.0
        let middle   = Double(count - 1) / 2
        let angle    = (middle - Double(index)) * (maxAngle / middle)

        return (x, angle)
    }
}

// MARK: - Arc Guide Shape

struct ArcGuide: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.75))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.75),
            control: CGPoint(x: rect.midX, y: 0)
        )
        return path
    }
}

// MARK: - Preview

struct ContentView: View {
    // 8 كروت نموذجية
    let hand: [PlayingCard] = [
        PlayingCard(rank: .two,   suit: .clubs),
        PlayingCard(rank: .five,  suit: .hearts),
        PlayingCard(rank: .seven, suit: .diamonds),
        PlayingCard(rank: .jack,  suit: .spades),
        PlayingCard(rank: .queen, suit: .hearts),
        PlayingCard(rank: .king,  suit: .clubs),
        PlayingCard(rank: .ace,   suit: .spades),
        PlayingCard(rank: .ten,   suit: .diamonds),
    ]

    var body: some View {
        ZStack {
            Color(red: 0.18, green: 0.42, blue: 0.22)
                .ignoresSafeArea()

            CardArcView(cards: hand, cardSize: CardSize.hand)
        }
    }
}
