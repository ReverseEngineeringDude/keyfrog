import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/models/session.dart';
import '../../core/providers/database_provider.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/weak_key_analyzer.dart';
import '../../core/services/achievement_service.dart';
import '../../core/services/stats_service.dart';
import '../../features/lessons/lessons_screen.dart';
import '../../app/theme.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const ResultsScreen({required this.sessionId, super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen>
    with TickerProviderStateMixin {
  Session? _session;
  WeakKeyAnalysis? _analysis;
  bool _loading = true;
  late FocusNode _focusNode;

  late AnimationController _wpmCountCtrl;
  late Animation<double> _wpmCount;
  late AnimationController _celebrateCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _wpmCountCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _wpmCount = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _wpmCountCtrl, curve: Curves.easeOutCubic));

    _celebrateCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _pulseAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _celebrateCtrl, curve: Curves.linear));

    _focusNode = FocusNode();
    _loadData();

    _wpmCountCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _celebrateCtrl.forward();
      }
    });
  }

  Future<void> _loadData() async {
    await Future.delayed(const Duration(milliseconds: 200));

    final isar = await ref.read(isarProvider.future);
    final session = await isar.sessions.getBySessionId(widget.sessionId);

    if (session == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _session = null;
        });
      }
      return;
    }

    final analyzer = ref.read(weakKeyAnalyzerProvider);
    final analysis = await analyzer.analyseSession(widget.sessionId);

    final statsNotifier = ref.read(userStatsProvider.notifier);
    await statsNotifier.recordSession(session);
    final userStats = ref.read(userStatsProvider).valueOrNull;
    if (userStats != null) {
      await statsNotifier.updateWeakKeys(analysis.top5WeakKeys);
      final statsService = ref.read(statsServiceProvider);
      final xp = statsService.calculateXp(
        sessionCompleted: true,
        wpm: session.adjustedWpm,
        personalBestWpm: userStats.allTimeBestWpm,
        drillCleared: false,
        sevenDayStreak: userStats.currentStreakDays >= 7,
      );
      await statsNotifier.addXp(xp);

      final achieveService = ref.read(achievementServiceProvider);
      final isar2 = await ref.read(isarProvider.future);
      final allSessions = await isar2.sessions.buildQuery<Session>().findAll();
      final codeSessions = allSessions
          .where((s) => s.mode == SessionMode.code)
          .length;
      await achieveService.checkAfterSession(
        session: session,
        stats: userStats,
        keyErrorRates: analysis.keyErrorRates,
        codeSessions: codeSessions,
        todayMinutes: userStats.totalMinutesPractised,
      );
    }

    if (mounted) {
      setState(() {
        _session = session;
        _analysis = analysis;
        _loading = false;
      });
      _wpmCountCtrl.forward();
      // Safely request focus after navigation/build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_focusNode.canRequestFocus) {
          _focusNode.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _wpmCountCtrl.dispose();
    _celebrateCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;

    if (_loading) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Analysing session…',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: colors.textMuted)),
          ]),
        ),
      );
    }

    if (_session == null) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.error_outline, color: colors.error, size: 48),
            const SizedBox(height: 16),
            Text('Session not found',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('BACK HOME'),
            ),
          ]),
        ),
      );
    }

    final session = _session!;
    final analysis = _analysis!;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (ev) {
        if (ev is! KeyDownEvent) return;
        if (ev.logicalKey == LogicalKeyboardKey.enter) context.go('/');
        if (ev.logicalKey == LogicalKeyboardKey.escape) context.go('/');
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: Stack(
          children: [
            // Background glow
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      colors.accent.withValues(alpha: 0.05),
                      colors.background,
                    ],
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    children: [
                      _buildHeader(context, session),
                      const SizedBox(height: 48),
                      _buildGlassCard(
                        context,
                        child: _buildMainStats(context, session),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildGlassCard(
                              context,
                              title: 'WPM OVER TIME',
                              child: _buildWpmChart(context, session),
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            flex: 2,
                            child: _buildGlassCard(
                              context,
                              title: 'ACCURACY & ERRORS',
                              child: _buildSecondaryStats(context, session, analysis),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      if (analysis.top5WeakKeys.isNotEmpty) ...[
                        _buildGlassCard(
                          context,
                          title: 'WEAK KEYS',
                          child: _buildWeakKeys(context, analysis),
                        ),
                        const SizedBox(height: 32),
                      ],
                      _buildActionButtons(context, session),
                    ],
                  ),
                ),
              ),
            ),
            // Celebration Overlay
            if (session.rawWpm >= 40)
              IgnorePointer(
                child: _ConfettiOverlay(controller: _celebrateCtrl),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassCard(BuildContext context,
      {required Widget child, String? title}) {
    final colors = context.kfColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colors.textMuted,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Session session) {
    final colors = context.kfColors;
    return Column(
      children: [
        Text(
          'SESSION COMPLETE',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.accent,
                letterSpacing: 4,
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          session.mode.name.toUpperCase(),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
        ),
      ],
    );
  }

  Widget _buildMainStats(BuildContext context, Session session) {
    final colors = context.kfColors;
    return Center(
      child: AnimatedBuilder(
        animation: Listenable.merge([_wpmCount, _pulseAnim]),
        builder: (context, child) => Transform.scale(
          scale: _pulseAnim.value,
          child: Column(
            children: [
              Text(
                (session.rawWpm.isFinite ? (session.rawWpm * _wpmCount.value) : 0.0).toStringAsFixed(0),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 120,
                      fontWeight: FontWeight.w900,
                      color: colors.textPrimary,
                      height: 1,
                    ),
              ),
              Text(
                'WORDS PER MINUTE',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.textMuted,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w300,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryStats(
      BuildContext context, Session session, WeakKeyAnalysis analysis) {
    final colors = context.kfColors;
    return Column(
      children: [
        _buildStatRow(
          context,
          'Accuracy',
          '${(session.accuracy * 100).toStringAsFixed(1)}%',
          colors.textCorrect,
        ),
        const Divider(height: 32),
        _buildStatRow(
          context,
          'Time',
          '${session.durationSeconds}s',
          colors.textPrimary,
        ),
        const Divider(height: 32),
        _buildStatRow(
          context,
          'Errors',
          '${session.errorCount}',
          colors.textWrong,
        ),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value, Color valueColor) {
    final colors = context.kfColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: colors.textMuted, fontSize: 18)),
        Text(value, style: TextStyle(color: valueColor, fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildWeakKeys(BuildContext context, WeakKeyAnalysis analysis) {
    final colors = context.kfColors;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: analysis.top5WeakKeys.map((key) {
        final rate = analysis.keyErrorRates[key] ?? 0.0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.background.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.textWrong.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(key == ' ' ? 'SPC' : key.toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(width: 8),
              Text('${(rate * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: colors.textWrong, fontSize: 14)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons(BuildContext context, Session session) {
    final isLesson = session.mode == SessionMode.lesson && session.lessonId != null;
    Lesson? nextLesson;

    if (isLesson) {
      final currentIdx = kLessons.indexWhere((l) => l.id == session.lessonId);
      if (currentIdx != -1 && currentIdx < kLessons.length - 1) {
        nextLesson = kLessons[currentIdx + 1];
      }
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        if (nextLesson != null)
          _buildButton(
            context,
            'NEXT LESSON',
            () => context.pushReplacementNamed('practice', extra: {
              'mode': SessionMode.lesson,
              'customText': nextLesson!.practiceText,
              'lessonTitle': nextLesson.title,
              'lessonId': nextLesson.id,
            }),
            color: context.kfColors.success,
          ),
        _buildButton(context, isLesson ? 'RETRY' : 'PLAY AGAIN', () {
          context.pushReplacementNamed('practice', extra: {
            'mode': session.mode,
            'customText': isLesson ? session.textUsed : null,
            'lessonTitle': session.lessonTitle,
            'lessonId': session.lessonId,
          });
        }),
        _buildButton(
          context,
          isLesson ? 'BACK TO LESSONS' : 'MAIN MENU',
          () => context.go(isLesson ? '/lessons' : '/'),
          outline: true,
        ),
      ],
    );
  }

  Widget _buildButton(BuildContext context, String label, VoidCallback onPressed,
      {bool outline = false, Color? color}) {
    final colors = context.kfColors;
    final btnColor = color ?? colors.accent;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: outline ? Colors.transparent : btnColor,
          border: outline ? Border.all(color: colors.textMuted) : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: outline
              ? null
              : [
                  BoxShadow(
                    color: btnColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: outline ? colors.textPrimary : Colors.black,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildWpmChart(BuildContext context, Session session) {
    final colors = context.kfColors;
    if (session.wpmTimeline.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => FlLine(
              color: colors.textMuted.withValues(alpha: 0.1),
              strokeWidth: 1,
            ),
          ),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minY: 0,
          lineBarsData: [
            LineChartBarData(
              spots: session.wpmTimeline
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value))
                  .toList(),
              isCurved: true,
              color: colors.accent,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.accent.withValues(alpha: 0.3),
                    colors.accent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiOverlay extends StatelessWidget {
  final Animation<double> controller;
  const _ConfettiOverlay({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => CustomPaint(
        painter: _ConfettiPainter(progress: controller.value),
        size: Size.infinite,
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  _ConfettiPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    final random = math.Random(42);
    for (int i = 0; i < 100; i++) {
      final angle = random.nextDouble() * math.pi * 2;
      final distance = random.nextDouble() * 400 * progress;
      final x = size.width / 2 + math.cos(angle) * distance;
      final y = size.height / 2 +
          math.sin(angle) * distance +
          (500 * progress * progress); // Gravity

      final paint = Paint()
        ..color = [
          Colors.blue,
          Colors.cyan,
          Colors.indigo,
          Colors.purple
        ][random.nextInt(4)]
            .withValues(alpha: 1.0 - progress)
        ..style = PaintingStyle.fill;

      canvas.drawRect(Rect.fromLTWH(x, y, 6, 6), paint);
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
