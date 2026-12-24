import SwiftUI

func money(_ v: Double) -> String {
    abs(v) >= 1_000_000 ? String(format: "%.1f M€", v / 1_000_000) : "\(Int(v)) €"
}

@main struct CarBrandsApp: App {
    @StateObject var game = Game()
    var body: some Scene {
        WindowGroup { Root().environmentObject(game).preferredColorScheme(.dark).tint(Theme.amber) }
    }
}

struct Root: View {
    @EnvironmentObject var g: Game
    @AppStorage("haptics") var haptics = true
    var body: some View {
        Group {
            if !g.playing { MainMenu() }
            else if g.s.brand.isEmpty { Creation() }
            else {
                TabView {
                    Dashboard().tabItem { Label("Accueil", systemImage: "gauge.with.dots.needle.67percent") }
                    Vehicles().tabItem { Label("Véhicules", systemImage: "car") }
                    Company().tabItem { Label("Usine", systemImage: "building.2") }
                    Research().tabItem { Label("R&D", systemImage: "atom") }
                    World().tabItem { Label("Monde", systemImage: "globe.europe.africa") }
                }
            }
        }
        .animation(.smooth, value: g.playing)
        .sensoryFeedback(trigger: g.s.day) { _, _ in haptics ? .impact : nil }
    }
}
