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

### 5. Stats Dashboard
- Lifetime profit/loss graph (line chart)
- Profit by location
- Profit by stakes
- Win rate by position
- Session history

## Implementation Phases

### Phase 1 — MVP (Core Recording)
1. Set up Xcode project with SwiftUI
2. Define Swift Data models (Session, Hand)
3. Sessions list screen
4. New session form
5. Active session screen with quick hand logging
6. Basic session summary

### Phase 2 — Stats & Polish
7. Stats dashboard with charts (Swift Charts)
8. Card picker UI (visual card selector)
9. Edit/delete hands
10. Session notes and end-session flow

### Phase 3 — Quality of Life
11. Export to CSV
12. Search and filter hands
13. Dark mode optimization (for casino lighting)
14. Haptic feedback on log

## Design Principles
- **Speed first** — logging a fold should be 2 taps (position + fold + done)
- **Dark theme default** — easier on eyes at the poker table
- **Large tap targets** — usable with one hand
- **Minimal required fields** — only position + action + result are needed
- **Everything else optional** — cards, board, notes expand on demand
