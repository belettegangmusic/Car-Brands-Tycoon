import SwiftUI
import Charts

struct Vehicles: View {
    @EnvironmentObject var g: Game
    @State var draft: Car?
    var body: some View {
        Screen(title: "Véhicules") {
            Button("Dessiner un modèle", systemImage: "plus") { draft = Car() }.buttonStyle(.borderedProminent)
            ForEach($g.s.cars) { $car in
                VStack(alignment: .leading, spacing: 8) {
                    Label(car.name, systemImage: "car.side.fill").font(.title2.bold())
                    Text("\(car.body), \(car.energy), \(Int(car.power)) ch, \(car.topSpeed) km/h, 0 à 100 en \(String(format: "%.1f", car.sprint)) s")
                    Text("Coût \(money(car.cost * g.s.inflation)), \(car.sold) vendues, \(Int(car.stock)) en stock").foregroundStyle(.secondary)
                    Stepper("Prix : \(money(car.price))", value: $car.price, in: 5000...1_000_000, step: 500)
                    Stepper("Production : \(Int(car.output))/mois", value: $car.output, in: 0...100000, step: 50)
                    Text("Demande estimée : \(Int(g.demand(car)))/mois").foregroundStyle(.tint)
                }.glass()
            }
        }
        .sheet(item: $draft) { Designer(car: $0) }
    }
}
