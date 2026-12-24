import SwiftUI
import Charts

struct History: View {
    @EnvironmentObject var g: Game
    var body: some View {
        List {
            Section("Résultats mensuels") {
                ForEach(g.s.records.reversed()) { r in
                    LabeledContent(Game.date(0).addingMonths(r.id), value: "\(r.units) ventes, \(money(r.profit))")
                }
            }
            Section("Journal") {
                ForEach(Array(g.s.journal.enumerated().reversed()), id: \.offset) { _, e in
                    VStack(alignment: .leading) { Text(Game.text(e.day)).font(.caption).foregroundStyle(.secondary); Text(e.text) }
                }
            }
        }.navigationTitle("Historique")
    }
}

extension Date {
    func addingMonths(_ n: Int) -> String {
        Calendar.current.date(byAdding: .month, value: n, to: self)!.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "fr_FR")))
    }
}
