import Foundation

struct Car: Codable, Identifiable {
    var id = UUID()
    var name = "Nouveau modèle"
    var body = "Citadine"
    var energy = "Essence"
    var power = 90.0
    var quality = 50.0
    var price = 18000.0
    var output = 0.0
    var sold = 0
    var stock = 0.0
    var tech = 0.0          // technologies figées à la conception
    var launchDay = 0

    var weight: Double { (Game.bodies[body] ?? 1200) + (energy == "Électrique" ? 300 : 0) + power * 0.6 }
    var cost: Double { weight * 6 + power * 35 + quality * 90 + (energy == "Électrique" ? 6000 : energy == "Hybride" ? 2500 : 0) }
    var topSpeed: Int { Int(90 + pow(power * 1000 / weight, 0.5) * 17) }
    var sprint: Double { max(2.2, weight / power * 0.75) }
}
