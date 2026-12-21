import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const RpsGameApp());
}

enum Move {
  rock(
    label: 'Rock',
    emoji: '✊',
    shortcut: 'R',
    beatsMessage: 'Rock crushes Scissors',
    color: Color(0xFFF59E0B),
  ),
  paper(
    label: 'Paper',
    emoji: '✋',
    shortcut: 'P',
    beatsMessage: 'Paper covers Rock',
    color: Color(0xFF38BDF8),
  ),
  scissors(
    label: 'Scissors',
    emoji: '✌️',
    shortcut: 'S',
    beatsMessage: 'Scissors cuts Paper',
    color: Color(0xFFF472B6),
  );

  const Move({
    required this.label,
    required this.emoji,
    required this.shortcut,
    required this.beatsMessage,
    required this.color,
  });

  final String label;
  final String emoji;
  final String shortcut;
  final String beatsMessage;
  final Color color;

  bool beats(Move other) => switch ((this, other)) {
    (Move.rock, Move.scissors) => true,
    (Move.paper, Move.rock) => true,
    (Move.scissors, Move.paper) => true,
    _ => false,
  };
}

enum RoundOutcome {
  win(label: 'WIN', badge: 'W', headline: 'You Win!', color: Color(0xFF22C55E)),
  loss(label: 'LOSS', badge: 'L', headline: 'Bot Wins', color: Color(0xFFEF4444)),
  draw(label: 'DRAW', badge: 'D', headline: "It's a Draw", color: Color(0xFF94A3B8));

  const RoundOutcome({
    required this.label,
    required this.badge,
    required this.headline,
    required this.color,
  });

  final String label;
  final String badge;
  final String headline;
  final Color color;

  static RoundOutcome evaluate(Move player, Move bot) {
    if (player == bot) return RoundOutcome.draw;
    return player.beats(bot) ? RoundOutcome.win : RoundOutcome.loss;
  }
}

class RoundResult {
  const RoundResult({
    required this.roundNumber,
    required this.playerMove,
    required this.botMove,
    required this.outcome,
  });

  final int roundNumber;
  final Move playerMove;
  final Move botMove;
  final RoundOutcome outcome;

  String get detail => switch (outcome) {
    RoundOutcome.win => playerMove.beatsMessage,
    RoundOutcome.loss => botMove.beatsMessage,
    RoundOutcome.draw => 'Both chose ${playerMove.label}',
  };
}

class RpsGameApp extends StatelessWidget {
  const RpsGameApp({super.key, this.random});

  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rock Paper Scissors',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E293B),
        ),
      ),
      home: RpsGameScreen(random: random),
    );
  }
}

class RpsGameScreen extends StatefulWidget {
  const RpsGameScreen({super.key, this.random});

  final Random? random;

  @override
  State<RpsGameScreen> createState() => _RpsGameScreenState();
}

class _RpsGameScreenState extends State<RpsGameScreen> {
  static const int _maxHistory = 8;

  late final Random _random;
  final FocusNode _focusNode = FocusNode(debugLabel: 'RpsGameShortcuts');

  int _wins = 0;
  int _losses = 0;
  int _draws = 0;
  int _streak = 0;
  int _bestStreak = 0;
  int _roundCount = 0;
  RoundResult? _lastRound;
  final List<RoundOutcome> _history = [];

