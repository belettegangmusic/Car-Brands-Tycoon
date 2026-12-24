import Foundation

final class Game: ObservableObject {
    static let bodies: [String: Double] = ["Citadine": 1000, "Berline": 1400, "SUV": 1700, "Coupé": 1350, "Pickup": 2100, "Utilitaire": 1900, "Supercar": 1400]
    static let countries = [
        Country(name: "France", size: 2600, likes: ["Citadine", "Électrique"], entry: 0),
        Country(name: "Allemagne", size: 4000, likes: ["Berline", "Coupé"], entry: 6_000_000),
        Country(name: "Japon", size: 4500, likes: ["Citadine", "Hybride"], entry: 9_000_000),
        Country(name: "États-Unis", size: 12000, likes: ["SUV", "Pickup"], entry: 25_000_000)]
    static let techs = [
        Tech(name: "ABS", cost: 30, bonus: 3), Tech(name: "ESP", cost: 60, bonus: 4, needs: "ABS"),
        Tech(name: "Écran central", cost: 50, bonus: 3), Tech(name: "Conduite assistée", cost: 180, bonus: 7, needs: "Écran central"),
        Tech(name: "Hybride", cost: 100, bonus: 2), Tech(name: "Électrique", cost: 220, bonus: 3, needs: "Hybride"),
        Tech(name: "Châssis aluminium", cost: 140, bonus: 6), Tech(name: "Carbone", cost: 320, bonus: 9, needs: "Châssis aluminium")]

    static func file(_ slot: Int) -> URL { URL.documentsDirectory.appending(path: slot == 1 ? "partie.json" : "partie-\(slot).json") }
    static func read(_ slot: Int) -> Save? { (try? Data(contentsOf: file(slot))).flatMap { try? JSONDecoder().decode(Save.self, from: $0) } }

    @Published var s = Save() { didSet { if !busy { persist() } } }
    @Published var playing = false
    @Published var slot = UserDefaults.standard.object(forKey: "slot") as? Int ?? 1
    private var busy = false

    func persist() { if playing { try? JSONEncoder().encode(s).write(to: Game.file(slot), options: .atomic) } }

    func load(_ i: Int) {
        guard let save = Game.read(i) else { return }
        playing = false; slot = i; s = save; playing = true
        UserDefaults.standard.set(i, forKey: "slot")
    }

    func newGame(_ i: Int, difficulty: String) {
        var n = Save()
        n.difficulty = difficulty
        n.cash = ["Facile": 70_000_000, "Difficile": 30_000_000, "Expert": 22_000_000, "Bac à sable": 5_000_000_000][difficulty] ?? 40_000_000
        playing = false; slot = i; s = n; playing = true
        persist()
        UserDefaults.standard.set(i, forKey: "slot")
    }

    static func date(_ day: Int) -> Date {
        let start = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1))!
        return Calendar.current.date(byAdding: .day, value: day, to: start)!
    }
    static func text(_ day: Int) -> String { date(day).formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "fr_FR"))) }

    var value: Double { s.cash - s.debt + s.capacity * 25_000 + s.reputation * 1_000_000 }
    var bankrupt: Bool { s.cash < -10_000_000 && s.difficulty != "Bac à sable" }
    var techBonus: Double { Game.techs.filter { s.tech.contains($0.name) }.reduce(0) { $0 + $1.bonus } }

    func appeal(_ c: Car) -> Double {
        let age = Double(s.day - c.launchDay) / 365
        return max(5, c.quality * 0.6 + min(25, c.power / 16) + c.tech + s.reputation * 0.3 - age * 2.5)
    }

    func spend(_ amount: Double) { var n = s; n.cash -= amount; n.monthCosts += amount; s = n }

    func develop(_ car: Car, price: Double) {
        var c = car
        c.tech = techBonus
        c.launchDay = s.day
        var n = s
        n.cash -= price
        n.monthCosts += price
        n.cars.append(c)
        n.journal.append(Entry(day: n.day, text: "Lancement du modèle \(c.name)."))
        s = n
    }

    func advance(days: Int) {
        busy = true
        for _ in 0..<days where !bankrupt { day() }
        busy = false
        persist()
    }

    func day() {
        var n = s
        let supply = n.events.reduce(1) { $0 * $1.supply }
        var free = n.capacity / 30 * supply
        for i in n.cars.indices {
            let made = min(n.cars[i].output / 30, free)
            free -= made
            let cost = made * n.cars[i].cost * n.inflation
            n.cars[i].stock += made
            let sold = min(n.cars[i].stock, demand(n.cars[i]) / 30 * Double.random(in: 0.8...1.2))
            n.cars[i].stock -= sold
            // ventes entières, sans perdre les fractions d'une journée à l'autre
            let before = n.monthUnits
            n.monthUnits += sold
            n.cars[i].sold += Int(n.monthUnits) - Int(before)
            let income = sold * n.cars[i].price
            n.cash += income - cost
            n.monthRevenue += income
            n.monthCosts += cost
        }
        n.day += 1
        n.events.removeAll { $0.endDay <= n.day }
        if Calendar.current.component(.day, from: Game.date(n.day)) == 1 { closeMonth(&n) }
        s = n
    }

}
