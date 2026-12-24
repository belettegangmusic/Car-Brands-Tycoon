import Foundation

struct Event: Codable, Identifiable {
    var id = UUID()
    var name: String
    var endDay: Int
    var demand = 1.0
    var oil = 1.0
    var electric = 1.0
    var supply = 1.0
}

struct MonthRecord: Codable, Identifiable {
    var id: Int
    var revenue: Double, costs: Double, profit: Double, cash: Double, share: Double
    var units: Int
}

struct Entry: Codable { var day: Int; var text: String }

struct Save: Codable {
    var version = 2
    var difficulty: String?   // optionnel : les anciennes sauvegardes restent lisibles
    var brand = ""
    var slogan = ""
    var position = "Généraliste"
    var day = 0
    var cash = 40_000_000.0
    var debt = 0.0
    var reputation = 20.0
    var points = 0.0
    var capacity = 400.0
    var cars: [Car] = []
    var tech: [String] = []
    var markets = ["France"]
    var inflation = 1.0
    var cycle = 0.0
    var oil = 80.0
    var events: [Event] = []
    var records: [MonthRecord] = []
    var journal = [Entry(day: 0, text: "Fondation de l’entreprise.")]
    var monthRevenue = 0.0
    var monthCosts = 0.0
    var monthUnits = 0.0
    var rivals: [Rival] = Save.startingRivals()

    static func startingRivals() -> [Rival] {
        [("Veltra", 0.6), ("Kaizen Motors", 0.4), ("Adler Werke", 0.2), ("Liberty Auto", 0.8)].map { name, aggression -> Rival in
            var r = Rival(name: name, aggression: aggression)
            r.models = ["Citadine", "Berline", "SUV"].enumerated().map { i, body in
                RivalModel(name: "\(name.prefix(1))\(i + 1)", body: body, energy: "Essence", appeal: .random(in: 42...55), priceRatio: 1, launchDay: -Int.random(in: 0...700))
            }
            return r
        }
    }
}
