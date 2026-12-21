import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const RpsGameApp());
}

enum GameMode {
  bot(label: 'vs. Bot'),
  versus(label: '1v1');

  const GameMode({required this.label});

  final String label;
}

enum Move {
  rock(
    label: 'Rock',
    emoji: '✊',
    shortcut: 'R',
    p1Key: 'A',
    p2Key: 'J',
    beatsMessage: 'Rock crushes Scissors',
    color: Color(0xFFF59E0B),
  ),
  paper(
    label: 'Paper',
    emoji: '✋',
    shortcut: 'P',
    p1Key: 'S',
    p2Key: 'K',
    beatsMessage: 'Paper covers Rock',
    color: Color(0xFF38BDF8),
  ),
  scissors(
    label: 'Scissors',
    emoji: '✌️',
    shortcut: 'S',
    p1Key: 'D',
    p2Key: 'L',
    beatsMessage: 'Scissors cuts Paper',
    color: Color(0xFFF472B6),
  );

  const Move({
    required this.label,
    required this.emoji,
    required this.shortcut,
    required this.p1Key,
    required this.p2Key,
    required this.beatsMessage,
    required this.color,
  });

  final String label;
  final String emoji;
  final String shortcut;
  final String p1Key;
  final String p2Key;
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
  win(color: Color(0xFF22C55E)),
  loss(color: Color(0xFFEF4444)),
  draw(color: Color(0xFF94A3B8));

  const RoundOutcome({required this.color});

  final Color color;

  static RoundOutcome evaluate(Move first, Move second) {
    if (first == second) return RoundOutcome.draw;
    return first.beats(second) ? RoundOutcome.win : RoundOutcome.loss;
  }

  String headlineFor(GameMode mode) => switch ((mode, this)) {
    (GameMode.bot, RoundOutcome.win) => 'You Win!',
    (GameMode.bot, RoundOutcome.loss) => 'Bot Wins',
    (GameMode.bot, RoundOutcome.draw) => "It's a Draw",
    (GameMode.versus, RoundOutcome.win) => 'Player 1 Wins!',
    (GameMode.versus, RoundOutcome.loss) => 'Player 2 Wins!',
    (GameMode.versus, RoundOutcome.draw) => "It's a Draw",
  };

  String badgeFor(GameMode mode) => switch ((mode, this)) {
    (GameMode.bot, RoundOutcome.win) => 'W',
    (GameMode.bot, RoundOutcome.loss) => 'L',
    (GameMode.bot, RoundOutcome.draw) => 'D',
    (GameMode.versus, RoundOutcome.win) => '1',
    (GameMode.versus, RoundOutcome.loss) => '2',
    (GameMode.versus, RoundOutcome.draw) => 'D',
  };

  Color colorFor(GameMode mode) => switch ((mode, this)) {
    (GameMode.versus, RoundOutcome.win) => const Color(0xFF38BDF8),
    (GameMode.versus, RoundOutcome.loss) => const Color(0xFFF472B6),
    _ => color,
  };
}

class RoundResult {
  const RoundResult({
    required this.roundNumber,
    required this.firstMove,
    required this.secondMove,
    required this.outcome,
  });

  final int roundNumber;
  final Move firstMove;
  final Move secondMove;
  final RoundOutcome outcome;

  String get detail => switch (outcome) {
    RoundOutcome.win => firstMove.beatsMessage,
    RoundOutcome.loss => secondMove.beatsMessage,
    RoundOutcome.draw => 'Both chose ${firstMove.label}',
  };
}

class _ModeStats {
  static const int maxHistory = 8;

  int firstWins = 0;
  int secondWins = 0;
  int draws = 0;
  int streak = 0;
  int bestStreak = 0;
  int? streakOwner; // 1 for P1/You, 2 for P2 (in 1v1)
  int roundCount = 0;
  RoundResult? lastRound;
  final List<RoundOutcome> history = [];

  bool get hasProgress => roundCount > 0;

