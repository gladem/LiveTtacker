import SwiftUI
import SwiftData

struct SessionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.date, order: .reverse) private var sessions: [Session]
    @State private var showingNewSession = false

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    emptyState
                } else {
                    sessionsList
                }
            }
            .navigationTitle("LiveTracker")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewSession = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingNewSession) {
                NewSessionView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "suit.spade.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Sessions Yet")
                .font(.title2.bold())
            Text("Tap + to start your first session")
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var sessionsList: some View {
        List {
            ForEach(sessions) { session in
                NavigationLink {
                    if session.isActive {
                        ActiveSessionView(session: session)
                    } else {
                        SessionSummaryView(session: session)
                    }
                } label: {
                    SessionRowView(session: session)
                }
            }
            .onDelete(perform: deleteSessions)
        }
    }

    private func deleteSessions(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sessions[index])
        }
    }
}

struct SessionRowView: View {
    let session: Session

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(session.location)
                        .font(.headline)
                    if session.isActive {
                        Text("LIVE")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.green, in: Capsule())
                    }
                }
                HStack(spacing: 8) {
                    Text(session.stakes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("·")
                        .foregroundStyle(.secondary)
                    Text(session.date, format: .dateTime.month(.abbreviated).day())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            let profit = session.profit ?? session.runningProfit
            Text(profit >= 0 ? "+$\(profit)" : "-$\(abs(profit))")
                .font(.headline.monospacedDigit())
                .foregroundStyle(profit >= 0 ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    SessionsListView()
        .modelContainer(for: [Session.self, Hand.self, Player.self, StreetAction.self], inMemory: true)
}
