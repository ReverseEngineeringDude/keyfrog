import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/session.dart';
import '../../core/models/keystroke_event.dart';
import '../../core/services/keylogger_service.dart';
import '../../core/services/stats_service.dart';
import '../../core/providers/app_providers.dart';
import '../../app/theme.dart';
import 'widgets/text_display_widget.dart';
import 'widgets/live_stats_bar.dart';

// ---------------------------------------------------------------------------
// PracticeScreen
// ---------------------------------------------------------------------------

class PracticeScreen extends ConsumerStatefulWidget {
  final SessionMode mode;
  final String? customText;
  final String? lessonTitle;
  final String? lessonId;

  const PracticeScreen({
    required this.mode,
    this.customText,
    this.lessonTitle,
    this.lessonId,
    super.key,
  });

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen>
    with TickerProviderStateMixin {
  late KeyloggerService _keylogger;
  late StatsService _stats;
  late PracticeSessionState _session;

  Timer? _ticker;
  int _elapsedSeconds = 0;
  double _rollingWpm = 0;
  double _accuracy = 1.0;
  bool _isPaused = false;
  bool _sessionStarted = false;

  String _practiceText = '';
  bool _isLoading = true;
  bool _wrongKey = false;
  bool _timerStarted = false;

  StreamSubscription<KeystrokeEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    _keylogger = ref.read(keyloggerServiceProvider);
    _stats = ref.read(statsServiceProvider);
    _loadText().then((_) {
      if (mounted) _startSession();
    });
  }

  Future<void> _loadText() async {
    final text = await _textForMode(widget.mode);
    if (mounted) {
      setState(() {
        _practiceText = text;
        _isLoading = false;
      });
    }
  }

  Future<String> _textForMode(SessionMode mode) async {
    if (widget.customText != null) return widget.customText!;

    final rng = Random();
    switch (mode) {
      case SessionMode.wordBurst:
        return _randomWords(25);
      case SessionMode.timed:
        return _randomWords(200); // endless-ish pool
      case SessionMode.quote:
        try {
          final raw = await rootBundle.loadString('data/quotes/quotes.json');
          final quotes = jsonDecode(raw) as List;
          final q = quotes[rng.nextInt(quotes.length)] as Map;
          return q['text'] as String;
        } catch (_) {
          return _randomWords(50);
        }
      case SessionMode.code:
        try {
          final raw = await rootBundle.loadString('data/code_samples/dart.json');
          final snippets = jsonDecode(raw) as List;
          final s = snippets[rng.nextInt(snippets.length)] as Map;
          return (s['code'] as String);
        } catch (_) {
          return _randomWords(50);
        }
      default:
        return _randomWords(50);
    }
  }

  String _randomWords(int count) {
    // Fallback inline words if JSON fails to load
    const words = [
      'the', 'and', 'that', 'have', 'for', 'not', 'with', 'you', 'this',
      'but', 'his', 'from', 'they', 'say', 'her', 'she', 'will', 'one',
      'all', 'would', 'there', 'their', 'what', 'out', 'about', 'who',
      'get', 'which', 'when', 'make', 'can', 'like', 'time', 'just',
      'him', 'know', 'take', 'people', 'into', 'year', 'your', 'good',
    ];
    final rng = Random();
    return List.generate(count, (_) => words[rng.nextInt(words.length)])
        .join(' ');
  }

  void _startSession() {
    final sessionNotifier = ref.read(currentSessionProvider.notifier);
    sessionNotifier.startSession(
      widget.mode,
      widget.lessonTitle ?? _practiceText,
      lessonId: widget.lessonId,
    );
    final currentSession = ref.read(currentSessionProvider);
    if (currentSession == null) return;

    final blindMode = ref.read(settingsProvider).blindMode;
    _session = PracticeSessionState(
      text: _practiceText,
      sessionId: currentSession.sessionId,
      blindMode: blindMode,
    );

    _keylogger.startSession(_session);
    _stats.reset();
    _sessionStarted = true;
    _timerStarted = false;

    _eventSub = _keylogger.events.listen(_onKeystroke);
  }

