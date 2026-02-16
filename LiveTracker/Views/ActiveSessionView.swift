import SwiftUI
import SwiftData

struct ActiveSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var session: Session

    @State private var showingLogHand = false
    @State private var showingEndSession = false
    @State private var cashOutText = ""

    private var sortedHands: [Hand] {
        session.hands.sorted { $0.handNumber > $1.handNumber }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerCard

            if sortedHands.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("No hands logged yet")
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else {
                List(sortedHands) { hand in
                    HandRowView(hand: hand)
                }
                .listStyle(.plain)
            }

            bottomBar
        }
        .navigationTitle(session.location)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("End") {
                    cashOutText = "\(session.buyIn + session.runningProfit)"
                    showingEndSession = true
                }
                .tint(.red)
            }
        }
        .sheet(isPresented: $showingLogHand) {
            LogHandView(session: session)
        }
        .alert("End Session", isPresented: $showingEndSession) {
            TextField("Cash out amount", text: $cashOutText)
                .keyboardType(.numberPad)
            Button("End Session") {
                if let cashOut = Int(cashOutText) {
                    session.cashOut = cashOut
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter your cash out amount")
        }
    }

    // MARK: - Header
    private var headerCard: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(session.stakes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    let profit = session.runningProfit
                    Text(profit >= 0 ? "+$\(profit)" : "-$\(abs(profit))")
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundStyle(profit >= 0 ? .green : .red)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("\(session.hands.count)")
                        .font(.title2.bold().monospacedDigit())
                    Text("hands")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
    }

    // MARK: - Bottom Bar
    private var bottomBar: some View {
        Button {
            showingLogHand = true
        } label: {
            Label("Log Hand", systemImage: "plus.circle.fill")
                .font(.title3.bold())
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding()
    }
}

// MARK: - Hand Row
struct HandRowView: View {
    let hand: Hand

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Top line: hand number, position, result
            HStack {
                HStack(spacing: 6) {
                    Text("#\(hand.handNumber)")
                        .font(.subheadline.bold().monospacedDigit())
                    Text(hand.position.rawValue)
                        .font(.caption.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.blue.opacity(0.2))
                        .clipShape(Capsule())
                }

                if let villain = hand.villain {
                    Text("vs \(villain.name)")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }

                if hand.isBluff {
                    Text("BLUFF")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }

                Spacer()

                // Stack info
                if hand.heroStackSize != nil || hand.villainStackSize != nil {
                    HStack(spacing: 6) {
                        if let hs = hand.heroStackSize {
                            Text("H:$\(hs)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        if let vs = hand.villainStackSize {
                            Text("V:$\(vs)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Text(hand.result >= 0 ? "+$\(hand.result)" : "-$\(abs(hand.result))")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(hand.result >= 0 ? .green : .red)
                    .frame(minWidth: 70, alignment: .trailing)
            }

            // Street action timeline
            if !hand.streetActions.isEmpty {
                HStack(spacing: 2) {
                    ForEach(hand.sortedActions) { sa in
                        HStack(spacing: 2) {
                            Text(streetAbbrev(sa.street))
                                .font(.caption2.bold())
                                .foregroundStyle(.secondary)
                            Text(sa.action.rawValue)
                                .font(.caption2)
                                .foregroundStyle(actionColor(sa.action))
                            if let amount = sa.betAmount, amount > 0 {
                                Text("$\(amount)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(actionColor(sa.action))
                            }
                        }
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(actionColor(sa.action).opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 4))

                        if sa.street != hand.sortedActions.last?.street {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }

            // Board cards if present
            let boardText = hand.sortedActions.compactMap(\.boardCards).joined(separator: " | ")
            if !boardText.isEmpty {
                Text(boardText)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func streetAbbrev(_ street: Street) -> String {
        switch street {
        case .preflop: return "PF"
        case .flop: return "F"
        case .turn: return "T"
        case .river: return "R"
        }
    }

    private func actionColor(_ action: StreetActionType) -> Color {
        switch action {
        case .fold: return .gray
        case .check: return .teal
        case .call: return .green
        case .bet, .raise: return .orange
        case .threeBet: return .red
        case .fourBetPlus: return .purple
        case .allIn: return .pink
        }
    }
}

#Preview {
    NavigationStack {
        ActiveSessionView(session: Session(location: "Bellagio", stakes: "1/3 NL", buyIn: 300))
    }
    .modelContainer(for: [Session.self, Hand.self, Player.self, StreetAction.self], inMemory: true)
}