  @override
  void initState() {
    super.initState();
    _random = widget.random ?? Random();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _play(Move playerMove) {
    final botMove = Move.values[_random.nextInt(Move.values.length)];
    final outcome = RoundOutcome.evaluate(playerMove, botMove);

    setState(() {
      _roundCount++;
      _lastRound = RoundResult(
        roundNumber: _roundCount,
        playerMove: playerMove,
        botMove: botMove,
        outcome: outcome,
      );

      switch (outcome) {
        case RoundOutcome.win:
          _wins++;
          _streak++;
          if (_streak > _bestStreak) _bestStreak = _streak;
        case RoundOutcome.loss:
          _losses++;
          _streak = 0;
        case RoundOutcome.draw:
          _draws++;
          _streak = 0;
      }

      _history.insert(0, outcome);
      if (_history.length > _maxHistory) {
        _history.removeLast();
      }
    });

    _focusNode.requestFocus();
  }

  void _reset() {
    setState(() {
      _wins = 0;
      _losses = 0;
      _draws = 0;
      _streak = 0;
      _bestStreak = 0;
      _roundCount = 0;
      _lastRound = null;
      _history.clear();
    });

    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyR): () => _play(Move.rock),
      const SingleActivator(LogicalKeyboardKey.keyP): () => _play(Move.paper),
      const SingleActivator(LogicalKeyboardKey.keyS): () => _play(Move.scissors),
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 12),
                      _buildStreakBanner(),
                      const SizedBox(height: 12),
                      _buildScoreboard(),
                      const SizedBox(height: 14),
                      _buildArena(),
                      const SizedBox(height: 14),
                      _buildActionButtons(),
                      const SizedBox(height: 10),
                      _buildShortcutHint(),
                      if (_history.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildHistoryStrip(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rock Paper Scissors',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'You vs. Bot',
                style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: _roundCount > 0 ? _reset : null,
          tooltip: 'Reset score',
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }

  Widget _buildStreakBanner() {
    final onFire = _streak >= 2;
    final accent = onFire ? const Color(0xFFF59E0B) : const Color(0xFF6366F1);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: onFire ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: onFire ? 0.65 : 0.30),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            onFire ? Icons.local_fire_department_rounded : Icons.bolt_rounded,
            color: accent,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WIN STREAK',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: accent,
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Text(
                    '$_streak',
                    key: ValueKey('streak-$_streak'),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'BEST',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  '$_bestStreak',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreboard() {
    return Row(
      children: [
        Expanded(
          child: _ScoreTile(
            label: 'WINS',
            value: _wins,
            color: RoundOutcome.win.color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScoreTile(
            label: 'DRAWS',
            value: _draws,
            color: RoundOutcome.draw.color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScoreTile(
            label: 'LOSSES',
            value: _losses,
            color: RoundOutcome.loss.color,
          ),
        ),
      ],
    );
  }

  Widget _buildArena() {
    final round = _lastRound;
    final borderColor = round == null
        ? const Color(0xFF334155)
        : round.outcome.color.withValues(alpha: 0.55);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FighterSlot(
                  title: 'YOU',
                  move: round?.playerMove,
                  roundNumber: round?.roundNumber ?? 0,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
              Expanded(
                child: _FighterSlot(
                  title: 'BOT',
                  move: round?.botMove,
                  roundNumber: round?.roundNumber ?? 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: round == null
                ? const Column(
                    key: ValueKey('arena-idle'),
                    children: [
                      Text(
                        'Make your move',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Click a button below or press R, P, or S',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  )
                : Column(
                    key: ValueKey('arena-round-${round.roundNumber}'),
                    children: [
                      Text(
                        round.outcome.headline,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: round.outcome.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        round.detail,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        for (var i = 0; i < Move.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _MoveButton(
              move: Move.values[i],
              isSelected: _lastRound?.playerMove == Move.values[i],
              onTap: () => _play(Move.values[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildShortcutHint() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 6,
      children: [
        for (final move in Move.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _KeyBadge(label: move.shortcut),
              const SizedBox(width: 6),
              Text(
                move.label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildHistoryStrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'RECENT',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 10),
        Wrap(
          spacing: 6,
          children: [
            for (final outcome in _history)
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: outcome.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: outcome.color.withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  outcome.badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: outcome.color,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _FighterSlot extends StatelessWidget {
  const _FighterSlot({
    required this.title,
    required this.move,
    required this.roundNumber,
  });

  final String title;
  final Move? move;
  final int roundNumber;

  @override
  Widget build(BuildContext context) {
    final currentMove = move;

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            shape: BoxShape.circle,
            border: Border.all(
              color: currentMove == null
                  ? const Color(0xFF334155)
                  : currentMove.color.withValues(alpha: 0.65),
              width: 2,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              currentMove?.emoji ?? '❔',
              key: ValueKey('$title-$roundNumber'),
              style: const TextStyle(fontSize: 40),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          currentMove?.label ?? 'Waiting',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFCBD5E1),
          ),
        ),
      ],
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.move,
    required this.isSelected,
    required this.onTap,
  });

  final Move move;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? move.color.withValues(alpha: 0.20)
          : const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? move.color : const Color(0xFF334155),
          width: isSelected ? 2 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Text(move.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(
                move.label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              _KeyBadge(label: move.shortcut),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyBadge extends StatelessWidget {
  const _KeyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF475569)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFFCBD5E1),
        ),
      ),
    );
  }
}
