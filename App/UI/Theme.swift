import SwiftUI

enum Theme {
    static let amber = Color(red: 1, green: 0.72, blue: 0.36)
    static let tail = Color(red: 1, green: 0.25, blue: 0.3)
    static let night = Color(red: 0.03, green: 0.09, blue: 0.12)
}

/// Fond : route de nuit. Animé au menu, fixe en jeu pour épargner la batterie.
struct NightRoad: View {
    var moving = false
    @Environment(\.accessibilityReduceMotion) var still
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !moving || still)) { timeline in
            Canvas { c, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let horizon = CGPoint(x: size.width / 2, y: size.height * 0.42)
                c.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [.black, Theme.night, .black]), startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                for (x, color) in [(-0.25, Theme.amber), (1.25, Theme.tail), (0.1, Theme.amber), (0.9, Theme.tail)] {
                    var line = Path()
                    line.move(to: horizon)
                    line.addLine(to: CGPoint(x: size.width * x, y: size.height))
                    c.stroke(line, with: .color(color.opacity(0.35)), lineWidth: 2)
                }
                for i in 0..<8 {
                    let p = (Double(i) / 8 + (moving ? t * 0.25 : 0)).truncatingRemainder(dividingBy: 1)
                    let depth = p * p
                    let dash = CGRect(x: horizon.x - 4 * depth, y: horizon.y + (size.height - horizon.y) * depth, width: 8 * depth, height: 70 * depth)
                    c.fill(Path(roundedRect: dash, cornerRadius: 3), with: .color(.white.opacity(0.6 * p)))
                }
            }
        }.ignoresSafeArea()
    }
}

struct Screen<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 16) { content }.padding().frame(maxWidth: 800).frame(maxWidth: .infinity) }
                .background(NightRoad())
                .navigationTitle(title)
        }
    }
}

extension View {
    func glass() -> some View {
        let shape = RoundedRectangle(cornerRadius: 26, style: .continuous)
        return padding(18).frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: shape)
            .overlay(shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0.03)], startPoint: .topLeading, endPoint: .bottomTrailing)))
            .shadow(color: .black.opacity(0.4), radius: 18, y: 10)
    }
}
