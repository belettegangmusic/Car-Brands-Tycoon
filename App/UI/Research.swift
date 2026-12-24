import SwiftUI
import Charts

struct Research: View {
    @EnvironmentObject var g: Game
    var body: some View {
        Screen(title: "R&D") {
            Text("\(Int(g.s.points)) points de recherche").font(.title2.bold())
            ForEach(Game.techs) { t in
                let done = g.s.tech.contains(t.name)
                let locked = t.needs.map { !g.s.tech.contains($0) } ?? false
                HStack {
                    VStack(alignment: .leading) {
                        Text(t.name).font(.headline)
                        Text(locked ? "Nécessite : \(t.needs ?? "")" : "\(Int(t.cost)) points").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button(done ? "Acquise" : "Rechercher") { g.s.points -= t.cost; g.s.tech.append(t.name) }
                        .disabled(done || locked || g.s.points < t.cost)
                }.glass()
            }
        }
    }
}
