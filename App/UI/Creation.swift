import SwiftUI
import Charts

struct Creation: View {
    @EnvironmentObject var g: Game
    @State var name = ""
    @State var slogan = ""
    @State var position = "Généraliste"
    var body: some View {
        Screen(title: "Car Brands Tycoon") {
            VStack(spacing: 16) {
                TextField("Nom de votre marque", text: $name).font(.title)
                TextField("Slogan", text: $slogan)
                Picker("Positionnement", selection: $position) {
                    ForEach(["Économique", "Généraliste", "Luxe"], id: \.self) { Text($0) }
                }.pickerStyle(.segmented)
                Button("Fonder la marque") {
                    g.s.slogan = slogan; g.s.position = position; g.s.brand = name
                }.buttonStyle(.borderedProminent).disabled(name.isEmpty)
            }.glass()
        }
    }
}
