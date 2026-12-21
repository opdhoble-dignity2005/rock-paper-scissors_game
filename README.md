# Rock Paper Scissors

A fast, tactile **Rock Paper Scissors vs. Bot** game built with Flutter, featuring a live win-streak counter and quick keyboard shortcuts.

## Features

- **Play vs. Bot** — Instant rounds with animated You vs. Bot move reveals and outcome details (`Rock crushes Scissors`, `Paper covers Rock`, `Scissors cuts Paper`)
- **Win-Streak Counter** — Tracks your current streak (with a flame highlight at streak ≥ 2) and your best streak for the session
- **Keyboard Shortcuts** — Play hands-free with `R`, `P`, and `S` (matching key-cap badges are shown on each button)
- **Scoreboard & History** — Live Wins / Draws / Losses counts plus a Recent Rounds strip showing your last 8 outcomes (`W`, `L`, `D`)
- **One-Click Reset** — Clears scores, streaks, and round history
- **Responsive Dark-Slate UI** — Designed to fit cleanly on an `800×600` desktop/web window without scrolling, while still adapting gracefully to smaller screens

## Controls

| Key | Move |
| --- | --- |
| `R` | Rock ✊ |
| `P` | Paper ✋ |
| `S` | Scissors ✌️ |

You can also click or tap any of the move buttons directly.

## Getting Started

### Prerequisites

- Flutter `3.50+` (Dart `3.14+`)

### Run

```bash
flutter pub get
flutter run -d macos    # macOS desktop
flutter run -d chrome   # Web (Chrome)
```

### Analyze & Test

```bash
flutter analyze
flutter test
```

## Project Structure

- [`lib/main.dart`](lib/main.dart) — Game models (`Move`, `RoundOutcome`, `RoundResult`), state management, keyboard shortcuts, and UI
- [`test/widget_test.dart`](test/widget_test.dart) — Widget tests covering initial state, button taps, `R`/`P`/`S` keyboard shortcuts, win/loss/draw streak tracking, and reset
