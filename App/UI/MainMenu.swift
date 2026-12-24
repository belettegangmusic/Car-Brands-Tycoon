import SwiftUI

struct MainMenu: View {
    @EnvironmentObject var g: Game
    @AppStorage("haptics") var haptics = true
    @State var difficulty = "Normal"
    @State var overwrite: Int?
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("Car Brands\nTycoon").font(.system(size: 56, weight: .heavy).width(.expanded))
                    .minimumScaleFactor(0.5).multilineTextAlignment(.center).padding(.vertical, 40)
                if Game.read(g.slot) != nil {
                    Button("Continuer", systemImage: "play.fill") { g.load(g.slot) }.buttonStyle(.borderedProminent).controlSize(.large).foregroundStyle(.black)
                }
                VStack(spacing: 14) {
                    Picker("Difficulté des nouvelles parties", selection: $difficulty) {
                        ForEach(["Facile", "Normal", "Difficile", "Expert", "Bac à sable"], id: \.self) { Text($0) }
                    }
                    ForEach(1...3, id: \.self) { i in
                        let save = Game.read(i)
                        HStack {
                            VStack(alignment: .leading) {
                                Text(save.map { $0.brand.isEmpty ? "Marque à créer" : $0.brand } ?? "Emplacement \(i) libre").font(.headline)
                                if let save { Text("\(Game.text(save.day)), \(money(save.cash))").font(.caption).foregroundStyle(.secondary) }
                            }
                            Spacer()
                            if save != nil { Button("Charger") { g.load(i) } }
                            Button("Nouvelle") {
                                if FileManager.default.fileExists(atPath: Game.file(i).path) { overwrite = i } else { g.newGame(i, difficulty: difficulty) }
                            }
                        }.buttonStyle(.bordered)
                    }
                    Toggle("Vibrations", isOn: $haptics)
                }.glass()
            }.padding().frame(maxWidth: 600).frame(maxWidth: .infinity)
        }
        .background(NightRoad(moving: true))
        .confirmationDialog("Remplacer cette partie ?", isPresented: Binding(get: { overwrite != nil }, set: { if !$0 { overwrite = nil } })) {
            Button("Remplacer", role: .destructive) { if let i = overwrite { g.newGame(i, difficulty: difficulty) } }
        }
    }
}
