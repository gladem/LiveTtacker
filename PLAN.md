# LiveTracker - Poker Hand Tracker iPhone App

## Overview
A simple, fast iPhone app for recording live poker hands at the table. Optimized for speed of entry — you should be able to log a hand in under 30 seconds between deals.

## Tech Stack
- **SwiftUI** — native iOS, modern declarative UI
- **Swift Data** (Core Data successor) — local on-device database, no server needed
- **Xcode project** — standard iOS app

## Core Data Model

### Session
- `id` (UUID)
- `date` (Date)
- `location` (String) — e.g. "Bellagio", "Home Game"
- `stakes` (String) — e.g. "1/3 NL", "2/5 NL"
- `buyIn` (Int) — in dollars
- `cashOut` (Int?) — filled when session ends
- `notes` (String?)

### Player
- `id` (UUID)
- `name` (String) — nickname or description, e.g. "Hoodie Guy", "Seat 4 Reg"
- `defaultStackSize` (Int?) — typical stack size in dollars
- `playerType` (enum?) — TAG, LAG, Nit, Calling Station, Maniac, Unknown
- `notes` (String?) — tendencies, tells, reads
- `hands` (relationship → [Hand]) — all hands involving this player
- `createdAt` (Date)

### Hand
- `id` (UUID)
- `session` (relationship → Session)
- `handNumber` (Int) — auto-incremented per session
- `timestamp` (Date)
- `position` (enum) — UTG, MP, CO, BTN, SB, BB
- `holeCards` (String?) — e.g. "AhKs" (optional, for key hands)
- `preflop` (enum) — Fold, Call, Raise, 3Bet, 4Bet+
- `potSize` (enum) — Small, Medium, Large (quick estimate)
- `result` (Int) — +/- dollar amount
- `board` (String?) — optional community cards
- `villainCards` (String?) — if shown
- `villain` (relationship → Player?) — who you played against
- `villainPosition` (enum?) — villain's seat position
- `villainStackSize` (Int?) — villain's stack at start of hand (dollars)
- `heroStackSize` (Int?) — your stack at start of hand (dollars)
- `street` (enum) — Preflop, Flop, Turn, River (where hand ended)
- `isBluff` (Bool)
- `notes` (String?) — quick note

## Screens

### 1. Sessions List (Home)
- List of sessions sorted by date
- Each row: date, location, stakes, profit/loss with color
- "+" button to start new session
- Tap to open session detail

### 2. New Session
- Quick form: Location (recent suggestions), Stakes (picker), Buy-in
- One tap to start

### 3. Active Session (Main Recording Screen)
- Running profit/loss at top
- Hand count
- **Quick-Log Hand** — the main feature:
  - Position selector (6 buttons in a row)
  - Action selector (Fold / Call / Raise / 3Bet)
  - Result: +/- dollar amount (number pad)
  - Villain selector (quick-pick from session players or add new)
  - Stack sizes (hero + villain, optional)
  - Optional: tap to expand for cards, board, notes
  - **"Log Hand"** button — saves and resets form
- Scrollable hand history below

### 4. Session Summary
- Total profit/loss
- Hands played, hands/hour
- Win rate (bb/hr if stakes entered)
- Breakdown by position (pie chart)
- Most profitable / least profitable positions
- List of all hands (tap to view/edit)

### 5. Player Notes
- List of all players you've tagged, searchable
- Each player card shows: name, type, stack range, notes
- Tap to edit player details or view hand history vs. that player
- Add new player from here or inline during hand logging
- Player types shown as color-coded badges (TAG=blue, LAG=red, Nit=gray, etc.)

### 6. Stats Dashboard
- Lifetime profit/loss graph (line chart)
- Profit by location
- Profit by stakes
- Win rate by position
- Session history

## Implementation Phases

### Phase 1 — MVP (Core Recording)
1. Set up Xcode project with SwiftUI
2. Define Swift Data models (Session, Hand, Player)
3. Sessions list screen
4. New session form
5. Active session screen with quick hand logging
6. Basic session summary

### Phase 2 — Players & Stats
7. Player notes screen (list, add, edit players)
8. Inline villain picker during hand logging (recent players + add new)
9. Stats dashboard with charts (Swift Charts)
10. Card picker UI (visual card selector)
11. Edit/delete hands
12. Session notes and end-session flow

### Phase 3 — Quality of Life
13. Export to CSV
14. Search and filter hands (by player, position, result)
15. Dark mode optimization (for casino lighting)
16. Haptic feedback on log
17. Profit/loss breakdown by villain

## Design Principles
- **Speed first** — logging a fold should be 2 taps (position + fold + done)
- **Dark theme default** — easier on eyes at the poker table
- **Large tap targets** — usable with one hand
- **Minimal required fields** — only position + action + result are needed
- **Everything else optional** — cards, board, notes expand on demand
