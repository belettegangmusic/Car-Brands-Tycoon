import SwiftUI
import Charts

struct Designer: View {
    @EnvironmentObject var g: Game
    @Environment(\.dismiss) var dismiss
    @State var car: Car
    var energies: [String] { ["Essence"] + ["Hybride", "Électrique"].filter { g.s.tech.contains($0) } }
    let development = 3_000_000.0
    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $car.name)
                Picker("Carrosserie", selection: $car.body) { ForEach(Game.bodies.keys.sorted(), id: \.self) { Text($0) } }
                Picker("Motorisation", selection: $car.energy) { ForEach(energies, id: \.self) { Text($0) } }
                slider("Puissance : \(Int(car.power)) ch", $car.power, 60...800, 10)
                slider("Qualité : \(Int(car.quality))/100", $car.quality, 20...100, 5)
                slider("Prix : \(money(car.price))", $car.price, 8000...300000, 1000)
                Section("Fiche calculée") {
                    Text("Poids \(Int(car.weight)) kg, \(car.topSpeed) km/h")
                    Text("Coût de production \(money(car.cost))")
                    Text("Demande estimée \(Int(g.demand(car)))/mois")
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Développer (\(money(development)))") {
                        g.develop(car, price: development); dismiss()
                    }.disabled(g.s.cash < development)
                }
            }
        }
    }
    func slider(_ t: String, _ v: Binding<Double>, _ r: ClosedRange<Double>, _ step: Double) -> some View {
        VStack(alignment: .leading) { Text(t); Slider(value: v, in: r, step: step) }
    }
}
