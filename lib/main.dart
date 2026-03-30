import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const DumbGolfApp());
}

class DumbGolfApp extends StatelessWidget {
  const DumbGolfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: SetupScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

String _formatScore(int score) {
  if (score == 0) return 'E';
  if (score > 0) return '+$score';
  return '$score';
}

// ── Setup Screen ──────────────────────────────────────────────────────────────

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _courseNameController = TextEditingController();
  final _courseNameFocus = FocusNode();
  int _holeCount = 18;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _courseNameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _courseNameFocus.dispose();
    super.dispose();
  }

  void _proceed() {
    final courseName = _courseNameController.text.trim();
    if (courseName.isEmpty) {
      _courseNameFocus.requestFocus();
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayersScreen(
        courseName: courseName,
        holeCount: _holeCount,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'DISC GOLF',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 56),
              TextField(
                controller: _courseNameController,
                focusNode: _courseNameFocus,
                style: const TextStyle(color: Colors.white, fontSize: 22),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  labelText: 'Course Name',
                  labelStyle: TextStyle(color: Colors.grey, fontSize: 18),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white, width: 2),
                  ),
                ),
                onSubmitted: (_) => _proceed(),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Number of holes',
                    style: TextStyle(color: Colors.white, fontSize: 22),
                  ),
                  Row(
                    children: [
                      _StepButton(
                        icon: Icons.remove,
                        onPressed: _holeCount > 1
                            ? () => setState(() => _holeCount--)
                            : null,
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          '$_holeCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _StepButton(
                        icon: Icons.add,
                        onPressed: _holeCount < 99
                            ? () => setState(() => _holeCount++)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _proceed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'NEXT',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _StepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      color: onPressed != null ? Colors.white : Colors.grey.shade800,
      iconSize: 28,
      onPressed: onPressed,
    );
  }
}

// ── Players Screen ────────────────────────────────────────────────────────────

class PlayersScreen extends StatefulWidget {
  final String courseName;
  final int holeCount;

