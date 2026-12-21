# Rock Paper Scissors

A fast, tactile **Rock Paper Scissors** game built with Flutter — play solo **vs. Bot** or **1v1** on the same device, complete with live win-streak tracking and keyboard shortcuts.

## Features

- **vs. Bot Mode** — Instant rounds against the bot with animated move reveals and outcome details (`Rock crushes Scissors`, `Paper covers Rock`, `Scissors cuts Paper`)
- **1v1 Local Mode** — Pass-and-play or same-keyboard **Player 1 vs. Player 2** with hidden picks (`Ready` / `🔒`) so neither player can peek before both lock in
- **Separate Mode Stats** — Switching between `vs. Bot` and `1v1` keeps each mode's score, streak, and recent history intact
- **Win-Streak Counter** — Tracks the current streak (with a flame highlight at streak ≥ 2, and shows whether P1 or P2 holds it in `1v1`) plus your best streak
- **Scoreboard & History** — Live Wins / Draws / Losses counts (or P1 Wins / Draws / P2 Wins in `1v1`) and a Recent Rounds strip showing the last 8 outcomes
- **One-Click Reset** — Clears the current mode's scores, streaks, history, and any pending locked pick
- **Responsive Dark-Slate UI** — Designed to fit cleanly on an `800×600` desktop/web window without scrolling, while adapting gracefully to phones

## Controls

### vs. Bot

| Key | Move |
| --- | --- |
| `R` | Rock ✊ |
| `P` | Paper ✋ |
| `S` | Scissors ✌️ |

### 1v1 (Player 1 vs. Player 2)

| Move | Player 1 | Player 2 |
| --- | --- | --- |
| Rock ✊ | `A` | `J` |
| Paper ✋ | `S` | `K` |
| Scissors ✌️ | `D` | `L` |

On touchscreens or mouse, tap any move button: Player 1 locks in first (hidden), then Player 2 taps to reveal both moves.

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

## Android APK (GitHub Actions)

Every push to `main` (or manual trigger in the **Actions** tab) runs [`build-apk.yml`](.github/workflows/build-apk.yml) to analyze, test, and build the release APK (`rps-game-release-apk`).

## Project Structure

- [`lib/main.dart`](lib/main.dart) — Game models (`GameMode`, `Move`, `RoundOutcome`, `RoundResult`), per-mode state, keyboard shortcuts, and UI
- [`test/widget_test.dart`](test/widget_test.dart) — Widget tests covering `vs. Bot` and `1v1` gameplay, hidden picks, keyboard shortcuts, streak tracking, and reset
