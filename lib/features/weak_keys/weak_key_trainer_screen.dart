import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/weak_key_analyzer.dart';
import '../../core/services/drill_engine.dart';
import '../../core/services/keylogger_service.dart';
import '../../core/models/keystroke_event.dart';
import '../../core/providers/app_providers.dart';
import '../../core/widgets/keyboard_heatmap.dart';
import '../../app/theme.dart';

class WeakKeyTrainerScreen extends ConsumerStatefulWidget {
  const WeakKeyTrainerScreen({super.key});

  @override
  ConsumerState<WeakKeyTrainerScreen> createState() =>
      _WeakKeyTrainerScreenState();
}

class _WeakKeyTrainerScreenState extends ConsumerState<WeakKeyTrainerScreen>
    with TickerProviderStateMixin {
  WeakKeyAnalysis? _analysis;
  String _drillText = '';
  bool _loading = true;
  bool _drilling = false;
  bool _drillComplete = false;
  int _progress = 0; // 0–50

  late DrillEngine _drill;
  late KeyloggerService _keylogger;
  PracticeSessionState? _session;
  StreamSubscription<KeystrokeEvent>? _sub;

  late AnimationController _celebrationCtrl;
  late Animation<double> _celebrationAnim;
  late AnimationController _progressRingCtrl;

  @override
  void initState() {
    super.initState();
    _drill = ref.read(drillEngineProvider);
    _keylogger = ref.read(keyloggerServiceProvider);

    _celebrationCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _celebrationAnim = CurvedAnimation(
        parent: _celebrationCtrl, curve: Curves.elasticOut);
    _progressRingCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    final analyzer = ref.read(weakKeyAnalyzerProvider);
    final analysis = await analyzer.analyseAllTime();
    final weakKeys = analysis.top5WeakKeys.isEmpty
        ? ['t', 'h', 'e'] // fallback for new users
        : analysis.top5WeakKeys;

    final drillText = await _drill.generateDrill(weakKeys);
    _drill.beginTracking(weakKeys);

    if (mounted) {
      setState(() {
        _analysis = analysis;
        _drillText = drillText;
        _loading = false;
      });
    }
  }

  Future<void> _regenerateDrill() async {
    final weakKeys = _analysis?.top5WeakKeys ?? ['t', 'h', 'e'];
    final drillText = await _drill.generateDrill(weakKeys);
    _drill.beginTracking(weakKeys);
    setState(() {
      _drillText = drillText;
      _progress = 0;
      _drillComplete = false;
    });
  }

  void _startDrill() {
    if (_drillText.isEmpty) return;
    final s = PracticeSessionState(
      text: _drillText,
      sessionId: 'drill_${DateTime.now().millisecondsSinceEpoch}',
    );
    _session = s;
    _keylogger.startSession(s);
    _sub = _keylogger.events.listen(_onKeystroke);
    setState(() => _drilling = true);
  }

  void _onKeystroke(KeystrokeEvent event) {
    final result = _drill.recordKeystroke(event.expectedKey, event.isCorrect);
    setState(() => _progress = _drill.progressTowardClear);

    if (result != null && !_drillComplete) {
      _keylogger.stopSession();
      _sub?.cancel();
      setState(() {
        _drillComplete = true;
        _drilling = false;
      });
      _celebrationCtrl.forward();

      // Award XP for clearing drill
      ref.read(userStatsProvider.notifier).addXp(20);
    }
  }

  @override
  void dispose() {
    _keylogger.stopSession();
    _sub?.cancel();
    _celebrationCtrl.dispose();
    _progressRingCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;

    if (_loading) {
      return Scaffold(
        backgroundColor: colors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final weakKeys = _analysis?.top5WeakKeys ?? [];
    final errorRates = _analysis?.keyErrorRates ?? {};
    final bigrams = _analysis?.top10Bigrams ?? [];

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (ev) {
        if (ev is! KeyDownEvent) return;
        final ctrl = HardwareKeyboard.instance.isControlPressed;
        if (ctrl && ev.logicalKey == LogicalKeyboardKey.keyN) {
          _regenerateDrill();
        } else if (ev.logicalKey == LogicalKeyboardKey.enter && !_drilling && !_drillComplete) {
          _startDrill();
        } else if (ev.logicalKey == LogicalKeyboardKey.escape) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(children: [
                      Text('Weak Key Trainer',
                          style: Theme.of(context).textTheme.headlineLarge),
                      const Spacer(),
                      _HintChip('Ctrl+N', 'new drill'),
                      const SizedBox(width: 8),
                      _HintChip('Enter', 'start'),
                      const SizedBox(width: 8),
                      _HintChip('Esc', 'back'),
                    ]),
                    const SizedBox(height: 8),
                    if (weakKeys.isNotEmpty)
                      Wrap(spacing: 8, children: weakKeys.map((k) =>
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: colors.error.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: colors.error.withOpacity(0.3)),
                          ),
                          child: Text(k == ' ' ? 'Space' : k.toUpperCase(),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: colors.error)),
                        )).toList()),

                    const SizedBox(height: 24),

                    // Heatmap
                    Text('Heatmap',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colors.textMuted)),
                    const SizedBox(height: 12),
                    KeyboardHeatmap(errorRates: errorRates),
                    const SizedBox(height: 28),

                    // Bigram confusion table
                    if (bigrams.isNotEmpty) ...[
                      Text('Top bigram confusions',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.textMuted)),
                      const SizedBox(height: 10),
                      _BigramTable(bigrams: bigrams),
                      const SizedBox(height: 28),
                    ],

                    // Drill section
                    Row(children: [
                      Text('Drill',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.textMuted)),
                      const Spacer(),
                      // Progress ring
                      _ProgressRing(
                          progress: _progress,
                          total: 50,
                          color: _drillComplete ? colors.success : colors.accent),
                      const SizedBox(width: 12),
                      Text('$_progress / 50 clean',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.textMuted)),
                    ]),
                    const SizedBox(height: 12),

                    // Celebration or drill text
                    if (_drillComplete)
                      ScaleTransition(
                        scale: _celebrationAnim,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              colors.success.withOpacity(0.15),
                              colors.accent.withOpacity(0.1),
                            ]),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.success.withOpacity(0.4)),
                          ),
                          child: Column(children: [
                            const Text('🎉', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 8),
                            Text('Drill cleared!',
                                style: Theme.of(context).textTheme.headlineMedium
                                    ?.copyWith(color: colors.success)),
                            const SizedBox(height: 4),
                            Text('+20 XP awarded',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.success.withOpacity(0.7))),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: _regenerateDrill,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: colors.success.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('New drill (Ctrl+N)',
                                    style: Theme.of(context).textTheme.labelMedium
                                        ?.copyWith(color: colors.success)),
                              ),
                            ),
                          ]),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _drilling
                                  ? colors.accent.withOpacity(0.4)
                                  : colors.accent.withOpacity(0.1)),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            _drillText,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                    color: _drilling ? colors.textPrimary : colors.textMuted,
                                    height: 1.8),
                          ),
                          if (!_drilling)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text('Press Enter to start this drill',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: colors.textMuted)),
                            ),
                        ]),
                      ),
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

class _BigramTable extends StatelessWidget {
  final List<BigramEntry> bigrams;
  const _BigramTable({required this.bigrams});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: bigrams.map((b) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.error.withOpacity(0.25)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(b.bigram.toUpperCase(),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.error, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text('×${b.count}',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: colors.textMuted)),
        ]),
      )).toList(),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final int progress;
  final int total;
  final Color color;
  const _ProgressRing({required this.progress, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: CircularProgressIndicator(
        value: progress / total,
        backgroundColor: color.withOpacity(0.15),
        valueColor: AlwaysStoppedAnimation<Color>(color),
        strokeWidth: 4,
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  final String key2;
  final String label;
  const _HintChip(this.key2, this.label);

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: colors.accent.withOpacity(0.12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(key2,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.accent)),
      ),
      const SizedBox(width: 4),
      Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.textMuted)),
    ]);
  }
}
