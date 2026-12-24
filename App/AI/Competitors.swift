import Foundation

extension Game {
    func rivalsTurn(_ n: inout Save) {
        for i in n.rivals.indices {
            var r = n.rivals[i]
            var units = 0.0
            for k in Game.countries {
                var all = 1.0
                for o in n.rivals { for m in o.models { all += rivalPull(m, k, n) } }
                if n.markets.contains(k.name) { for c in n.cars where c.output + c.stock > 0 { all += pull(appeal(c), 1) * taste(k, c.body, c.energy, n) } }
                for m in r.models { units += marketSize(k, n) * rivalPull(m, k, n) / all }
            }
            let falling = Int(units) < r.units
            r.units = Int(units)
            r.cash += units * 3500 * n.inflation - 6_000_000 * n.inflation
            r.tech = min(40, r.tech + 0.05 + r.aggression * 0.08)
            // baisse de prix si les ventes reculent, remontée sinon
            for j in r.models.indices { r.models[j].priceRatio = min(1.1, max(0.85, r.models[j].priceRatio + (falling ? -0.01 * r.aggression : 0.005))) }
            if let j = r.models.indices.min(by: { r.models[$0].launchDay < r.models[$1].launchDay }),
               n.day - r.models[j].launchDay > 1600 - Int(r.aggression * 500), r.cash > 80_000_000 {
                r.cash -= 80_000_000
                let years = Double(n.day) / 365
                let energy = Double.random(in: 0...20) < years ? "Électrique" : Double.random(in: 0...10) < years ? "Hybride" : "Essence"
                let body = ["Citadine", "Berline", "SUV", "Coupé", "Pickup"].randomElement()!
                let name = "\(r.name.prefix(1))-\(Game.date(n.day).formatted(.dateTime.year()))"
                r.models[j] = RivalModel(name: name, body: body, energy: energy, appeal: 38 + r.tech + .random(in: 0...12), priceRatio: 1, launchDay: n.day)
                log(&n, "\(r.name) lance la \(name) (\(body), \(energy.lowercased())).")
            }
            if r.cash < 0 {
                log(&n, "\(r.name) est restructuré par de nouveaux investisseurs.")
                r.cash = 250_000_000 * n.inflation
                r.reputation -= 10
            }
            n.rivals[i] = r
        }
    }
}
