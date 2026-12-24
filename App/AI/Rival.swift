import Foundation

struct RivalModel: Codable {
    var name: String, body: String, energy: String
    var appeal: Double      // à sa sortie
    var priceRatio: Double  // 1 = prix du marché
    var launchDay: Int
}

struct Rival: Codable, Identifiable {
    var id: String { name }
    var name: String
    var cash = 300_000_000.0
    var tech = 8.0
    var reputation = 50.0
    var aggression: Double
    var units = 0
    var models: [RivalModel] = []
}