  void record(RoundResult result, GameMode mode) {
    roundCount++;
    lastRound = result;

    switch (result.outcome) {
      case RoundOutcome.win:
        firstWins++;
        if (mode == GameMode.versus) {
          if (streakOwner == 1) {
            streak++;
          } else {
            streakOwner = 1;
            streak = 1;
          }
        } else {
          streakOwner = 1;
          streak++;
        }
        if (streak > bestStreak) bestStreak = streak;
      case RoundOutcome.loss:
        secondWins++;
        if (mode == GameMode.versus) {
          if (streakOwner == 2) {
            streak++;
          } else {
            streakOwner = 2;
            streak = 1;
          }
          if (streak > bestStreak) bestStreak = streak;
        } else {
          streak = 0;
          streakOwner = null;
        }
      case RoundOutcome.draw:
        draws++;
        streak = 0;
        streakOwner = null;
    }

    history.insert(0, result.outcome);
    if (history.length > maxHistory) {
      history.removeLast();
    }
  }

  void reset() {
    firstWins = 0;
    secondWins = 0;
    draws = 0;
    streak = 0;
    bestStreak = 0;
    streakOwner = null;
    roundCount = 0;
    lastRound = null;
    history.clear();
  }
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
  static const Color _p1Accent = Color(0xFF38BDF8);
  static const Color _p2Accent = Color(0xFFF472B6);

  late final Random _random;
  final FocusNode _focusNode = FocusNode(debugLabel: 'RpsGameShortcuts');

  GameMode _mode = GameMode.bot;
  final _ModeStats _botStats = _ModeStats();
  final _ModeStats _versusStats = _ModeStats();

  // Pending hidden picks for 1v1 mode.
  Move? _pendingP1Move;
  Move? _pendingP2Move;

  _ModeStats get _stats => _mode == GameMode.bot ? _botStats : _versusStats;

  bool get _hasPendingPick => _pendingP1Move != null || _pendingP2Move != null;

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

