import SwiftUI
import SwiftData

struct LogHandView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let session: Session

    // Core hand info
    @State private var position: Position = .btn
    @State private var resultText = ""
    @State private var isWin = true
    @State private var potSize: PotSize = .small
    @State private var isBluff = false
    @State private var holeCards = ""
    @State private var villainCards = ""
    @State private var notes = ""

    // Street-by-street actions
    @State private var currentStreet: Street = .preflop
    @State private var streetEntries: [Street: StreetEntry] = [:]
    @State private var handEnded = false

    // Player / stack tracking
    @State private var selectedVillain: Player?
    @State private var showAddPlayer = false
    @State private var heroStackText = ""
    @State private var villainStackText = ""

    @Query(sort: \Player.name) private var allPlayers: [Player]

    struct StreetEntry: Equatable {
        var action: StreetActionType
        var betAmount: String = ""
        var boardCards: String = ""
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    positionSelector
                    streetTimeline
                    currentStreetInput
                    if handEnded {
                        resultInput
                        villainSection
                        moreDetailsSection
                        logButton
                    }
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

    // MARK: - Street Timeline
    private var streetTimeline: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Action")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                ForEach(Street.allCases) { street in
                    let entry = streetEntries[street]
                    let isCurrent = street == currentStreet && !handEnded
                    let isCompleted = entry != nil

                    Button {
                        if isCompleted && !handEnded {
                            // Allow editing a completed street
                            currentStreet = street
                        } else if isCompleted && handEnded {
                            // Re-open to edit
                            handEnded = false
                            currentStreet = street
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(street.rawValue)
                                .font(.caption.bold())

                            if let entry = entry {
                                Text(entry.action.rawValue)
                                    .font(.caption2)
                                if let amount = Int(entry.betAmount), amount > 0 {
                                    Text("$\(amount)")
                                        .font(.caption2.monospacedDigit())
                                }
                            } else if isCurrent {
                                Text("...")
                                    .font(.caption2)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(isCurrent ? Color.blue.opacity(0.2) :
                                      isCompleted ? actionBackground(entry!.action) :
                                      Color.clear)
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isCurrent ? Color.blue : Color.clear, lineWidth: 2)
                        }
                    }
                    .disabled(!isCompleted && !isCurrent)

                    if street != .river {
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    // MARK: - Current Street Input
    @ViewBuilder
    private var currentStreetInput: some View {
        if !handEnded {
            VStack(alignment: .leading, spacing: 12) {
                Text(currentStreet.rawValue)
                    .font(.headline)

                // Action buttons for this street
                let actions = actionsForStreet(currentStreet)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(actions) { action in
                        let isSelected = streetEntries[currentStreet]?.action == action
                        Button {
                            selectAction(action)
                        } label: {
                            Text(action.rawValue)
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(isSelected ? actionColor(action).opacity(0.25) : Color(.systemGray5))
                                .foregroundStyle(isSelected ? actionColor(action) : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                // Bet amount (if applicable)
                if let entry = streetEntries[currentStreet], entry.action.isAggressive || entry.action == .call {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("Amount", text: betAmountBinding)
                            .keyboardType(.numberPad)
                            .font(.headline.monospacedDigit())
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Board cards for flop/turn/river
                if currentStreet != .preflop {
                    TextField(boardPlaceholder, text: boardCardsBinding)
                        .textInputAutocapitalization(.characters)
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Next street / end hand buttons
                if streetEntries[currentStreet] != nil {
                    HStack(spacing: 12) {
                        if let next = currentStreet.next, streetEntries[currentStreet]?.action != .fold {
                            Button {
                                advanceToStreet(next)
                            } label: {
                                Label("Next: \(next.rawValue)", systemImage: "arrow.right")
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.blue)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }

                        Button {
                            endHand()
                        } label: {
                            Text(streetEntries[currentStreet]?.action == .fold ? "Hand Over" : "End Hand")
                                .font(.subheadline.bold())
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(streetEntries[currentStreet]?.action == .fold ? Color.gray : Color.orange)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Result Input
    private var resultInput: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Result")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)

            // Quick summary of action
            Text(actionSummaryText)
                .font(.caption)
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

    // MARK: - More Details
    private var moreDetailsSection: some View {
        DisclosureGroup("More Details") {
            VStack(spacing: 12) {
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

    // MARK: - Logic

    private func actionsForStreet(_ street: Street) -> [StreetActionType] {
        switch street {
        case .preflop:
            return [.fold, .call, .raise, .threeBet, .fourBetPlus, .allIn]
        default:
            return [.fold, .check, .call, .bet, .raise, .allIn]
        }
    }

    private func selectAction(_ action: StreetActionType) {
        var entry = streetEntries[currentStreet] ?? StreetEntry(action: action)
        entry.action = action
        streetEntries[currentStreet] = entry

        // Auto-end on fold
        if action == .fold {
            endHand()
        }
    }

    private func advanceToStreet(_ next: Street) {
        currentStreet = next
    }

    private func endHand() {
        handEnded = true

        // If folded preflop with no result entered, default to 0
        if streetEntries[.preflop]?.action == .fold && resultText.isEmpty {
            resultText = "0"
            isWin = true
        }
    }

    private var betAmountBinding: Binding<String> {
        Binding(
            get: { streetEntries[currentStreet]?.betAmount ?? "" },
            set: { streetEntries[currentStreet]?.betAmount = $0 }
        )
    }

    private var boardCardsBinding: Binding<String> {
        Binding(
            get: { streetEntries[currentStreet]?.boardCards ?? "" },
            set: { streetEntries[currentStreet]?.boardCards = $0 }
        )
    }

    private var boardPlaceholder: String {
        switch currentStreet {
        case .flop: return "Flop cards (e.g. Ah Kd 2c)"
        case .turn: return "Turn card (e.g. 7s)"
        case .river: return "River card (e.g. Jh)"
        case .preflop: return ""
        }
    }

    private var actionSummaryText: String {
        Street.allCases.compactMap { street -> String? in
            guard let entry = streetEntries[street] else { return nil }
            var text = "\(street.rawValue): \(entry.action.rawValue)"
            if let amount = Int(entry.betAmount), amount > 0 {
                text += " $\(amount)"
            }
            return text
        }.joined(separator: " → ")
    }

    private func logHand() {
        let amount = Int(resultText) ?? 0
        let result = isWin ? amount : -amount

        let hand = Hand(
            session: session,
            handNumber: session.hands.count + 1,
            position: position,
            potSize: potSize,
            result: result,
            isBluff: isBluff
        )

        if !holeCards.isEmpty { hand.holeCards = holeCards }
        if !villainCards.isEmpty { hand.villainCards = villainCards }
        if !notes.isEmpty { hand.notes = notes }
        hand.villain = selectedVillain
        hand.heroStackSize = Int(heroStackText)
        hand.villainStackSize = Int(villainStackText)

        modelContext.insert(hand)

        // Create StreetAction records
        for street in Street.allCases {
            if let entry = streetEntries[street] {
                let sa = StreetAction(
                    street: street,
                    action: entry.action,
                    betAmount: Int(entry.betAmount),
                    boardCards: entry.boardCards.isEmpty ? nil : entry.boardCards
                )
                sa.hand = hand
                modelContext.insert(sa)
            }
        }

        dismiss()
    }

    private func actionColor(_ action: StreetActionType) -> Color {
        switch action {
        case .fold: return .gray
        case .check: return .teal
        case .call: return .green
        case .bet: return .orange
        case .raise: return .orange
        case .threeBet: return .red
        case .fourBetPlus: return .purple
        case .allIn: return .pink
        }
    }

    private func actionBackground(_ action: StreetActionType) -> Color {
        actionColor(action).opacity(0.15)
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
        .modelContainer(for: [Session.self, Hand.self, Player.self, StreetAction.self], inMemory: true)
}
