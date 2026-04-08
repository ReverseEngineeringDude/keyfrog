import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/keystroke_event.dart';
import '../providers/database_provider.dart';
import '../providers/app_providers.dart';

// ---------------------------------------------------------------------------
// Practice session state shared between keylogger and practice screen
// ---------------------------------------------------------------------------

class PracticeSessionState {
  /// The full text of the current session
  final String text;

  /// Current cursor position (char index)
  int cursorIndex;

  /// Map from char index → result (null = not typed yet, true = correct, false = wrong)
  final Map<int, bool> results;

  /// The actual char typed at error positions
  final Map<int, String> wrongChars;

  final DateTime startTime;
  DateTime? previousKeystrokeTime;
  String sessionId;
  bool isPaused;
  bool isFinished;
  bool blindMode;

  PracticeSessionState({
    required this.text,
    required this.sessionId,
    this.blindMode = false,
  })  : cursorIndex = 0,
        results = {},
        wrongChars = {},
        startTime = DateTime.now(),
        isPaused = false,
        isFinished = false;
}

// ---------------------------------------------------------------------------
// KeyloggerService — raw key capture + stream of events
// ---------------------------------------------------------------------------

final keyloggerServiceProvider =
    Provider<KeyloggerService>((ref) => KeyloggerService(ref));

class KeyloggerService {
  KeyloggerService(this._ref);

  final Ref _ref;
  PracticeSessionState? _session;
  final _controller = StreamController<KeystrokeEvent>.broadcast();

  Stream<KeystrokeEvent> get events => _controller.stream;

  bool _active = false;

  void startSession(PracticeSessionState session) {
    _session = session;
    if (!_active) {
      HardwareKeyboard.instance.addHandler(_handleKey);
      _active = true;
    }
  }

  void pauseSession() => _session?.isPaused = true;
  void resumeSession() => _session?.isPaused = false;

  void stopSession() {
    _session?.isFinished = true;
    HardwareKeyboard.instance.removeHandler(_handleKey);
    _active = false;
    _session = null;
  }

  bool _handleKey(KeyEvent event) {
    final s = _session;
    if (s == null || s.isFinished || s.isPaused) return false;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;

    final logicalKey = event.logicalKey;

    // Pass Escape through to navigation; everything else (including Space) is typed.
    if (logicalKey == LogicalKeyboardKey.escape) return false;

    // ── Backspace: erase previous char, move cursor back ──────────────────
    if (logicalKey == LogicalKeyboardKey.backspace) {
      if (s.cursorIndex > 0) {
        s.cursorIndex--;
        s.results.remove(s.cursorIndex);
        s.wrongChars.remove(s.cursorIndex);
        s.isFinished = false;
        _controller.add(KeystrokeEvent()
          ..sessionId = s.sessionId
          ..timestamp = DateTime.now()
          ..expectedKey = '\b'
          ..actualKey = '\b'
          ..isCorrect = true
          ..reactionTimeMs = 0
          ..isCapital = false
          ..requiresShift = false);
      }
      return true;
    }

    // -- Tab and Enter: special handling for Code Mode --
    String? char;
    if (logicalKey == LogicalKeyboardKey.tab) {
      char = '\t';
    } else if (logicalKey == LogicalKeyboardKey.enter || 
               logicalKey == LogicalKeyboardKey.numpadEnter) {
      char = '\n';
    } else {
      char = event.character;
    }

    if (char == null || char.isEmpty) return false;

    if (s.cursorIndex >= s.text.length) {
      s.isFinished = true;
      return true;
    }

    final expected = s.text[s.cursorIndex];
    final isCorrect = char == expected;
    final now = DateTime.now();
    final reactionMs = s.previousKeystrokeTime != null
        ? now.difference(s.previousKeystrokeTime!).inMilliseconds
        : 0;

    s.results[s.cursorIndex] = isCorrect;
    if (!isCorrect) s.wrongChars[s.cursorIndex] = char;
    s.cursorIndex++;
    s.previousKeystrokeTime = now;

    final keystroke = KeystrokeEvent()
      ..sessionId = s.sessionId
      ..timestamp = now
      ..expectedKey = expected
      ..actualKey = char
      ..isCorrect = isCorrect
      ..reactionTimeMs = reactionMs
      ..isCapital = expected == expected.toUpperCase() && expected != expected.toLowerCase()
      ..requiresShift = _requiresShift(expected);

    // Persist to Isar asynchronously
    _persist(keystroke);

    _controller.add(keystroke);

    if (s.cursorIndex >= s.text.length) {
      s.isFinished = true;
    }

    return true;
  }

  Future<void> _persist(KeystrokeEvent event) async {
    final isar = _ref.read(isarSyncProvider);
    if (isar == null) return;
    await isar.writeTxn(() => isar.keystrokeEvents.put(event));
  }

  bool _requiresShift(String char) {
    const shiftChars =
        r'~!@#$%^&*()_+{}|:"<>?ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    return shiftChars.contains(char);
  }

  void dispose() {
    if (_active) {
      HardwareKeyboard.instance.removeHandler(_handleKey);
      _active = false;
    }
    _controller.close();
  }
}
