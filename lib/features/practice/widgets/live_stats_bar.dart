import 'package:flutter/material.dart';
import '../../../core/models/session.dart';
import '../../../app/theme.dart';

class LiveStatsBar extends StatefulWidget {
  final double wpm;
  final double accuracy;
  final int elapsedSeconds;
  final SessionMode mode;
  final bool isPaused;
  final String? lessonTitle;

  const LiveStatsBar({
    required this.wpm,
    required this.accuracy,
    required this.elapsedSeconds,
    required this.mode,
    required this.isPaused,
    this.lessonTitle,
    super.key,
  });

  @override
  State<LiveStatsBar> createState() => _LiveStatsBarState();
}

class _LiveStatsBarState extends State<LiveStatsBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseScale;
  String _lastWpm = '0';

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.14, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(LiveStatsBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newWpm = widget.wpm.toStringAsFixed(0);
    if (newWpm != _lastWpm && widget.wpm > 0) {
      _lastWpm = newWpm;
      _pulseCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final mins = widget.elapsedSeconds ~/ 60;
    final secs = widget.elapsedSeconds % 60;
    final timeLabel = widget.mode == SessionMode.timed
        ? '${(60 - widget.elapsedSeconds).clamp(0, 60)}s left'
        : '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    // Accuracy color
    final accColor = widget.accuracy >= 0.98
        ? colors.success
        : widget.accuracy >= 0.90
            ? colors.accent
            : colors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        border:
            Border(bottom: BorderSide(color: colors.accent.withValues(alpha: 0.1))),
      ),
      child: Row(children: [
        // ── Animated WPM ───────────────────────────────────────────────────
        AnimatedBuilder(
          animation: _pulseScale,
          builder: (_, child) => Transform.scale(
            scale: _pulseScale.value,
            alignment: Alignment.centerLeft,
            child: child,
          ),
          child: _Stat(
            label: 'WPM',
            value: widget.wpm.toStringAsFixed(0),
            accent: colors.accent,
          ),
        ),
        const SizedBox(width: 32),

        // ── Accuracy with animated color transition ─────────────────────────
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 400),
          style: TextStyle(color: accColor),
          child: _Stat(
            label: 'ACC',
            value: '${(widget.accuracy * 100).toStringAsFixed(1)}%',
            accent: accColor,
          ),
        ),
        const SizedBox(width: 32),

        // ── Time ───────────────────────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.3),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: _Stat(
            key: ValueKey(timeLabel),
            label: 'TIME',
            value: timeLabel,
            accent: colors.textMuted,
          ),
        ),

        const Spacer(),

        // ── Mode badge or Lesson Title ─────────────────────────────────────
        Container(
          margin: const EdgeInsets.only(left: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.textMuted.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            (widget.lessonTitle ?? widget.mode.name).toUpperCase(),
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: colors.textMuted, letterSpacing: 1),
          ),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _Stat(
      {required this.label, required this.value, required this.accent, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: accent, fontSize: 40),
            ),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: accent.withValues(alpha: 0.6), fontSize: 10)),
        ]);
  }
}
