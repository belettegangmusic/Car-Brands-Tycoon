import Foundation

extension Game {
    func economy(_ n: inout Save) {
        n.inflation *= 1 + Double.random(in: 0.0005...0.003)
        n.cycle = min(0.25, max(-0.25, n.cycle * 0.97 + .random(in: -0.02...0.021)))
        let target = 80 * n.events.reduce(1) { $0 * $1.oil }
        n.oil = max(40, n.oil + (target - n.oil) * 0.15 + .random(in: -4...4))
        guard Int.random(in: 0..<8) == 0 else { return }
        var e = [
            Event(name: "Crise pétrolière", endDay: 360, oil: 1.8),
            Event(name: "Récession", endDay: 450, demand: 0.75),
            Event(name: "Boom économique", endDay: 360, demand: 1.2),
            Event(name: "Pénurie de composants", endDay: 150, supply: 0.6),
            Event(name: "Aides à l’achat électrique", endDay: 540, electric: 1.4)
        ].randomElement()!
        if n.events.contains(where: { $0.name == e.name }) { return }
        e.endDay += n.day
        n.events.append(e)
        log(&n, "\(e.name), jusqu’au \(Game.text(e.endDay)).")
    }
}