  void _setMode(GameMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _pendingP1Move = null;
      _pendingP2Move = null;
    });
    _focusNode.requestFocus();
  }

  void _playBot(Move playerMove) {
    final botMove = Move.values[_random.nextInt(Move.values.length)];
    final outcome = RoundOutcome.evaluate(playerMove, botMove);

    setState(() {
      _botStats.record(
        RoundResult(
          roundNumber: _botStats.roundCount + 1,
          firstMove: playerMove,
          secondMove: botMove,
          outcome: outcome,
        ),
        GameMode.bot,
      );
    });
    _focusNode.requestFocus();
  }

  void _handleButtonTap(Move move) {
    if (_mode == GameMode.bot) {
      _playBot(move);
      return;
    }

    if (_pendingP1Move == null) {
      _selectVersusMove(1, move);
    } else {
      _selectVersusMove(2, move);
    }
  }

  void _selectVersusMove(int player, Move move) {
    setState(() {
      if (player == 1) {
        _pendingP1Move = move;
      } else {
        _pendingP2Move = move;
      }

      if (_pendingP1Move != null && _pendingP2Move != null) {
        final first = _pendingP1Move!;
        final second = _pendingP2Move!;
        final outcome = RoundOutcome.evaluate(first, second);
        _versusStats.record(
          RoundResult(
            roundNumber: _versusStats.roundCount + 1,
            firstMove: first,
            secondMove: second,
            outcome: outcome,
          ),
          GameMode.versus,
        );
        _pendingP1Move = null;
        _pendingP2Move = null;
      }
    });
    _focusNode.requestFocus();
  }

  void _reset() {
    setState(() {
      _stats.reset();
      if (_mode == GameMode.versus) {
        _pendingP1Move = null;
        _pendingP2Move = null;
      }
    });
    _focusNode.requestFocus();
  }

  Map<ShortcutActivator, VoidCallback> _buildShortcuts() {
    if (_mode == GameMode.bot) {
      return {
        const SingleActivator(LogicalKeyboardKey.keyR): () =>
            _playBot(Move.rock),
        const SingleActivator(LogicalKeyboardKey.keyP): () =>
            _playBot(Move.paper),
        const SingleActivator(LogicalKeyboardKey.keyS): () =>
            _playBot(Move.scissors),
      };
    }

    return {
      // Player 1: A / S / D
      const SingleActivator(LogicalKeyboardKey.keyA): () =>
          _selectVersusMove(1, Move.rock),
      const SingleActivator(LogicalKeyboardKey.keyS): () =>
          _selectVersusMove(1, Move.paper),
      const SingleActivator(LogicalKeyboardKey.keyD): () =>
          _selectVersusMove(1, Move.scissors),
      // Player 2: J / K / L
      const SingleActivator(LogicalKeyboardKey.keyJ): () =>
          _selectVersusMove(2, Move.rock),
      const SingleActivator(LogicalKeyboardKey.keyK): () =>
          _selectVersusMove(2, Move.paper),
      const SingleActivator(LogicalKeyboardKey.keyL): () =>
          _selectVersusMove(2, Move.scissors),
    };
  }

  @override
  Widget build(BuildContext context) {
    final canReset =
        _stats.hasProgress || (_mode == GameMode.versus && _hasPendingPick);

    return CallbackShortcuts(
      bindings: _buildShortcuts(),
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(canReset),
                      const SizedBox(height: 10),
                      _buildModeToggle(),
                      const SizedBox(height: 10),
                      _buildStreakBanner(),
                      const SizedBox(height: 10),
                      _buildScoreboard(),
                      const SizedBox(height: 12),
                      _buildArena(),
                      const SizedBox(height: 12),
                      _buildActionButtons(),
                      const SizedBox(height: 8),
                      _buildShortcutHint(),
                      if (_stats.history.isNotEmpty) ...[
                        const SizedBox(height: 10),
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

  Widget _buildHeader(bool canReset) {
    final subtitle = _mode == GameMode.bot
        ? 'You vs. Bot'
        : 'Player 1 vs. Player 2';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Rock Paper Scissors',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: canReset ? _reset : null,
          tooltip: 'Reset score',
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          for (final mode in GameMode.values)
            Expanded(
              child: _ModeOption(
                label: mode.label,
                icon: mode == GameMode.bot
                    ? Icons.smart_toy_rounded
                    : Icons.people_rounded,
                isSelected: _mode == mode,
                onTap: () => _setMode(mode),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStreakBanner() {
    final onFire = _stats.streak >= 2;
    final label = switch ((_mode, _stats.streakOwner)) {
      (GameMode.versus, 1) => 'P1 WIN STREAK',
      (GameMode.versus, 2) => 'P2 WIN STREAK',
      _ => 'WIN STREAK',
    };
    final accent = switch ((onFire, _mode, _stats.streakOwner)) {
      (true, _, _) => const Color(0xFFF59E0B),
      (false, GameMode.versus, 1) => _p1Accent,
      (false, GameMode.versus, 2) => _p2Accent,
      _ => const Color(0xFF6366F1),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: onFire ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(16),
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
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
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
                    '${_stats.streak}',
                    key: ValueKey('streak-${_mode.name}-${_stats.streak}'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'BEST',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  '${_stats.bestStreak}',
                  style: const TextStyle(
                    fontSize: 16,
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
    final isVersus = _mode == GameMode.versus;
    final firstColor = isVersus ? _p1Accent : RoundOutcome.win.color;
    final secondColor = isVersus ? _p2Accent : RoundOutcome.loss.color;

    return Row(
      children: [
        Expanded(
          child: _ScoreTile(
            label: isVersus ? 'P1 WINS' : 'WINS',
            value: _stats.firstWins,
            color: firstColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScoreTile(
            label: 'DRAWS',
            value: _stats.draws,
            color: RoundOutcome.draw.color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ScoreTile(
            label: isVersus ? 'P2 WINS' : 'LOSSES',
            value: _stats.secondWins,
            color: secondColor,
          ),
        ),
      ],
    );
  }

  Widget _buildArena() {
    final round = _stats.lastRound;
    final showHidden = _mode == GameMode.versus && _hasPendingPick;
    final borderColor = showHidden
        ? (_pendingP1Move == null ? _p1Accent : _p2Accent).withValues(
            alpha: 0.55,
          )
        : round == null
        ? const Color(0xFF334155)
        : round.outcome.colorFor(_mode).withValues(alpha: 0.55);

    final firstTitle = _mode == GameMode.bot ? 'YOU' : 'P1';
    final secondTitle = _mode == GameMode.bot ? 'BOT' : 'P2';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _FighterSlot(
                  title: firstTitle,
                  move: showHidden ? null : round?.firstMove,
                  isLocked: _mode == GameMode.versus && _pendingP1Move != null,
                  accentColor: _p1Accent,
                  slotKey: showHidden
                      ? '$firstTitle-pending-${_pendingP1Move != null}'
                      : '$firstTitle-round-${round?.roundNumber ?? 0}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
              Expanded(
                child: _FighterSlot(
                  title: secondTitle,
                  move: showHidden ? null : round?.secondMove,
                  isLocked: _mode == GameMode.versus && _pendingP2Move != null,
                  accentColor: _p2Accent,
                  slotKey: showHidden
                      ? '$secondTitle-pending-${_pendingP2Move != null}'
                      : '$secondTitle-round-${round?.roundNumber ?? 0}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _buildArenaStatus(round, showHidden),
          ),
        ],
      ),
    );
  }

  Widget _buildArenaStatus(RoundResult? round, bool showHidden) {
    if (_mode == GameMode.versus && showHidden) {
      final waitingForP1 = _pendingP1Move == null;
      final accent = waitingForP1 ? _p1Accent : _p2Accent;
      final playerName = waitingForP1 ? 'Player 1' : 'Player 2';
      final keysHint = waitingForP1 ? 'A, S, or D' : 'J, K, or L';
      return Column(
        key: ValueKey('arena-wait-$waitingForP1'),
        children: [
          Text(
            "$playerName's turn",
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Pick hidden — tap a move or press $keysHint',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
          ),
        ],
      );
    }

    if (round == null) {
      final isBot = _mode == GameMode.bot;
      return Column(
        key: ValueKey('arena-idle-${_mode.name}'),
        children: [
          Text(
            isBot ? 'Make your move' : "Player 1's turn",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isBot ? Colors.white : _p1Accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isBot
                ? 'Click a button below or press R, P, or S'
                : 'Tap a move (or P1: A/S/D · P2: J/K/L)',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      );
    }

    final outcomeColor = round.outcome.colorFor(_mode);
    return Column(
      key: ValueKey('arena-${_mode.name}-round-${round.roundNumber}'),
      children: [
        Text(
          round.outcome.headlineFor(_mode),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: outcomeColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _mode == GameMode.versus
              ? '${round.detail} · Player 1 starts next'
              : round.detail,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1)),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    final activeRound = _mode == GameMode.bot ? _botStats.lastRound : null;
    final badgeFor = switch (_mode) {
      GameMode.bot => (Move m) => m.shortcut,
      GameMode.versus => (Move m) => _pendingP1Move == null ? m.p1Key : m.p2Key,
    };

    return Row(
      children: [
        for (var i = 0; i < Move.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _MoveButton(
              move: Move.values[i],
              shortcutLabel: badgeFor(Move.values[i]),
              isSelected: activeRound?.firstMove == Move.values[i],
              onTap: () => _handleButtonTap(Move.values[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildShortcutHint() {
    if (_mode == GameMode.bot) {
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
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
        ],
      );
    }

    return const Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 14,
      runSpacing: 4,
      children: [
        _PlayerKeyHint(player: 'P1', keys: 'A / S / D', color: _p1Accent),
        _PlayerKeyHint(player: 'P2', keys: 'J / K / L', color: _p2Accent),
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
            for (final outcome in _stats.history)
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: outcome.colorFor(_mode).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: outcome.colorFor(_mode).withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  outcome.badgeFor(_mode),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: outcome.colorFor(_mode),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF6366F1) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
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
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$value',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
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
    required this.isLocked,
    required this.accentColor,
    required this.slotKey,
  });

  final String title;
  final Move? move;
  final bool isLocked;
  final Color accentColor;
  final String slotKey;

  @override
  Widget build(BuildContext context) {
    final currentMove = move;
    final borderColor = isLocked
        ? accentColor.withValues(alpha: 0.75)
        : currentMove == null
        ? const Color(0xFF334155)
        : currentMove.color.withValues(alpha: 0.65);
    final emoji = isLocked ? '🔒' : (currentMove?.emoji ?? '❔');
    final caption = isLocked ? 'Ready' : (currentMove?.label ?? 'Waiting');

    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              emoji,
              key: ValueKey(slotKey),
              style: const TextStyle(fontSize: 34),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          caption,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isLocked ? accentColor : const Color(0xFFCBD5E1),
          ),
        ),
      ],
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.move,
    required this.shortcutLabel,
    required this.isSelected,
    required this.onTap,
  });

  final Move move;
  final String shortcutLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? move.color.withValues(alpha: 0.20)
          : const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? move.color : const Color(0xFF334155),
          width: isSelected ? 2 : 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            children: [
              Text(move.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Text(
                move.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              _KeyBadge(label: shortcutLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerKeyHint extends StatelessWidget {
  const _PlayerKeyHint({
    required this.player,
    required this.keys,
    required this.color,
  });

  final String player;
  final String keys;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          player,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        _KeyBadge(label: keys),
      ],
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
