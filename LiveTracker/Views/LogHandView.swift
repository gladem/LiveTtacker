import SwiftUI
import SwiftData

struct LogHandView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let session: Session

    @State private var position: Position = .btn
    @State private var preflop: PreflopAction = .fold
    @State private var resultText = ""
    @State private var isWin = true
    @State private var potSize: PotSize = .small
    @State private var street: Street = .preflop
    @State private var isBluff = false
    @State private var holeCards = ""
    @State private var board = ""
    @State private var villainCards = ""
    @State private var notes = ""
    @State private var showDetails = false

    // Player / stack tracking
    @State private var selectedVillain: Player?
    @State private var showAddPlayer = false
    @State private var heroStackText = ""
    @State private var villainStackText = ""

    @Query(sort: \Player.name) private var allPlayers: [Player]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    positionSelector
                    actionSelector
                    resultInput
                    villainSection
                    detailsSection
                    logButton
                }
                .padding()
            }
            .navigationTitle("Hand #\(session.hands.count + 1)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddPlayer) {
                AddPlayerSheet { player in
                    modelContext.insert(player)
                    selectedVillain = player
                }
            }
        }
    }

    // MARK: - Position Selector
    private var positionSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Position")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                ForEach(Position.allCases) { pos in
                    Button(pos.rawValue) {
                        position = pos
                    }
                    .buttonStyle(.bordered)
                    .tint(position == pos ? .blue : .secondary)
                    .controlSize(.large)
                }
            }
        }
    }

    // MARK: - Action Selector
    private var actionSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Action")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                ForEach(PreflopAction.allCases) { action in
                    Button(action.rawValue) {
                        preflop = action
                    }
                    .buttonStyle(.bordered)
                    .tint(preflop == action ? actionColor(action) : .secondary)
                    .controlSize(.regular)
                }
            }
        }
    }

    // MARK: - Result Input
    private var resultInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Result")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button {
                    isWin.toggle()
                } label: {
                    Text(isWin ? "+" : "−")
                        .font(.title.bold())
                        .frame(width: 50, height: 50)
                        .background(isWin ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                        .foregroundStyle(isWin ? .green : .red)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Text("$")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    TextField("0", text: $resultText)
                        .font(.title2.monospacedDigit())
                        .keyboardType(.numberPad)
                }
                .padding()
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Villain / Stack Section
    private var villainSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Villain & Stacks")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            // Villain picker
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button {
                        selectedVillain = nil
                    } label: {
                        Text("None")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(selectedVillain == nil ? .blue : .secondary)

                    ForEach(allPlayers) { player in
                        Button {
                            selectedVillain = player
                            if let stack = player.defaultStackSize {
                                villainStackText = "\(stack)"
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text(player.name)
                                if let type = player.playerType, type != .unknown {
                                    Text(type.rawValue)
                                        .font(.caption2)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 1)
                                        .background(playerTypeColor(type), in: Capsule())
                                }
                            }
                            .font(.subheadline)
                        }
                        .buttonStyle(.bordered)
                        .tint(selectedVillain?.id == player.id ? .blue : .secondary)
                    }

                    Button {
                        showAddPlayer = true
                    } label: {
                        Label("New", systemImage: "plus")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                }
            }

            // Stack sizes
            HStack(spacing: 12) {
                HStack {
                    Text("Hero $")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("stack", text: $heroStackText)
                        .keyboardType(.numberPad)
                        .font(.subheadline.monospacedDigit())
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                HStack {
                    Text("Villain $")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("stack", text: $villainStackText)
                        .keyboardType(.numberPad)
                        .font(.subheadline.monospacedDigit())
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Optional Details
    private var detailsSection: some View {
        DisclosureGroup("More Details", isExpanded: $showDetails) {
            VStack(spacing: 12) {
                // Street
                HStack(spacing: 8) {
                    ForEach(Street.allCases) { s in
                        Button(s.rawValue) {
                            street = s
                        }
                        .buttonStyle(.bordered)
                        .tint(street == s ? .blue : .secondary)
                        .controlSize(.small)
                    }
                }

                // Pot size
                HStack(spacing: 8) {
                    ForEach(PotSize.allCases) { size in
                        Button(size.rawValue) {
                            potSize = size
                        }
                        .buttonStyle(.bordered)
                        .tint(potSize == size ? .blue : .secondary)
                        .controlSize(.small)
                    }
                    Spacer()
                    Toggle("Bluff", isOn: $isBluff)
                        .toggleStyle(.button)
                        .tint(isBluff ? .orange : .secondary)
                }

                TextField("Hole cards (e.g. AhKs)", text: $holeCards)
                    .textInputAutocapitalization(.characters)
                TextField("Board (e.g. Ah Kd 2c)", text: $board)
                    .textInputAutocapitalization(.characters)
                TextField("Villain cards", text: $villainCards)
                    .textInputAutocapitalization(.characters)
                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(2...4)
            }
            .padding(.top, 8)
        }
    }

    // MARK: - Log Button
    private var logButton: some View {
        Button {
            logHand()
        } label: {
            Text("Log Hand")
                .font(.title3.bold())
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Helpers
    private func logHand() {
        let amount = Int(resultText) ?? 0
        let result = isWin ? amount : -amount

        let hand = Hand(
            session: session,
            handNumber: session.hands.count + 1,
            position: position,
            preflop: preflop,
            potSize: potSize,
            result: result,
            street: street,
            isBluff: isBluff
        )

        if !holeCards.isEmpty { hand.holeCards = holeCards }
        if !board.isEmpty { hand.board = board }
        if !villainCards.isEmpty { hand.villainCards = villainCards }
        if !notes.isEmpty { hand.notes = notes }

        hand.villain = selectedVillain
        hand.heroStackSize = Int(heroStackText)
        hand.villainStackSize = Int(villainStackText)

        modelContext.insert(hand)
        dismiss()
    }

    private func actionColor(_ action: PreflopAction) -> Color {
        switch action {
        case .fold: return .gray
        case .call: return .green
        case .raise: return .orange
        case .threeBet: return .red
        case .fourBetPlus: return .purple
        }
    }

    private func playerTypeColor(_ type: PlayerType) -> Color {
        switch type {
        case .tag: return .blue
        case .lag: return .red
        case .nit: return .gray
        case .callingStation: return .orange
        case .maniac: return .purple
        case .unknown: return .secondary
        }
    }
}

// MARK: - Add Player Sheet
struct AddPlayerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var playerType: PlayerType = .unknown
    @State private var stackText = ""
    @State private var notes = ""

    let onSave: (Player) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("e.g. Hoodie Guy, Seat 4 Reg", text: $name)
                }

                Section("Player Type") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(PlayerType.allCases) { type in
                                Button(type.rawValue) {
                                    playerType = type
                                }
                                .buttonStyle(.bordered)
                                .tint(playerType == type ? .blue : .secondary)
                            }
                        }
                    }
                }

                Section("Typical Stack Size") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("e.g. 500", text: $stackText)
                            .keyboardType(.numberPad)
                    }
                }

                Section("Notes / Reads") {
                    TextField("Tendencies, tells...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let player = Player(
                            name: name,
                            playerType: playerType,
                            defaultStackSize: Int(stackText)
                        )
                        if !notes.isEmpty { player.notes = notes }
                        onSave(player)
                        dismiss()
                    }
                    .bold()
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

#Preview {
    let session = Session(location: "Bellagio", stakes: "1/3 NL", buyIn: 300)
    LogHandView(session: session)
        .modelContainer(for: [Session.self, Hand.self, Player.self], inMemory: true)
}
