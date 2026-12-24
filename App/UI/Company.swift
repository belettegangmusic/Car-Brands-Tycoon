import SwiftUI
import Charts

struct Company: View {
    @EnvironmentObject var g: Game
    var body: some View {
        Screen(title: "Usine et finances") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Capacité : \(Int(g.s.capacity)) voitures/mois").font(.title3.bold())
                Button("Agrandir de 500 (12 M€)") { g.spend(12_000_000); g.s.capacity += 500 }
                    .disabled(g.s.cash < 12_000_000)
            }.glass()
            VStack(alignment: .leading, spacing: 10) {
                Text("Dette : \(money(g.s.debt))").font(.title3.bold())
                Button("Emprunter 10 M€") { g.s.debt += 10_000_000; g.s.cash += 10_000_000 }.disabled(g.s.debt >= 100_000_000)
                Button("Rembourser 10 M€") { g.s.debt -= 10_000_000; g.s.cash -= 10_000_000 }.disabled(g.s.debt < 10_000_000 || g.s.cash < 10_000_000)
            }.glass()
        }
    }
}
