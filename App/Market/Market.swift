import Foundation

extension Game {
    func taste(_ k: Country, _ body: String, _ energy: String, _ n: Save) -> Double {
        let years = min(1, Double(n.day) / 7300)
        var t = k.likes.contains(body) || k.likes.contains(energy) ? 1.5 : 1.0
        if energy == "Essence" { t *= (1 - 0.7 * years) * pow(80 / n.oil, 0.5) }
        if energy == "Électrique" { t *= (0.6 + 1.4 * years) * n.events.reduce(1) { $0 * $1.electric } }
        return t
    }

    func pull(_ appeal: Double, _ ratio: Double) -> Double { pow(appeal / 50, 3) * pow(max(ratio, 0.4), -2.5) }

    func rivalPull(_ m: RivalModel, _ k: Country, _ n: Save) -> Double {
        let age = Double(n.day - m.launchDay) / 365
        let level = n.difficulty == "Facile" ? 0.85 : n.difficulty == "Difficile" ? 1.15 : n.difficulty == "Expert" ? 1.3 : 1
        return pull(max(5, m.appeal - age * 2.5) * level, m.priceRatio) * taste(k, m.body, m.energy, n)
    }

    func marketSize(_ k: Country, _ n: Save) -> Double { k.size * (1 + n.cycle) * n.events.reduce(1) { $0 * $1.demand } }

    /// Demande mensuelle d'un de vos modèles, face à toutes les offres concurrentes.
    func demand(_ c: Car) -> Double {
        let margin = s.position == "Luxe" ? 1.6 : s.position == "Économique" ? 1.2 : 1.35
        let ratio = c.price / (c.cost * margin * s.inflation)
        let niche = c.price > 60000 * s.inflation ? 0.15 : 1
        var total = 0.0
        for k in Game.countries where s.markets.contains(k.name) {
            let mine = pull(appeal(c), ratio) * taste(k, c.body, c.energy, s)
            var others = 1.0
            for r in s.rivals { for m in r.models { others += rivalPull(m, k, s) } }
            for o in s.cars where o.id != c.id && o.output + o.stock > 0 { others += pull(appeal(o), 1) * taste(k, o.body, o.energy, s) }
            total += marketSize(k, s) * mine / (others + mine)
        }
        return total * niche
    }
}
