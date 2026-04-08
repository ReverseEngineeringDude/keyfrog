import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ---------------------------------------------------------------------------
// Drill completion event
// ---------------------------------------------------------------------------

class DrillComplete {
  final List<String> clearedKeys;
  final int totalKeystrokes;
  final double finalErrorRate;

  const DrillComplete({
    required this.clearedKeys,
    required this.totalKeystrokes,
    required this.finalErrorRate,
  });
}

// ---------------------------------------------------------------------------
// DrillEngine provider + service
// ---------------------------------------------------------------------------

final drillEngineProvider =
    Provider<DrillEngine>((ref) => DrillEngine(ref));

class DrillEngine {
  DrillEngine(this._ref);

  final Ref _ref;
  final _rng = Random();

  List<String>? _words;

  /// Load words from assets if not already loaded.
  Future<List<String>> _loadWords() async {
    if (_words != null) return _words!;
    try {
      final raw = await rootBundle.loadString('data/word_lists/top1000.json');
      _words = List<String>.from(jsonDecode(raw) as List);
    } catch (_) {
      // Fallback minimal word list
      _words = [
        'the', 'and', 'that', 'have', 'for', 'not', 'with', 'you', 'this',
        'but', 'his', 'from', 'they', 'say', 'her', 'she', 'will', 'one',
        'all', 'would', 'there', 'their', 'what', 'out', 'about', 'who',
        'get', 'which', 'when', 'make', 'can', 'like', 'time', 'just',
        'him', 'know', 'take', 'people', 'into', 'year', 'your', 'good',
        'some', 'could', 'them', 'see', 'other', 'than', 'then', 'now',
        'look', 'only', 'come', 'its', 'over', 'think', 'also', 'back',
      ];
    }
    return _words!;
  }

  /// Generate a 60–80 word drill sentence seeded with [weakKeys].
  Future<String> generateDrill(List<String> weakKeys) async {
    final words = await _loadWords();
    assert(weakKeys.isNotEmpty, 'DrillEngine requires at least one weak key');

    // Partition words: seeded (contains weak key) vs normal
    final seeded = <String>[];
    final normal = <String>[];
    for (final w in words) {
      if (weakKeys.any((k) => w.contains(k))) {
        seeded.add(w);
      } else {
        normal.add(w);
      }
    }

    final targetLength = 60 + _rng.nextInt(21); // 60–80
    final result = <String>[];

    while (result.length < targetLength) {
      // 5× weight for seeded words
      final useSeeded = seeded.isNotEmpty &&
          (_rng.nextInt(6) < 5 || normal.isEmpty);
      if (useSeeded) {
        result.add(seeded[_rng.nextInt(seeded.length)]);
      } else {
        result.add(normal[_rng.nextInt(normal.length)]);
      }
    }

    return result.join(' ');
  }

  // ---------------------------------------------------------------------------
  // Live tracking — call after every keystroke during a drill
  // ---------------------------------------------------------------------------

  /// Rolling window state for drill-clear detection.
  int _consecutiveClean = 0;
  int _totalDrillKeystrokes = 0;
  int _drillErrors = 0;
  List<String>? _targetKeys;

  void beginTracking(List<String> weakKeys) {
    _targetKeys = weakKeys;
    _consecutiveClean = 0;
    _totalDrillKeystrokes = 0;
    _drillErrors = 0;
  }

  /// Returns a [DrillComplete] when the drill is cleared, otherwise null.
  DrillComplete? recordKeystroke(String expectedKey, bool isCorrect) {
    final targets = _targetKeys;
    if (targets == null) return null;

    if (targets.contains(expectedKey)) {
      _totalDrillKeystrokes++;
      if (isCorrect) {
        _consecutiveClean++;
      } else {
        _drillErrors++;
        _consecutiveClean = 0; // reset streak
      }

      if (_consecutiveClean >= 50) {
        final rate = _totalDrillKeystrokes > 0
            ? _drillErrors / _totalDrillKeystrokes
            : 0.0;
        return DrillComplete(
          clearedKeys: List.from(targets),
          totalKeystrokes: _totalDrillKeystrokes,
          finalErrorRate: rate,
        );
      }
    }

    return null;
  }

  int get consecutiveClean => _consecutiveClean;
  int get progressTowardClear => _consecutiveClean.clamp(0, 50);
}