  void _startTimer() {
    if (_timerStarted) return;
    _timerStarted = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isPaused || _session.isFinished) return;
      if (mounted) {
        setState(() {
          _elapsedSeconds++;
          _rollingWpm = _stats.rollingWpm;
          ref
              .read(currentSessionProvider.notifier)
              .appendWpmSample(_rollingWpm);
        });
      }

      // Timed mode: 60 seconds
      if (widget.mode == SessionMode.timed && _elapsedSeconds >= 60) {
        _finishSession();
      }
    });
  }

  void _onKeystroke(KeystrokeEvent event) {
    if (!mounted) return;
    // Start timer on first printable keystroke
    if (!_timerStarted && event.expectedKey != '\b') {
      _startTimer();
    }

    // Ignore backspace sentinels — just rebuild UI
    if (event.expectedKey == '\b') {
      setState(() {});
      return;
    }
    _stats.recordKeystroke(event.isCorrect);
    final total = _session.results.length;
    final errors = _session.wrongChars.length;
    setState(() {
      _wrongKey = !event.isCorrect;
      _accuracy = _stats.accuracy(total, errors);
      if (_session.isFinished) _finishSession();
    });
    // Reset wrongKey flag after the shake duration
    if (!event.isCorrect) {
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _wrongKey = false);
      });
    }
  }

  void _finishSession() {
    _ticker?.cancel();
    _keylogger.stopSession();
    _eventSub?.cancel();

    final sessionNotifier = ref.read(currentSessionProvider.notifier);
    final rawWpm = _stats.calculateRawWpm(
        _session.results.values.where((v) => v).length, _elapsedSeconds);
    final acc = _accuracy;
    final adjWpm = _stats.adjustedWpm(rawWpm, acc);
    final errors = _session.wrongChars.length;

    sessionNotifier.updateLiveStats(
      rawWpm: rawWpm,
      adjustedWpm: adjWpm,
      accuracy: acc,
      totalKeystrokes: _session.results.length,
      errorCount: errors,
    );

    sessionNotifier.finaliseSession(_elapsedSeconds).then((sessionId) {
      if (sessionId != null && mounted) {
        context.pushReplacementNamed('results', extra: sessionId);
      }
    });
  }

  void _restart() {
    _ticker?.cancel();
    _keylogger.stopSession();
    _eventSub?.cancel();
    _stats.reset();
    setState(() {
      _elapsedSeconds = 0;
      _rollingWpm = 0;
      _accuracy = 1.0;
      _isPaused = false;
      _isLoading = true;
      _timerStarted = false;
    });
    ref.read(currentSessionProvider.notifier).reset();
    _loadText().then((_) {
      if (mounted) {
        setState(() {});
        _startSession();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _keylogger.stopSession();
    _eventSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        final alt = HardwareKeyboard.instance.isAltPressed;
        if (alt && event.logicalKey == LogicalKeyboardKey.keyR) {
          _restart();
        } else if (event.logicalKey == LogicalKeyboardKey.escape) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(children: [
            // Stats bar
            LiveStatsBar(
              wpm: _rollingWpm,
              accuracy: _accuracy,
              elapsedSeconds: _elapsedSeconds,
              mode: widget.mode,
              isPaused: _session.isPaused,
              lessonTitle: widget.lessonTitle,
            ),

            if (!_timerStarted && _sessionStarted)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  'Start typing to begin',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.accent.withOpacity(0.7),
                        letterSpacing: 1.5,
                      ),
                ),
              ),

            // Best practice hint for home row lessons
            if (widget.lessonTitle?.contains('Home Row') ?? false)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: colors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colors.accent.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lightbulb_outline,
                          color: colors.accent, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Best Practice: Anchor index fingers on F and J bumps.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),

            // Main typing area
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: _sessionStarted
                        ? TextDisplayWidget(
                            session: _session,
                            wrongKey: _wrongKey,
                          )
                        : const CircularProgressIndicator(),
                  ),
                ),
              ),
            ),

            // Bottom hint bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
              color: colors.surface.withOpacity(0.4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Esc exit  ·  Alt+R restart',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: colors.textMuted)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
