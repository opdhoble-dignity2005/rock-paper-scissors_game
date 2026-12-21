import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rps_game/main.dart';

class _SequenceRandom implements Random {
  _SequenceRandom(this._values);

  final List<int> _values;
  int _index = 0;

  @override
  int nextInt(int max) {
    final value = _values[_index % _values.length] % max;
    _index++;
    return value;
  }

  @override
  bool nextBool() => nextInt(2) == 0;

  @override
  double nextDouble() => nextInt(100) / 100.0;
}

void main() {
  testWidgets('initial state shows zeroed stats and prompt', (tester) async {
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([0])));

    expect(find.text('Rock Paper Scissors'), findsOneWidget);
    expect(find.text('vs. Bot'), findsOneWidget);
    expect(find.text('1v1'), findsOneWidget);
    expect(find.text('Make your move'), findsOneWidget);
    expect(find.text('WIN STREAK'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(5));
  });

  testWidgets('tracks win streak, best streak, and reset via taps', (
    tester,
  ) async {
    // Bot always picks Scissors (index 2)
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([2])));

    // Win twice with Rock
    await tester.tap(find.widgetWithText(InkWell, 'Rock'));
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('Rock crushes Scissors'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'Rock'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsNWidgets(3)); // streak, best, wins

    // Draw with Scissors resets current streak, preserves best (2)
    await tester.tap(find.widgetWithText(InkWell, 'Scissors'));
    await tester.pumpAndSettle();
    expect(find.text("It's a Draw"), findsOneWidget);
    expect(find.text('Both chose Scissors'), findsOneWidget);

    // Reset clears everything
    await tester.tap(find.byTooltip('Reset score'));
    await tester.pumpAndSettle();
    expect(find.text('Make your move'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(5));
  });

  testWidgets('keyboard shortcuts R, P, and S play rounds', (tester) async {
    // Bot picks: Scissors (2), Rock (0), Paper (1)
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([2, 0, 1])));

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('Rock crushes Scissors'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('Paper covers Rock'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('Scissors cuts Paper'), findsOneWidget);
    expect(find.text('3'), findsNWidgets(3)); // streak, best, wins
  });

  testWidgets('loss resets current streak while preserving best', (
    tester,
  ) async {
    // Round 1: bot picks Scissors (2) -> player Rock wins (streak 1, best 1)
    // Round 2: bot picks Paper (1) -> player Rock loses (streak 0, best 1)
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([2, 1])));

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('Bot Wins'), findsOneWidget);
    expect(find.text('Paper covers Rock'), findsOneWidget);
    // streak = 0, draws = 0; best = 1, wins = 1, losses = 1
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('1'), findsNWidgets(3));
  });

  testWidgets('1v1 mode supports hidden tap picks and tracks winner streak', (
    tester,
  ) async {
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([0])));

    // Switch to 1v1 mode
    await tester.tap(find.widgetWithText(InkWell, '1v1'));
    await tester.pumpAndSettle();
    expect(find.text('Player 1 vs. Player 2'), findsOneWidget);
    expect(find.text("Player 1's turn"), findsOneWidget);
    expect(find.text('P1 WINS'), findsOneWidget);
    expect(find.text('P2 WINS'), findsOneWidget);

    // P1 picks Rock (hidden)
    await tester.tap(find.widgetWithText(InkWell, 'Rock'));
    await tester.pumpAndSettle();
    expect(find.text("Player 2's turn"), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('🔒'), findsOneWidget);

    // P2 picks Scissors -> P1 wins
    await tester.tap(find.widgetWithText(InkWell, 'Scissors'));
    await tester.pumpAndSettle();
    expect(find.text('Player 1 Wins!'), findsOneWidget);
    expect(find.text('P1 WIN STREAK'), findsOneWidget);
    expect(find.text('Rock crushes Scissors · Player 1 starts next'), findsOneWidget);

    // Reset clears pending pick and 1v1 stats
    await tester.tap(find.widgetWithText(InkWell, 'Paper'));
    await tester.pumpAndSettle();
    expect(find.text('Ready'), findsOneWidget);

    await tester.tap(find.byTooltip('Reset score'));
    await tester.pumpAndSettle();
    expect(find.text("Player 1's turn"), findsOneWidget);
    expect(find.text('Ready'), findsNothing);
    expect(find.text('0'), findsNWidgets(5));
  });

  testWidgets('1v1 keyboard shortcuts work in any order and preserve Bot stats', (
    tester,
  ) async {
    // Bot picks Scissors (2) -> player wins 1 round in vs. Bot mode
    await tester.pumpWidget(RpsGameApp(random: _SequenceRandom([2])));

    await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);

    // Switch to 1v1: stats should start fresh
    await tester.tap(find.widgetWithText(InkWell, '1v1'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(5));

    // P2 locks in first with J (Rock), then P1 with D (Scissors) -> P2 wins
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    expect(find.text("Player 1's turn"), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.pumpAndSettle();
    expect(find.text('Player 2 Wins!'), findsOneWidget);
    expect(find.text('P2 WIN STREAK'), findsOneWidget);

    // Second P2 win increments P2 streak to 2
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA); // P1: Rock
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK); // P2: Paper
    await tester.pumpAndSettle();
    expect(find.text('Player 2 Wins!'), findsOneWidget);
    expect(find.byKey(const ValueKey('streak-versus-2')), findsOneWidget);
    expect(find.text('2'), findsNWidgets(5)); // streak, best, P2 wins, 2 history badges

    // Switching back to vs. Bot preserves the earlier win
    await tester.tap(find.widgetWithText(InkWell, 'vs. Bot'));
    await tester.pumpAndSettle();
    expect(find.text('You Win!'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(3)); // streak, best, wins
  });
}
