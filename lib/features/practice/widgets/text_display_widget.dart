import 'package:flutter/material.dart';
import '../../../core/services/keylogger_service.dart';
import '../../../app/theme.dart';

/// Displays the practice text with character-level coloring, an animated
/// blinking caret, shake-on-error, and smooth line-scroll transitions.
class TextDisplayWidget extends StatefulWidget {
  final PracticeSessionState session;
  final bool wrongKey; // true for one frame when an error occurs

  const TextDisplayWidget({
    required this.session,
    this.wrongKey = false,
    super.key,
  });

  @override
  State<TextDisplayWidget> createState() => _TextDisplayWidgetState();
}

class _TextDisplayWidgetState extends State<TextDisplayWidget>
    with TickerProviderStateMixin {
  // ── Caret blink ──────────────────────────────────────────────────────────
  late final AnimationController _caretBlink;
  late final Animation<double> _caretOpacity;

  // ── Caret glow pulse ─────────────────────────────────────────────────────
  late final AnimationController _caretGlow;
  late final Animation<double> _glowAnim;

  // ── Shake on error ────────────────────────────────────────────────────────
  late final AnimationController _shake;
  late final Animation<double> _shakeAnim;

  // ── Correct flash ─────────────────────────────────────────────────────────
  late final AnimationController _flash;
  late final Animation<double> _flashAnim;

  static const _fontSize = 30.0;
  static const _lineHeight = 1.6;
  static const _visibleLines = 3;
  static const _charsPerLine = 45;

  bool _prevWrongKey = false;
  int _prevCursor = 0;

  @override
  void initState() {
    super.initState();

    _caretBlink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
    _caretOpacity = Tween<double>(begin: 0.15, end: 1.0)
        .animate(CurvedAnimation(parent: _caretBlink, curve: Curves.easeInOut));

    _caretGlow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.0, end: 6.0)
        .animate(CurvedAnimation(parent: _caretGlow, curve: Curves.easeInOut));

    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shake, curve: Curves.linear));

    _flash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _flashAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _flash, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(TextDisplayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cursor = widget.session.cursorIndex;

    // Shake on wrong key
    if (widget.wrongKey && !_prevWrongKey) {
      _shake.forward(from: 0);
    }
    _prevWrongKey = widget.wrongKey;

    // Flash on correct keystroke
    if (cursor > _prevCursor && !widget.wrongKey) {
      _flash.forward(from: 0);
      // Reset caret blink to solid right after a keystroke
      _caretBlink.forward(from: 0.9);
    }
    _prevCursor = cursor;
  }

  @override
  void dispose() {
    _caretBlink.dispose();
    _caretGlow.dispose();
    _shake.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final session = widget.session;
    final text = session.text;
    final cursor = session.cursorIndex;
    final blindMode = session.blindMode;

    return LayoutBuilder(builder: (ctx, constraints) {
      final lines = _wrapText(text, _charsPerLine);

      int charCount = 0;
      int cursorLine = 0;
      for (int i = 0; i < lines.length; i++) {
        if (charCount + lines[i].length >= cursor) {
          cursorLine = i;
          break;
        }
        charCount += lines[i].length;
      }

      final startLine =
          (cursorLine - 1).clamp(0, _max(0, lines.length - _visibleLines));
      final visibleLines = lines.sublist(
        startLine,
        (startLine + _visibleLines).clamp(0, lines.length),
      );

      int lineStartChar = 0;
      for (int i = 0; i < startLine; i++) {
        lineStartChar += lines[i].length;
      }

      // Outer shake wrapper
      return AnimatedBuilder(
        animation: _shakeAnim,
        builder: (_, child) => Transform.translate(
          offset: Offset(_shakeAnim.value, 0),
          child: child,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: Column(
            key: ValueKey(startLine),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: visibleLines.asMap().entries.map((entry) {
              final lineIdx = entry.key;
              final line = entry.value;
              final lineStart = lineStartChar;
              lineStartChar += line.length;

              return _buildLine(
                context,
                line: line,
                lineStart: lineStart,
                cursor: cursor,
                session: session,
                colors: colors,
                isCurrentLine: lineIdx == (cursorLine - startLine),
                blindMode: blindMode,
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildLine(
    BuildContext context, {
    required String line,
    required int lineStart,
    required int cursor,
    required PracticeSessionState session,
    required KeyForgeColors colors,
    required bool isCurrentLine,
    required bool blindMode,
  }) {
    final spans = <InlineSpan>[];

    for (int i = 0; i < line.length; i++) {
      final globalIdx = lineStart + i;
      final char = line[i];
      final result = session.results[globalIdx];
      final isCurrent = globalIdx == cursor;

      Color fg;
      Color? bg;
      if (result == null) {
        fg = colors.textMuted;
      } else if (result == true) {
        fg = blindMode ? colors.textMuted : colors.textCorrect;
      } else {
        fg = colors.textWrong;
        bg = colors.textWrong.withValues(alpha: 0.15);
      }

      // Caret: blinking bar with glow, inserted before the current char
      if (isCurrent) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: AnimatedBuilder(
            animation: Listenable.merge([_caretOpacity, _glowAnim]),
            builder: (_, __) => Opacity(
              opacity: _caretOpacity.value,
              child: Container(
                width: 3.0,
                height: _fontSize * 1.1,
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: colors.accent.withValues(alpha: 0.6),
                      blurRadius: _glowAnim.value,
                      spreadRadius: _glowAnim.value * 0.3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
        // Highlight the background of the current character to be typed
        bg = colors.accent.withValues(alpha: 0.15);
      }

      // Correct flash: subtle bright highlight that fades on the just-typed char
      if (globalIdx == cursor - 1 && result == true) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: AnimatedBuilder(
            animation: _flashAnim,
            builder: (_, __) => Container(
              width: 0,
              height: _fontSize * _lineHeight * 0.85,
              decoration: BoxDecoration(
                color: colors.accent.withValues(
                    alpha: _flashAnim.value * 0.25 * (1 - _flash.value)),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ));
      }

      var displayChar = char;
      if (char == '\t') displayChar = '  '; 
      // Show symbol for newline but DON'T include \n character to avoid double spacing in Column
      if (char == '\n') displayChar = '↵';

      spans.add(TextSpan(
        text: displayChar,
        style: TextStyle(
          fontSize: _fontSize,
          height: _lineHeight,
          color: fg,
          backgroundColor: bg,
          fontWeight: result == false ? FontWeight.bold : (isCurrent ? FontWeight.bold : null),
        ),
      ));
    }

    return AnimatedOpacity(
      opacity: isCurrentLine ? 1.0 : 0.4,
      duration: const Duration(milliseconds: 200),
      child: RichText(text: TextSpan(children: spans)),
    );
  }

  List<String> _wrapText(String text, int charsPerLine) {
    final hardLines = text.split('\n');
    final resultLines = <String>[];
    
    for (var line in hardLines) {
      if (line.isEmpty) {
        resultLines.add('\n'); // Keep as marker for empty line
        continue;
      }
      
      if (line.length <= charsPerLine) {
        resultLines.add(line); 
        // Add \n marker if it's not the very last line
        if (line != hardLines.last) {
           // We don't append to string, we just know the next line exists
        }
      } else {
        // Soft wrap long lines
        var current = '';
        final words = line.split(' ');
        for (final word in words) {
          final candidate = current.isEmpty ? word : '$current $word';
          if (candidate.length <= charsPerLine) {
            current = candidate;
          } else {
            if (current.isNotEmpty) resultLines.add('$current ');
            current = word;
          }
        }
        if (current.isNotEmpty) resultLines.add(current);
      }
      
      // Inject \n at the end of each hard line segment
      if (line != hardLines.last) {
        final last = resultLines.last;
        resultLines[resultLines.length - 1] = '$last\n';
      }
    }
    return resultLines;
  }

  int _max(int a, int b) => a > b ? a : b;
}
