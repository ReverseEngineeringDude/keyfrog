import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/models/session.dart';
import '../../core/providers/app_providers.dart';

class FallingWord {
  final String text;
  final double x;
  double y;
  final int id;
  FallingWord({required this.text, required this.x, required this.y, required this.id});
}

class GameModeScreen extends ConsumerStatefulWidget {
  const GameModeScreen({super.key});

  @override
  ConsumerState<GameModeScreen> createState() => _GameModeScreenState();
}

class _GameModeScreenState extends ConsumerState<GameModeScreen>
    with TickerProviderStateMixin {
  final List<FallingWord> _words = [];
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  Timer? _gameTimer;
  Timer? _spawnTimer;
  int _score = 0;
  double _speed = 0.005;
  bool _isGameOver = false;
  int _nextId = 0;
  DateTime? _gameStartTime;
  int _totalKeystrokes = 0;
  int _correctKeystrokes = 0;

  static const _wordPool = [
    'swift', 'flame', 'ghost', 'pixel', 'coder', 'logic', 'forge', 'bread',
    'water', 'night', 'storm', 'earth', 'cloud', 'light', 'sound', 'space',
    'macro', 'micro', 'scale', 'brief', 'clear', 'smart', 'quick', 'power',
  ];

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    _words.clear();
    _score = 0;
    _speed = 0.005;
    _isGameOver = false;
    _gameStartTime = DateTime.now();
    _totalKeystrokes = 0;
    _correctKeystrokes = 0;
    
    // Initialize Isar session via provider
    ref.read(currentSessionProvider.notifier).startSession(
      SessionMode.game, 
      'Game Mode: Falling Words',
    );
    
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (_) => _updatePhysics());
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 2000), (_) => _spawnWord());
    
    _focusNode.requestFocus();
  }

  void _spawnWord() {
    if (_isGameOver) return;
    final rng = Random();
    final text = _wordPool[rng.nextInt(_wordPool.length)];
    setState(() {
      _words.add(FallingWord(
        text: text,
        x: 0.1 + rng.nextDouble() * 0.8,
        y: -0.1,
        id: _nextId++,
      ));
    });
  }

  void _updatePhysics() {
    if (_isGameOver) return;
    
    setState(() {
      for (final word in _words) {
        word.y += _speed;
        if (word.y >= 0.9) {
          _gameOver();
        }
      }
    });

    // Gradually increase speed
    _speed += 0.000001;
  }

  void _gameOver() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    setState(() {
      _isGameOver = true;
    });

    // Finalize session and navigate
    _finalizeGameSession();
  }

  Future<void> _finalizeGameSession() async {
    final duration = DateTime.now().difference(_gameStartTime!).inSeconds;
    final sessionNotifier = ref.read(currentSessionProvider.notifier);
    
    final accuracy = _totalKeystrokes > 0 ? _correctKeystrokes / _totalKeystrokes : 1.0;
    // For game mode, we map score to rawWpm as a simple metric (10 points = 1 word)
    final wpm = (_score / 10).toDouble();

    sessionNotifier.updateLiveStats(
      rawWpm: wpm,
      adjustedWpm: wpm * accuracy,
      accuracy: accuracy,
      totalKeystrokes: _totalKeystrokes,
      errorCount: _totalKeystrokes - _correctKeystrokes,
    );

    final sessionId = await sessionNotifier.finaliseSession(duration);
    if (sessionId != null && mounted) {
      context.pushReplacementNamed('results', extra: sessionId);
    }
  }

  void _onInput(String value) {
    if (_isGameOver) return;
    
    // Simple keystroke tracking for accuracy calculation
    // Note: We don't record individual KeystrokeEvent objects for Game Mode yet
    // as it uses a standard TextField for soft/hard keyboard compatibility.
    if (value.length > _controller.text.length) {
      _totalKeystrokes += (value.length - _controller.text.length);
    }
    
    final trimmed = value.trim().toLowerCase();
    int? matchIdx;
    
    // Find the lowest matching word
    double lowestY = -1;
    for (int i = 0; i < _words.length; i++) {
        if (_words[i].text == trimmed) {
            if (_words[i].y > lowestY) {
                lowestY = _words[i].y;
                matchIdx = i;
            }
        }
    }

    if (matchIdx != null) {
      setState(() {
        _words.removeAt(matchIdx!);
        _score += 10;
        _correctKeystrokes += trimmed.length;
        _controller.clear();
      });
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Falling words
            ..._words.map((w) => Positioned(
                  left: MediaQuery.of(context).size.width * w.x,
                  top: MediaQuery.of(context).size.height * w.y,
                  child: Text(
                    w.text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                  ),
                )),

            // Baseline (Danger zone)
            Positioned(
              bottom: MediaQuery.of(context).size.height * 0.1,
              left: 0,
              right: 0,
              child: Container(
                height: 2,
                color: colors.error.withOpacity(0.3),
              ),
            ),

            // UI Overlay
            Positioned(
              top: 20,
              left: 20,
              child: Text(
                'SCORE: $_score',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.accent,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),

            // Input area
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: SizedBox(
                  width: 300,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: _onInput,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                    decoration: InputDecoration(
                      hintText: 'Type words...',
                      hintStyle: TextStyle(color: colors.textMuted),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (_isGameOver)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
