import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Full QWERTY keyboard heatmap painted with CustomPainter.
/// Colors each key from green → yellow → red based on its error rate.
class KeyboardHeatmap extends StatefulWidget {
  final Map<String, double> errorRates;

  const KeyboardHeatmap({required this.errorRates, super.key});

  @override
  State<KeyboardHeatmap> createState() => _KeyboardHeatmapState();
}

class _KeyboardHeatmapState extends State<KeyboardHeatmap>
    with SingleTickerProviderStateMixin {
  String? _hoveredKey;
  AnimationController? _pulseCtrl;

  // Keys with > 10% error get pulsing outline
  late AnimationController _outlineCtrl;
  late Animation<double> _outlineAnim;

  @override
  void initState() {
    super.initState();
    _outlineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _outlineAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _outlineCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _outlineCtrl.dispose();
    super.dispose();
  }

  static const _rows = [
    ['`', '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '='],
    ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\\'],
    ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', "'"],
    ['z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/'],
  ];

  static const _rowOffsets = [0.0, 0.5, 0.75, 1.0];

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Key rows
        ..._rows.asMap().entries.map((rowEntry) {
          final rowIdx = rowEntry.key;
          final row = rowEntry.value;
          return Padding(
            padding: EdgeInsets.only(
              bottom: 4,
              left: _rowOffsets[rowIdx] * 20,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: row.map((key) => _HeatKey(
                    keyChar: key,
                    errorRate: widget.errorRates[key] ?? 0.0,
                    isHovered: _hoveredKey == key,
                    isHighError: (widget.errorRates[key] ?? 0.0) > 0.1,
                    pulseAnim: _outlineAnim,
                    onHover: (k) => setState(() => _hoveredKey = k),
                  )).toList(),
            ),
          );
        }),

        // Spacebar
        Padding(
          padding: const EdgeInsets.only(left: 80),
          child: _SpaceKey(
            errorRate: widget.errorRates[' '] ?? 0.0,
            isHighError: (widget.errorRates[' '] ?? 0.0) > 0.1,
            pulseAnim: _outlineAnim,
          ),
        ),

        // Tooltip for hovered key
        if (_hoveredKey != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _KeyTooltip(
              keyChar: _hoveredKey!,
              errorRate: widget.errorRates[_hoveredKey] ?? 0.0,
            ),
          ),
      ],
    );
  }
}

class _HeatKey extends StatelessWidget {
  final String keyChar;
  final double errorRate;
  final bool isHovered;
  final bool isHighError;
  final Animation<double> pulseAnim;
  final void Function(String?) onHover;

  const _HeatKey({
    required this.keyChar,
    required this.errorRate,
    required this.isHovered,
    required this.isHighError,
    required this.pulseAnim,
    required this.onHover,
  });

  Color _heatColor() {
    if (errorRate < 0.01) return Colors.transparent;
    if (errorRate >= 1.0) return const Color(0xFFE24B4A);
    // green → yellow → red gradient
    final t = (errorRate / 0.20).clamp(0.0, 1.0);
    if (t < 0.5) {
      return Color.lerp(const Color(0xFF00C896), const Color(0xFFFFD166), t * 2)!;
    } else {
      return Color.lerp(const Color(0xFFFFD166), const Color(0xFFE24B4A), (t - 0.5) * 2)!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final fillColor = _heatColor();
    final hasFill = errorRate >= 0.01;

    return MouseRegion(
      onEnter: (_) => onHover(keyChar),
      onExit: (_) => onHover(null),
      child: AnimatedBuilder(
        animation: pulseAnim,
        builder: (_, __) => Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: hasFill ? fillColor.withOpacity(0.25) : colors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isHighError
                  ? const Color(0xFFE24B4A).withOpacity(pulseAnim.value)
                  : hasFill
                      ? fillColor.withOpacity(0.5)
                      : colors.accent.withOpacity(0.12),
              width: isHighError ? 2 : 1,
            ),
            boxShadow: isHovered
                ? [BoxShadow(color: colors.accent.withOpacity(0.2), blurRadius: 8)]
                : [],
          ),
          child: Center(
            child: Text(
              keyChar.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: hasFill
                    ? fillColor.withOpacity(0.9)
                    : colors.textMuted.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpaceKey extends StatelessWidget {
  final double errorRate;
  final bool isHighError;
  final Animation<double> pulseAnim;

  const _SpaceKey(
      {required this.errorRate,
      required this.isHighError,
      required this.pulseAnim});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return AnimatedBuilder(
      animation: pulseAnim,
      builder: (_, __) => Container(
        width: 280,
        height: 36,
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isHighError
                ? const Color(0xFFE24B4A).withOpacity(pulseAnim.value)
                : colors.accent.withOpacity(0.12),
            width: isHighError ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text('SPACE',
              style: TextStyle(
                  fontSize: 10,
                  color: colors.textMuted.withOpacity(0.4),
                  letterSpacing: 1.5)),
        ),
      ),
    );
  }
}

class _KeyTooltip extends StatelessWidget {
  final String keyChar;
  final double errorRate;
  const _KeyTooltip({required this.keyChar, required this.errorRate});

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.accent.withOpacity(0.2)),
      ),
      child: Text(
        '${keyChar.toUpperCase()} key · ${(errorRate * 100).toStringAsFixed(1)}% error rate',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: colors.textMuted),
      ),
    );
  }
}
