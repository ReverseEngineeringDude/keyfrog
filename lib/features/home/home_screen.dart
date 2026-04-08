import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/session.dart';
import '../../core/providers/app_providers.dart';
import '../../app/theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _launch(SessionMode mode) {
    context.pushNamed('practice', extra: {'mode': mode});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final stats = ref.watch(userStatsProvider);

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        final map = {
          LogicalKeyboardKey.digit1: SessionMode.wordBurst,
          LogicalKeyboardKey.digit2: SessionMode.timed,
          LogicalKeyboardKey.digit3: SessionMode.quote,
          LogicalKeyboardKey.digit4: SessionMode.code,
          LogicalKeyboardKey.digit5: SessionMode.custom,
          LogicalKeyboardKey.digit6: SessionMode.lesson,
          LogicalKeyboardKey.digit7: SessionMode.game,
        };
        final mode = map[event.logicalKey];
        if (mode != null) {
          if (mode == SessionMode.lesson) {
            context.pushNamed('lessons');
          } else {
            _launch(mode);
          }
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                          // ---- Logo / title ----
                          _buildLogo(colors),
                          const SizedBox(height: 8),
                          Text(
                            'forge your keystrokes. master your keys.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textMuted),
                          ),
                          const SizedBox(height: 48),
  
                          // ---- Stats row ----
                          stats.when(
                            data: (s) => _StatsRow(
                              wpm: s.allTimeBestWpm,
                              streak: s.currentStreakDays,
                              level: s.level.name,
                            ),
                            loading: () => const _StatsRow(wpm: 0, streak: 0, level: 'beginner'),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 48),
  
                          // ---- Mode buttons grid ----
                          _ModeGrid(onLaunch: _launch),
                          const SizedBox(height: 48),
  
                          // ---- Quick nav ----
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _NavChip(label: 'Dashboard', icon: Icons.bar_chart_rounded,
                                  onTap: () => context.pushNamed('dashboard')),
                              const SizedBox(width: 12),
                              _NavChip(label: 'Lessons', icon: Icons.school_rounded,
                                  onTap: () => context.pushNamed('lessons')),
                              const SizedBox(width: 12),
                              _NavChip(label: 'Weak Keys', icon: Icons.keyboard_alt_rounded,
                                  onTap: () => context.pushNamed('weak-keys')),
                              const SizedBox(width: 12),
                              _NavChip(label: 'Settings', icon: Icons.settings_rounded,
                                  onTap: () => context.pushNamed('settings')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // ---- Shortcut hint bar ----
              _ShortcutBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(KeyForgeColors colors) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          colors: [colors.accent, colors.success],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(bounds),
        child: Text(
          'KeyForge',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                letterSpacing: -2,
              ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final double wpm;
  final int streak;
  final String level;

  const _StatsRow({required this.wpm, required this.streak, required this.level});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatBubble(label: 'Best WPM', value: wpm.toStringAsFixed(0)),
        const SizedBox(width: 24),
        _StatBubble(label: 'Streak', value: '${streak}d'),
        const SizedBox(width: 24),
        _StatBubble(label: 'Level', value: level[0].toUpperCase() + level.substring(1)),
      ],
    );
  }
}

class _StatBubble extends StatelessWidget {
  final String label;
  final String value;
  const _StatBubble({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.accent.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: colors.accent, fontSize: 28)),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: colors.textMuted)),
        ],
      ),
    );
  }
}

class _ModeGrid extends StatelessWidget {
  final void Function(SessionMode) onLaunch;
  const _ModeGrid({required this.onLaunch});

  static const _modes = [
    _ModeInfo('1', 'Word Burst', '25 random words', Icons.flash_on_rounded, SessionMode.wordBurst),
    _ModeInfo('2', 'Timed', '60 second sprint', Icons.timer_rounded, SessionMode.timed),
    _ModeInfo('3', 'Quote', 'Type a famous quote', Icons.format_quote_rounded, SessionMode.quote),
    _ModeInfo('4', 'Code', 'Real code snippets', Icons.code_rounded, SessionMode.code),
    _ModeInfo('5', 'Custom', 'Your own text', Icons.edit_note_rounded, SessionMode.custom),
    _ModeInfo('6', 'Lessons', 'Structured training', Icons.school_rounded, SessionMode.lesson),
    _ModeInfo('7', 'Game Mode', 'Type to defend!', Icons.videogame_asset_rounded, SessionMode.game),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: _modes
          .map((m) => _ModeCard(info: m, onTap: () => onLaunch(m.mode)))
          .toList(),
    );
  }
}

class _ModeInfo {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final SessionMode mode;
  const _ModeInfo(this.key, this.title, this.subtitle, this.icon, this.mode);
}

class _ModeCard extends StatefulWidget {
  final _ModeInfo info;
  final VoidCallback onTap;
  const _ModeCard({required this.info, required this.onTap});

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> with SingleTickerProviderStateMixin {
  late final AnimationController _hoverCtrl;
  late final Animation<double> _hoverAnim;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _hoverCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 200));
    _hoverAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _hoverCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _hoverCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        _hoverCtrl.forward();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        _hoverCtrl.reverse();
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _hoverAnim,
          builder: (_, __) => Container(
            width: 240,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Color.lerp(colors.surface, colors.accent.withOpacity(0.12), _hoverAnim.value),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Color.lerp(colors.accent.withOpacity(0.15),
                    colors.accent.withOpacity(0.6), _hoverAnim.value)!,
                width: 1.5,
              ),
              boxShadow: _hovered
                  ? [BoxShadow(color: colors.accent.withOpacity(0.1), blurRadius: 20)]
                  : [],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(widget.info.icon, color: colors.accent, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(widget.info.title,
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(widget.info.key,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.accent, fontWeight: FontWeight.bold)),
                        ),
                      ]),
                      const SizedBox(height: 2),
                      Text(widget.info.subtitle,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _NavChip({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.accent.withOpacity(0.2)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: colors.textMuted),
          const SizedBox(width: 6),
          Text(label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.textMuted)),
        ]),
      ),
    );
  }
}

class _ShortcutBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final hints = ['1–7 launch', 'Tab navigate', 'Enter select', 'Esc back', 'F1 shortcuts', 'Alt+T theme'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
      decoration: BoxDecoration(
        color: colors.surface.withOpacity(0.6),
        border: Border(top: BorderSide(color: colors.accent.withOpacity(0.08))),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        children: hints.map((h) => Text(h,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.textMuted))).toList(),
      ),
    );
  }
}
