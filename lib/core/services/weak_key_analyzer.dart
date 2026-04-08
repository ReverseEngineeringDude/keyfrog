import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../models/keystroke_event.dart';
import '../providers/database_provider.dart';

// ---------------------------------------------------------------------------
// Bigram confusion entry
// ---------------------------------------------------------------------------

class BigramEntry {
  final String first;
  final String second;
  final int count;

  const BigramEntry(this.first, this.second, this.count);

  String get bigram => '$first$second';
}

// ---------------------------------------------------------------------------
// Analysis result
// ---------------------------------------------------------------------------

class WeakKeyAnalysis {
  final Map<String, double> keyErrorRates;
  final Map<String, Map<String, int>> bigramMatrix;
  final List<String> top5WeakKeys;
  final List<BigramEntry> top10Bigrams;

  const WeakKeyAnalysis({
    required this.keyErrorRates,
    required this.bigramMatrix,
    required this.top5WeakKeys,
    required this.top10Bigrams,
  });
}

// ---------------------------------------------------------------------------
// WeakKeyAnalyzer service
// ---------------------------------------------------------------------------

final weakKeyAnalyzerProvider =
    Provider<WeakKeyAnalyzer>((ref) => WeakKeyAnalyzer(ref));

class WeakKeyAnalyzer {
  WeakKeyAnalyzer(this._ref);

  final Ref _ref;

  /// Analyse all keystrokes for a given session.
  Future<WeakKeyAnalysis> analyseSession(String sessionId) async {
    final isar = await _ref.read(isarProvider.future);
    final events = await isar.keystrokeEvents
        .filter()
        .sessionIdEqualTo(sessionId)
        .findAll();

    return _analyse(events);
  }

  /// Analyse all historical keystrokes (for dashboard heatmap).
  Future<WeakKeyAnalysis> analyseAllTime() async {
    final isar = await _ref.read(isarProvider.future);
    final events = await isar.keystrokeEvents.where().findAll();
    return _analyse(events);
  }

  WeakKeyAnalysis _analyse(List<KeystrokeEvent> events) {
    // Per-key counts
    final Map<String, int> totalByKey = {};
    final Map<String, int> errorsByKey = {};

    // Bigram matrix: previous → current → mistyped count
    final Map<String, Map<String, int>> bigramMatrix = {};
    String? prevExpected;

    for (final e in events) {
      final key = e.expectedKey;
      totalByKey[key] = (totalByKey[key] ?? 0) + 1;
      if (!e.isCorrect) {
        errorsByKey[key] = (errorsByKey[key] ?? 0) + 1;

        // Record bigram confusion
        if (prevExpected != null) {
          bigramMatrix[prevExpected] ??= {};
          bigramMatrix[prevExpected]![key] =
              (bigramMatrix[prevExpected]![key] ?? 0) + 1;
        }
      }
      prevExpected = e.expectedKey;
    }

    // Calculate error rates
    final Map<String, double> errorRates = {};
    for (final key in totalByKey.keys) {
      final errors = errorsByKey[key] ?? 0;
      final total = totalByKey[key]!;
      errorRates[key] = total > 0 ? errors / total : 0.0;
    }

    // Top 5 weak keys (filter out space, only printable chars with ≥5 attempts)
    final sorted = errorRates.entries
        .where((e) => e.key != ' ' && (totalByKey[e.key] ?? 0) >= 5)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = sorted.take(5).map((e) => e.key).toList();

    // Top 10 bigrams by count
    final allBigrams = <BigramEntry>[];
    for (final first in bigramMatrix.keys) {
      for (final second in bigramMatrix[first]!.keys) {
        allBigrams.add(
            BigramEntry(first, second, bigramMatrix[first]![second]!));
      }
    }
    allBigrams.sort((a, b) => b.count.compareTo(a.count));
    final top10 = allBigrams.take(10).toList();

    return WeakKeyAnalysis(
      keyErrorRates: errorRates,
      bigramMatrix: bigramMatrix,
      top5WeakKeys: top5,
      top10Bigrams: top10,
    );
  }
}
