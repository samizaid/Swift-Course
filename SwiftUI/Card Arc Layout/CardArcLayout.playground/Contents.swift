import SwiftUI

struct CardData: Identifiable {
    let id = UUID()
    let index: Int
}

struct FixedCardArcView: View {
    let cards = (1...8).map { CardData(index: $0) }

    let areaWidth: CGFloat = 430
    let cardWidth: CGFloat = 122
    let cardHeight: CGFloat = 170
    let centerY: CGFloat = 400

    var body: some View {
        ZStack {
            // خط المجرى الثابت
            ArcGuide()
                .stroke(.yellow, style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .frame(width: areaWidth, height: 80)
                .position(x: areaWidth / 2, y: centerY - 95)

            ForEach(cards.indices, id: \.self) { i in
                let layout = cardLayout(index: i, count: cards.count)

                CardView()
                    .frame(width: cardWidth, height: cardHeight)
                    .rotationEffect(.degrees(layout.angle), anchor: .top)
                    .position(x: layout.x, y: centerY)
                    .zIndex(Double(i)) // الكرت الأخير فوق
            }
        }
        .frame(width: areaWidth, height: 650)
    }

    func cardLayout(index: Int, count: Int) -> (x: CGFloat, angle: Double) {
        let leftX: CGFloat = 53
        let rightX: CGFloat = 377

        let step = (rightX - leftX) / CGFloat(count - 1)
        let x = leftX + CGFloat(index) * step

        let maxAngle: Double = 16
        let middle = Double(count - 1) / 2
        let angleStep = maxAngle / middle
        let angle = (middle - Double(index)) * angleStep

        return (x, angle)
    }
}

struct CardView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(
                LinearGradient(
                    colors: [.white, .gray.opacity(0.35)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(.white, lineWidth: 4)
            )
            .overlay(
                Text("كشتات")
                    .font(.title2.bold())
                    .foregroundColor(.black)
            )
            .shadow(radius: 4)
    }
}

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