  const PlayersScreen({
    super.key,
    required this.courseName,
    required this.holeCount,
  });

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  final List<String> _players = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _addOrStart() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      setState(() => _players.add(name));
      _nameController.clear();
      _nameFocus.requestFocus();
    } else if (_players.isNotEmpty) {
      _startGame();
    }
  }

  void _startGame() {
    if (_players.isEmpty) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ScoringScreen(
        courseName: widget.courseName,
        holeCount: widget.holeCount,
        players: List.unmodifiable(_players),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'PLAYERS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 40),
              if (_players.isNotEmpty) ...[
                for (int i = 0; i < _players.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Text(
                          '${i + 1}.',
                          style: const TextStyle(color: Colors.grey, fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _players[i],
                          style: const TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
              ],
              TextField(
                controller: _nameController,
                focusNode: _nameFocus,
                style: const TextStyle(color: Colors.white, fontSize: 22),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  labelText:
                      _players.isEmpty ? 'Player name' : 'Add another player',
                  labelStyle:
                      const TextStyle(color: Colors.grey, fontSize: 18),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white, width: 2),
                  ),
                ),
                onSubmitted: (_) => _addOrStart(),
              ),
              const SizedBox(height: 12),
              Text(
                _players.isEmpty
                    ? 'Enter a name and press Enter'
                    : 'Enter another name, or press Enter to start',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _players.isNotEmpty ? _startGame : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor: Colors.grey.shade900,
                  disabledForegroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'START GAME',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Scoring Screen ────────────────────────────────────────────────────────────

class ScoringScreen extends StatefulWidget {
  final String courseName;
  final int holeCount;
  final List<String> players;

  const ScoringScreen({
    super.key,
    required this.courseName,
    required this.holeCount,
    required this.players,
  });

  @override
  State<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends State<ScoringScreen> {
  // _scores[hole][player]
  late List<List<int>> _scores;
  // _confirmed[hole][player] — whether the player has confirmed their score
  late List<List<bool>> _confirmed;
  int _currentHole = 0;
  int _currentPlayer = 0;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    final h = widget.holeCount;
    final p = widget.players.length;
    _scores = List.generate(h, (_) => List.filled(p, 0));
    _confirmed = List.generate(h, (_) => List.filled(p, false));
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowUp) {
      setState(() => _scores[_currentHole][_currentPlayer]++);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      setState(() => _scores[_currentHole][_currentPlayer]--);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.select) {
      _confirm();
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.goBack) {
      _goBack();
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _jumpToHole(_currentHole + 1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _jumpToHole(_currentHole - 1);
    }
  }

  void _confirm() {
    final isLastPlayer = _currentPlayer == widget.players.length - 1;
    final isLastHole = _currentHole == widget.holeCount - 1;

    if (isLastPlayer && isLastHole) {
      setState(() => _confirmed[_currentHole][_currentPlayer] = true);
      _goToSummary();
    } else {
      setState(() {
        _confirmed[_currentHole][_currentPlayer] = true;
        if (isLastPlayer) {
          _currentHole++;
          _currentPlayer = 0;
        } else {
          _currentPlayer++;
        }
      });
    }
  }

  void _goBack() {
    if (_currentPlayer > 0) {
      setState(() => _currentPlayer--);
    } else if (_currentHole > 0) {
      setState(() {
        _currentHole--;
        _currentPlayer = widget.players.length - 1;
      });
    }
  }

  void _jumpToHole(int hole) {
    if (hole >= 0 && hole < widget.holeCount) {
      setState(() {
        _currentHole = hole;
        _currentPlayer = 0;
      });
    }
  }

  void _goToSummary() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => SummaryScreen(
        courseName: widget.courseName,
        players: widget.players,
        scores: _scores.map((row) => List<int>.unmodifiable(row)).toList(),
      ),
    ));
  }

  bool _isHoleComplete(int hole) =>
      _confirmed[hole].every((c) => c);

  @override
  Widget build(BuildContext context) {
    final isLastHole = _currentHole == widget.holeCount - 1;
    final isLastPlayer = _currentPlayer == widget.players.length - 1;
    final playerName = widget.players[_currentPlayer];

    return Scaffold(
      backgroundColor: Colors.black,
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKeyEvent,
        child: Column(
          children: [
            const SizedBox(height: 48),
            Text(
              widget.courseName,
              style: const TextStyle(
                  color: Colors.grey, fontSize: 20, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            Text(
              'Hole ${_currentHole + 1} of ${widget.holeCount}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            // Player name tabs for this hole
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.players.length, (i) {
                final isCurrent = i == _currentPlayer;
                final isDone = _confirmed[_currentHole][i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    widget.players[i],
                    style: TextStyle(
                      color: isCurrent
                          ? Colors.white
                          : isDone
                              ? Colors.grey.shade600
                              : Colors.grey.shade800,
                      fontSize: 16,
                      fontWeight:
                          isCurrent ? FontWeight.bold : FontWeight.normal,
                      decoration: isDone && !isCurrent
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: Colors.grey.shade600,
                    ),
                  ),
                );
              }),
            ),
            const Spacer(),
            Text(
              playerName,
              style: const TextStyle(color: Colors.grey, fontSize: 24),
            ),
            const SizedBox(height: 4),
            Text(
              _formatScore(_scores[_currentHole][_currentPlayer]),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 160,
                fontWeight: FontWeight.bold,
                height: 1,
              ),
            ),
            const Spacer(),
            _HoleIndicator(
              holeCount: widget.holeCount,
              currentHole: _currentHole,
              holeComplete:
                  List.generate(widget.holeCount, _isHoleComplete),
            ),
            const SizedBox(height: 32),
            Text(
              isLastHole && isLastPlayer
                  ? '↑↓ Score   ⌫ Back   ↵ Finish'
                  : '↑↓ Score   ⌫ Back   ↵ Confirm',
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _HoleIndicator extends StatelessWidget {
  final int holeCount;
  final int currentHole;
  final List<bool> holeComplete;

  const _HoleIndicator({
    required this.holeCount,
    required this.currentHole,
    required this.holeComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: List.generate(holeCount, (i) {
          final isCurrent = i == currentHole;
          final isComplete = holeComplete[i];
          return Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isCurrent
                  ? Colors.white
                  : isComplete
                      ? Colors.grey.shade700
                      : Colors.transparent,
              border: Border.all(
                color: isCurrent ? Colors.white : Colors.grey.shade600,
                width: isCurrent ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }
}

// ── Summary Screen ────────────────────────────────────────────────────────────

class SummaryScreen extends StatelessWidget {
  final String courseName;
  final List<String> players;
  final List<List<int>> scores; // scores[hole][player]

  const SummaryScreen({
    super.key,
    required this.courseName,
    required this.players,
    required this.scores,
  });

  @override
  Widget build(BuildContext context) {
    final totals = List.generate(
      players.length,
      (p) => scores.fold<int>(0, (sum, hole) => sum + hole[p]),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: (players.length * 80 + 100).clamp(360, 600).toDouble(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'SCORECARD',
                style: TextStyle(
                    color: Colors.grey, fontSize: 16, letterSpacing: 6),
              ),
              const SizedBox(height: 12),
              Text(
                courseName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              // Header: player names
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    const SizedBox(width: 88),
                    ...players.map(
                      (p) => Expanded(
                        child: Text(
                          p,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Hole rows
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (int h = 0; h < scores.length; h++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 88,
                                child: Text(
                                  'Hole ${h + 1}',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 18),
                                ),
                              ),
                              ...List.generate(
                                players.length,
                                (p) => Expanded(
                                  child: Text(
                                    _formatScore(scores[h][p]),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Divider(color: Colors.grey, height: 32),
              ),
              // Total row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 88,
                      child: Text(
                        'TOTAL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...List.generate(
                      players.length,
                      (p) => Expanded(
                        child: Text(
                          _formatScore(totals[p]),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const SetupScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'NEW GAME',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
