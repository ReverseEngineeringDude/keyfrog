import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/session.dart';

// ---------------------------------------------------------------------------
// Keyboard Navigation Service
// ---------------------------------------------------------------------------

final keyboardNavigationServiceProvider =
    Provider<KeyboardNavigationService>(
        (ref) => KeyboardNavigationService(ref));

class KeyboardNavigationService {
  KeyboardNavigationService(this._ref);

  final Ref _ref;
  bool _isInPracticeSession = false;
  BuildContext? _context;

  void attach(BuildContext context) {
    _context = context;
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  void detach() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    _context = null;
  }

  void enterPracticeSession() => _isInPracticeSession = true;
  void exitPracticeSession() => _isInPracticeSession = false;

  bool _handleGlobalKey(KeyEvent event) {
    // Intercept only KeyDown events; let repeats pass for held keys
    if (event is! KeyDownEvent) return false;

    // When in practice session, let the keylogger handle everything
    if (_isInPracticeSession) return false;

    final ctx = _context;
    if (ctx == null || !ctx.mounted) return false;

    final key = event.logicalKey;
    final ctrl = HardwareKeyboard.instance.isControlPressed;

    // ---- Global shortcuts (work anywhere outside practice) ----

    // Ctrl+T → toggle theme
    if (ctrl && key == LogicalKeyboardKey.keyT) {
      _ref.read(settingsProvider.notifier).toggleTheme();
      return true;
    }

    // Ctrl+B → toggle blind mode (only affects practice sessions) — passthrough
    if (ctrl && key == LogicalKeyboardKey.keyB) {
      _ref.read(settingsProvider.notifier).toggleBlindMode();
      return true;
    }

    // F1 → show keybindings overlay (handled at screen level via a stream)
    if (key == LogicalKeyboardKey.f1) {
      _showKeybindingsOverlay(ctx);
      return true;
    }

    // Esc → pop current route
    if (key == LogicalKeyboardKey.escape) {
      if (ctx.canPop()) ctx.pop();
      return true;
    }

    // Mode shortcuts: 1–6 (only from home / when not in a text input)
    final modeMap = {
      LogicalKeyboardKey.digit1: SessionMode.wordBurst,
      LogicalKeyboardKey.digit2: SessionMode.timed,
      LogicalKeyboardKey.digit3: SessionMode.quote,
      LogicalKeyboardKey.digit4: SessionMode.code,
      LogicalKeyboardKey.digit5: SessionMode.custom,
      LogicalKeyboardKey.digit6: SessionMode.lesson,
    };
    if (modeMap.containsKey(key)) {
      final mode = modeMap[key]!;
      ctx.pushNamed('practice', extra: {'mode': mode});
      return true;
    }

    // Ctrl+D → open weak key drill
    if (ctrl && key == LogicalKeyboardKey.keyD) {
      ctx.pushNamed('weak-keys');
      return true;
    }

    return false;
  }

  void _showKeybindingsOverlay(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (_) => const _KeybindingsOverlay(),
    );
  }
}

class _KeybindingsOverlay extends StatelessWidget {
  const _KeybindingsOverlay();

  @override
  Widget build(BuildContext context) {
    final bindings = [
      ('1–6', 'Launch mode from home'),
      ('Space', 'Pause / resume'),
      ('Esc', 'Exit / back'),
      ('Ctrl+R', 'Restart session'),
      ('Ctrl+N', 'New drill'),
      ('Ctrl+D', 'Open weak key drill'),
      ('Ctrl+T', 'Toggle dark/light theme'),
      ('Ctrl+B', 'Toggle blind mode'),
      ('Tab', 'Next focusable element'),
      ('Shift+Tab', 'Previous focusable element'),
      ('Enter', 'Activate focused element'),
      ('↑↓', 'Navigate lists'),
      ('F1', 'Show this overlay'),
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Keyboard Shortcuts',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20),
            ...bindings.map((b) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.4),
                        ),
                      ),
                      child: Text(b.$1,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(b.$2,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.7))),
                    ),
                  ]),
                )),
            const SizedBox(height: 20),
            Text('Press Esc to close',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.4))),
          ],
        ),
      ),
    );
  }
}
