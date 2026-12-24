import SwiftUI

struct GameAlert: Identifiable { var id: String { text }; let icon: String; let text: String; var urgent = false }

extension Game {
    /// Alertes calculées à partir de l'état réel de la partie.
    var alerts: [GameAlert] {
        var list: [GameAlert] = []
        if s.cash < 0 { list.append(GameAlert(icon: "exclamationmark.triangle.fill", text: "Trésorerie négative", urgent: true)) }
        if let last = s.records.last, let before = s.records.dropLast().last, Double(last.units) < Double(before.units) * 0.8 {
            list.append(GameAlert(icon: "chart.line.downtrend.xyaxis", text: "Ventes en chute : \(last.units) contre \(before.units)", urgent: true))
        }
        for car in s.cars {
            let wanted = demand(car)
            if car.stock > max(100, wanted * 2) { list.append(GameAlert(icon: "shippingbox.fill", text: "\(car.name) : \(Int(car.stock)) invendues en stock")) }
            else if wanted > car.output * 1.3 + 20 { list.append(GameAlert(icon: "flame.fill", text: "\(car.name) : demande de \(Int(wanted)), production de \(Int(car.output))")) }
        }
        for r in s.rivals {
            for m in r.models where m.launchDay > 0 && s.day - m.launchDay < 60 { list.append(GameAlert(icon: "flag.fill", text: "\(r.name) vient de lancer la \(m.name)")) }
        }
        for e in s.events { list.append(GameAlert(icon: "newspaper.fill", text: e.name)) }
        return list
    }
}

struct AlertRow: View {
    let alert: GameAlert
    var body: some View {
        Label(alert.text, systemImage: alert.icon).foregroundStyle(alert.urgent ? Theme.tail : Theme.amber).glass()
    }
}
