import SwiftUI
import SwiftData

struct NewSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var location = ""
    @State private var stakes = "1/3 NL"
    @State private var buyIn = ""

    private let commonStakes = ["1/2 NL", "1/3 NL", "2/5 NL", "5/10 NL", "PLO 1/2", "PLO 2/5"]
    private let commonLocations = ["Home Game"]

    @Query(sort: \Session.date, order: .reverse) private var recentSessions: [Session]

    private var recentLocations: [String] {
        Array(Set(recentSessions.map(\.location))).sorted()
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Location") {
                    TextField("e.g. Bellagio, Home Game", text: $location)
                        .textInputAutocapitalization(.words)

                    if !recentLocations.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(recentLocations, id: \.self) { loc in
                                    Button(loc) {
                                        location = loc
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(location == loc ? .blue : .secondary)
                                }
                            }
                        }
                    }
                }

                Section("Stakes") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(commonStakes, id: \.self) { stake in
                                Button(stake) {
                                    stakes = stake
                                }
                                .buttonStyle(.bordered)
                                .tint(stakes == stake ? .blue : .secondary)
                            }
                        }
                    }
                }

                Section("Buy-in") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("300", text: $buyIn)
                            .keyboardType(.numberPad)
                    }
                }
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        startSession()
                    }
                    .bold()
                    .disabled(location.isEmpty || buyIn.isEmpty)
                }
            }
        }
    }

    private func startSession() {
        guard let buyInAmount = Int(buyIn) else { return }
        let session = Session(location: location, stakes: stakes, buyIn: buyInAmount)
        modelContext.insert(session)
        dismiss()
    }
}

#Preview {
    NewSessionView()
        .modelContainer(for: [Session.self, Hand.self, Player.self], inMemory: true)
}
