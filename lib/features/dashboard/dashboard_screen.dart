import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/database_provider.dart';
import '../../core/models/session.dart';
import '../../core/services/weak_key_analyzer.dart';
import '../../core/widgets/keyboard_heatmap.dart';
import '../../core/services/achievement_service.dart';
import '../../app/theme.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  List<Session> _sessions = [];
  WeakKeyAnalysis? _analysis;
  bool _loading = true;
  int _chartRange = 7; // 7, 30, or 0 = all

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final isar = await ref.read(isarProvider.future);
    final sessions = await isar.sessions.buildQuery<Session>().findAll();
    sessions.sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final analyzer = ref.read(weakKeyAnalyzerProvider);
    final analysis = await analyzer.analyseAllTime();
    if (mounted) {
      setState(() {
        _sessions = sessions;
        _analysis = analysis;
        _loading = false;
      });
    }
  }

  List<Session> get _filteredSessions {
    if (_chartRange == 0) return _sessions;
    final cutoff = DateTime.now().subtract(Duration(days: _chartRange));
    return _sessions.where((s) => s.startedAt.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final stats = ref.watch(userStatsProvider);

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (ev) {
        if (ev is! KeyDownEvent) return;
        if (ev.logicalKey == LogicalKeyboardKey.escape) context.pop();
        if (ev.logicalKey == LogicalKeyboardKey.arrowLeft && _chartRange != 0) {
          setState(() => _chartRange = _chartRange == 7 ? 30 : 0);
        }
        if (ev.logicalKey == LogicalKeyboardKey.arrowRight && _chartRange != 7) {
          setState(() => _chartRange = _chartRange == 0 ? 30 : 7);
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(children: [
                            Text('Dashboard',
                                style: Theme.of(context).textTheme.headlineLarge),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => context.pop(),
                              color: colors.textMuted,
                            ),
                          ]),
                          const SizedBox(height: 24),

                          // Stats row
                          stats.when(
                            data: (s) => _StatsOverview(stats: s),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 28),

                          // Chart range toggle
                          Row(children: [
                            Text('WPM Trend',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: colors.textMuted)),
                            const Spacer(),
                            _RangeToggle(
                                selected: _chartRange,
                                onChanged: (v) => setState(() => _chartRange = v)),
                          ]),
                          const SizedBox(height: 12),

                          // WPM trend chart
                          if (_filteredSessions.isNotEmpty)
                            _TrendChart(sessions: _filteredSessions),
                          const SizedBox(height: 28),

                          // Streak calendar
                          stats.when(
                            data: (s) => _StreakSection(stats: s, sessions: _sessions),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 28),

                          // Achievements
                          stats.when(
                            data: (s) => _AchievementsShelf(unlocked: s.unlockedAchievements),
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                          const SizedBox(height: 28),

                          // Global heatmap
                          if (_analysis != null) ...[
                            Text('All-time key heatmap',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: colors.textMuted)),
                            const SizedBox(height: 12),
                            KeyboardHeatmap(errorRates: _analysis!.keyErrorRates),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _StatsOverview extends StatelessWidget {
  final dynamic stats;
  const _StatsOverview({required this.stats});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final items = [
      ('Best WPM', stats.allTimeBestWpm.toStringAsFixed(0), Icons.flash_on_rounded),
      ('Sessions', '${stats.totalSessions}', Icons.keyboard_alt_rounded),
      ('Streak', '${stats.currentStreakDays}d', Icons.local_fire_department_rounded),
      ('XP', '${stats.xpPoints}', Icons.star_rounded),
      ('Level', '${stats.level.name[0].toUpperCase()}${stats.level.name.substring(1)}',
          Icons.grade_rounded),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items.map((item) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.accent.withOpacity(0.12)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(item.$3, color: colors.accent, size: 18),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.$1,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textMuted)),
            Text(item.$2,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: colors.textPrimary)),
          ]),
        ]),
      )).toList(),
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List<Session> sessions;
  const _TrendChart({required this.sessions});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final spots = sessions.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), e.value.adjustedWpm)).toList();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LineChart(LineChartData(
        gridData: FlGridData(
          drawHorizontalLine: true,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: colors.accent.withOpacity(0.06), strokeWidth: 1),
          drawVerticalLine: false,
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            getTitlesWidget: (v, _) => Text('${v.toInt()}',
                style: TextStyle(color: colors.textMuted, fontSize: 10)),
          )),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: colors.accent,
            barWidth: 2.5,
            dotData: FlDotData(
              show: spots.length < 30,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 3,
                color: colors.accent,
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: colors.accent.withOpacity(0.07),
            ),
          ),
        ],
      )),
    );
  }
}

class _RangeToggle extends StatelessWidget {
  final int selected;
  final void Function(int) onChanged;
  const _RangeToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (final (v, label) in [(7, '7d'), (30, '30d'), (0, 'All')])
        GestureDetector(
          onTap: () => onChanged(v),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              color: selected == v ? colors.accent : colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: selected == v ? colors.accent : colors.accent.withOpacity(0.2)),
            ),
            child: Text(label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected == v ? Colors.white : colors.textMuted,
                    )),
          ),
        ),
    ]);
  }
}

class _StreakSection extends StatelessWidget {
  final dynamic stats;
  final List<Session> sessions;
  const _StreakSection({required this.stats, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final now = DateTime.now();
    final sessionDays = sessions
        .map((s) => DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day))
        .toSet();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('Streak',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.textMuted)),
        const SizedBox(width: 12),
        Icon(Icons.local_fire_department_rounded,
            color: colors.accent, size: 18),
        const SizedBox(width: 4),
        Text('${stats.currentStreakDays} days',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.accent)),
      ]),
      const SizedBox(height: 10),
      Wrap(
        spacing: 4,
        runSpacing: 4,
        children: List.generate(30, (i) {
          final day = now.subtract(Duration(days: 29 - i));
          final dayOnly = DateTime(day.year, day.month, day.day);
          final active = sessionDays.contains(dayOnly);
          return Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: active ? colors.accent : colors.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: active ? colors.accent : colors.accent.withOpacity(0.1),
                width: 0.5,
              ),
            ),
          );
        }),
      ),
    ]);
  }
}

class _AchievementsShelf extends StatelessWidget {
  final List<String> unlocked;
  const _AchievementsShelf({required this.unlocked});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Achievements',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: colors.textMuted)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: kAllAchievements.map((a) {
          final isUnlocked = unlocked.contains(a.id);
          return Container(
            width: 130,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUnlocked ? colors.accent.withOpacity(0.12) : colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isUnlocked ? colors.accent.withOpacity(0.3) : colors.accent.withOpacity(0.08),
              ),
            ),
            child: Column(children: [
              Text(a.emoji, style: TextStyle(fontSize: 24, color: isUnlocked ? null : const Color(0x44FFFFFF))),
              const SizedBox(height: 4),
              Text(a.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isUnlocked ? colors.textPrimary : colors.textMuted.withOpacity(0.4),
                        fontWeight: FontWeight.w600,
                      )),
              const SizedBox(height: 2),
              Text(a.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.textMuted.withOpacity(isUnlocked ? 0.7 : 0.3),
                        fontSize: 9,
                      )),
            ]),
          );
        }).toList(),
      ),
    ]);
  }
}
