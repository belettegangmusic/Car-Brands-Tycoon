import Foundation

extension Game {
    func log(_ n: inout Save, _ text: String) { n.journal.append(Entry(day: n.day, text: text)) }

    func closeMonth(_ n: inout Save) {
        let stock = n.cars.reduce(0) { $0 + $1.stock }
        var fixed = (n.capacity * 400 + stock * 120 + Double(n.markets.count) * 150_000) * n.inflation + n.debt * 0.006
        var profit = n.monthRevenue - n.monthCosts - fixed
        if profit > 0 { fixed += profit * 0.25; profit *= 0.75 }
        n.cash -= fixed
        let market = Game.countries.reduce(0) { $0 + marketSize($1, n) }
        let share = n.monthUnits / market * 100
        n.records.append(MonthRecord(id: n.records.count, revenue: n.monthRevenue, costs: n.monthCosts + fixed, profit: profit, cash: n.cash, share: share, units: Int(n.monthUnits)))
        let quality = n.cars.isEmpty ? 40 : n.cars.reduce(0) { $0 + $1.quality } / Double(n.cars.count)
        n.reputation = min(100, max(0, n.reputation + n.monthUnits / 2000 * (quality - 40) / 40))
        n.points += 12 + n.reputation / 5
        n.monthRevenue = 0
        n.monthCosts = 0
        n.monthUnits = 0
        economy(&n)
        rivalsTurn(&n)
        if n.cash < 0 { log(&n, "Trésorerie négative : empruntez ou réduisez la production.") }
    }
}
