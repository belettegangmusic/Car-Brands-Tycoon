import SwiftUI
import Charts

struct World: View {
    @EnvironmentObject var g: Game
    var body: some View {
        Screen(title: "Monde") {
            ForEach(Game.countries, id: \.name) { k in
                VStack(alignment: .leading, spacing: 8) {
                    Text(k.name).font(.title3.bold())
                    Text("Préférences : \(k.likes.joined(separator: ", "))").foregroundStyle(.secondary)
                    if g.s.markets.contains(k.name) { Label("Concessions ouvertes", systemImage: "checkmark.circle.fill") }
                    else { Button("Ouvrir (\(money(k.entry)))") { g.spend(k.entry); g.s.markets.append(k.name) }.disabled(g.s.cash < k.entry) }
                }.glass()
            }
            VStack(alignment: .leading, spacing: 10) {
                Text("Concurrents").font(.headline)
                ForEach(g.s.rivals) { r in
                    DisclosureGroup("\(r.name) : \(r.units) ventes le mois dernier") {
                        ForEach(r.models, id: \.name) { Text("\($0.name), \($0.body), \($0.energy.lowercased())") }
                    }
                }
            }.glass()
        }
    }
}
