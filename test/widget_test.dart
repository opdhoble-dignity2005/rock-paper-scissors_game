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
    expect(find.text('Make your move'), findsOneWidget);
    expect(find.text('WIN STREAK'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(5));
  });

  testWidgets('tracks win streak, best streak, and reset via taps', (tester) async {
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

  testWidgets('loss resets current streak while preserving best', (tester) async {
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
}
