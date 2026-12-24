import SwiftUI
import Charts

struct Dashboard: View {
    @EnvironmentObject var g: Game
    @State var confirm = false
    var body: some View {
        Screen(title: g.s.brand) {
            ForEach(g.alerts) { AlertRow(alert: $0) }
            VStack(alignment: .leading) {
                Text(g.s.slogan).foregroundStyle(.secondary)
                Text(money(g.value)).font(.system(size: 48, weight: .semibold, design: .rounded))
                Text("Valeur de l’entreprise au \(Game.text(g.s.day))").foregroundStyle(.secondary)
            }.glass()
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))]) {
                stat("Trésorerie", money(g.s.cash))
                stat("Chiffre d’affaires", money(g.s.records.last?.revenue ?? 0))
                stat("Bénéfice", money(g.s.records.last?.profit ?? 0))
                stat("Réputation", "\(Int(g.s.reputation))/100")
                stat("Part de marché", String(format: "%.2f %%", g.s.records.last?.share ?? 0))
                stat("Véhicules vendus", "\(g.s.cars.reduce(0) { $0 + $1.sold })")
            }
            if !g.s.records.isEmpty {
                Chart(g.s.records.suffix(24)) {
                    BarMark(x: .value("Mois", $0.id), y: .value("Bénéfice", $0.profit))
                }.frame(height: 180).glass()
            }
            if g.bankrupt {
                Button("Faillite : recommencer") { confirm = true }.buttonStyle(.borderedProminent)
            } else {
                HStack {
                    Button("1 jour") { g.advance(days: 1) }
                    Button("1 semaine") { g.advance(days: 7) }
                    Button("1 mois") { g.advance(days: 30) }
                }.buttonStyle(.borderedProminent).controlSize(.large)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Économie").font(.headline)
                Text("Pétrole \(Int(g.s.oil)) $, conjoncture \(Int(g.s.cycle * 100)) %, prix \(Int((g.s.inflation - 1) * 100)) % depuis 2027")
                ForEach(g.s.events) { Text("\($0.name), jusqu’au \(Game.text($0.endDay))").foregroundStyle(.orange) }
            }.glass()
            Button("Menu principal", systemImage: "house") { g.playing = false }
            NavigationLink("Historique de l’entreprise") { History() }
        }
        .confirmationDialog("Effacer la partie ?", isPresented: $confirm) {
            Button("Recommencer", role: .destructive) { g.s = Save() }
        }
    }
    func stat(_ t: String, _ v: String) -> some View {
        VStack(alignment: .leading) { Text(t).font(.caption).foregroundStyle(.secondary); Text(v).font(.title3.bold()).monospacedDigit().contentTransition(.numericText()).animation(.snappy, value: v) }.glass()
    }
}
