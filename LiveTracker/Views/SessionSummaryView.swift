import SwiftUI

struct SessionSummaryView: View {
    let session: Session

    private var sortedHands: [Hand] {
        session.hands.sorted { $0.handNumber > $1.handNumber }
    }

    private var profit: Int {
        session.profit ?? session.runningProfit
    }

    private var duration: TimeInterval? {
        guard let lastHand = session.hands.max(by: { $0.timestamp < $1.timestamp }) else {
            return nil
        }
        return lastHand.timestamp.timeIntervalSince(session.date)
    }

    private var handsPerHour: Double? {
        guard let duration = duration, duration > 0 else { return nil }
        let hours = duration / 3600
        return Double(session.hands.count) / hours
    }

    private var profitByPosition: [(Position, Int)] {
        var results: [Position: Int] = [:]
        for hand in session.hands {
            results[hand.position, default: 0] += hand.result
        }
        return Position.allCases.map { ($0, results[$0] ?? 0) }
    }

    private var profitByVillain: [(String, Int, Int)] {
        var results: [String: (profit: Int, count: Int)] = [:]
        for hand in session.hands {
            if let villain = hand.villain {
                let entry = results[villain.name] ?? (profit: 0, count: 0)
                results[villain.name] = (profit: entry.profit + hand.result, count: entry.count + 1)
            }
        }
        return results.map { ($0.key, $0.value.profit, $0.value.count) }
            .sorted { abs($0.1) > abs($1.1) }
    }

    private var profitByStreet: [(Street, Int, Int)] {
        var results: [Street: (profit: Int, count: Int)] = [:]
        for hand in session.hands {
            let lastStreet = hand.lastStreet
            let entry = results[lastStreet] ?? (profit: 0, count: 0)
            results[lastStreet] = (profit: entry.profit + hand.result, count: entry.count + 1)
        }
        return Street.allCases.compactMap { street in
            guard let entry = results[street] else { return nil }
            return (street, entry.profit, entry.count)
        }
    }

    private var showdownStats: (won: Int, lost: Int, total: Int) {
        let showdownHands = session.hands.filter { $0.wentToShowdown }
        let won = showdownHands.filter { $0.result > 0 }.count
        let lost = showdownHands.filter { $0.result < 0 }.count
        return (won: won, lost: lost, total: showdownHands.count)
    }

    var body: some View {
        List {
            // Overview
            Section {
                HStack {
                    Text("Result")
                    Spacer()
                    Text(profit >= 0 ? "+$\(profit)" : "-$\(abs(profit))")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(profit >= 0 ? .green : .red)
                }

                HStack {
                    Text("Buy-in")
                    Spacer()
                    Text("$\(session.buyIn)")
                        .foregroundStyle(.secondary)
                }

                if let cashOut = session.cashOut {
                    HStack {
                        Text("Cash Out")
                        Spacer()
                        Text("$\(cashOut)")
                            .foregroundStyle(.secondary)
                    }
                }

                HStack {
                    Text("Hands")
                    Spacer()
                    Text("\(session.hands.count)")
                        .foregroundStyle(.secondary)
                }

                if let hph = handsPerHour {
                    HStack {
                        Text("Hands / Hour")
                        Spacer()
                        Text(String(format: "%.0f", hph))
                            .foregroundStyle(.secondary)
                    }
                }

                if showdownStats.total > 0 {
                    HStack {
                        Text("Showdowns")
                        Spacer()
                        Text("\(showdownStats.won)W / \(showdownStats.lost)L (\(showdownStats.total) total)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Summary")
            }

            // By position
            Section("By Position") {
                ForEach(profitByPosition, id: \.0) { pos, result in
                    let handCount = session.hands.filter { $0.position == pos }.count
                    if handCount > 0 {
                        HStack {
                            Text(pos.rawValue)
                                .font(.subheadline.bold())
                                .frame(width: 40, alignment: .leading)
                            Text("\(handCount) hands")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(result >= 0 ? "+$\(result)" : "-$\(abs(result))")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(result >= 0 ? .green : .red)
                        }
                    }
                }
            }

            // By street ended
            if !profitByStreet.isEmpty {
                Section("By Street Reached") {
                    ForEach(profitByStreet, id: \.0) { street, result, count in
                        HStack {
                            Text(street.rawValue)
                                .font(.subheadline.bold())
                                .frame(width: 70, alignment: .leading)
                            Text("\(count) hands")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(result >= 0 ? "+$\(result)" : "-$\(abs(result))")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(result >= 0 ? .green : .red)
                        }
                    }
                }
            }

            // By villain
            if !profitByVillain.isEmpty {
                Section("vs Villains") {
                    ForEach(profitByVillain, id: \.0) { name, result, count in
                        HStack {
                            Text(name)
                                .font(.subheadline.bold())
                            Text("\(count) hands")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(result >= 0 ? "+$\(result)" : "-$\(abs(result))")
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(result >= 0 ? .green : .red)
                        }
                    }
                }
            }

            // Hand history
            Section("Hands") {
                ForEach(sortedHands) { hand in
                    HandRowView(hand: hand)
                }
            }
        }
        .navigationTitle("\(session.location) — \(session.date, format: .dateTime.month(.abbreviated).day())")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SessionSummaryView(session: Session(location: "Bellagio", stakes: "1/3 NL", buyIn: 300))
    }
    .modelContainer(for: [Session.self, Hand.self, Player.self, StreetAction.self], inMemory: true)
}
