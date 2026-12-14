import SwiftUI

enum Theme {
    static let accent = Color(red: 0.91, green: 0.38, blue: 0.13)
    static let background = Color(white: 0.95)
    static let card = Color.white
    static let line = Color(white: 0.88)
    static let faint = Color(white: 0.6)
    static let eventColors: [Color] = [
        Color(red: 0.22, green: 0.35, blue: 0.85),
        Color(red: 0.85, green: 0.25, blue: 0.25),
        Color(red: 0.2, green: 0.6, blue: 0.35),
        Color(red: 0.95, green: 0.6, blue: 0.15),
        Color(red: 0.55, green: 0.3, blue: 0.75)
    ]
}

/// Sfondo a puntini come un quaderno dot-grid.
struct DotGrid: View {
    var spacing: CGFloat = 22
    var body: some View {
        Canvas { ctx, size in
            var path = Path()
            var y = spacing / 2
            while y < size.height {
                var x = spacing / 2
                while x < size.width {
                    path.addEllipse(in: CGRect(x: x - 0.9, y: y - 0.9, width: 1.8, height: 1.8))
                    x += spacing
                }
                y += spacing
            }
            ctx.fill(path, with: .color(Color(white: 0.8)))
        }
        .allowsHitTesting(false)
    }
}

struct CardBackground: ViewModifier {
    var highlighted = false
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Theme.card)
            )
            .overlay(alignment: .leading) {
                if highlighted {
                    UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 14, style: .continuous)
                        .fill(Theme.accent)
                        .frame(width: 4)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
    }
}

extension View {
    func card(highlighted: Bool = false) -> some View {
        modifier(CardBackground(highlighted: highlighted))
    }
}
