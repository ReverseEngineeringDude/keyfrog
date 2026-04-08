import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session.dart';

// ---------------------------------------------------------------------------
// StatsService — WPM calculation helpers
// ---------------------------------------------------------------------------

final statsServiceProvider =
    Provider<StatsService>((ref) => StatsService());

class StatsService {
  final _wpmWindow = <_WpmSample>[];
  static const _windowSeconds = 5;

  // Standard WPM: words = chars / 5
  double calculateRawWpm(int correctChars, int elapsedSeconds) {
    if (elapsedSeconds <= 0) return 0;
    return (correctChars / 5) / (elapsedSeconds / 60);
  }

  /// Rolling 5-second WPM: only keystrokes in the last 5 seconds.
  void recordKeystroke(bool isCorrect) {
    _wpmWindow.add(_WpmSample(DateTime.now(), isCorrect));
    _pruneWindow();
  }

  double get rollingWpm {
    _pruneWindow();
    final correct = _wpmWindow.where((s) => s.isCorrect).length;
    return (correct / 5) / (_windowSeconds / 60);
  }

  void _pruneWindow() {
    final cutoff = DateTime.now().subtract(
        const Duration(seconds: _windowSeconds));
    _wpmWindow.removeWhere((s) => s.timestamp.isBefore(cutoff));
  }

  void reset() => _wpmWindow.clear();

  /// adjustedWpm penalises errors: rawWpm * accuracy²
  double adjustedWpm(double rawWpm, double accuracy) =>
      rawWpm * accuracy * accuracy;

  double accuracy(int totalKeystrokes, int errorCount) {
    if (totalKeystrokes == 0) return 1.0;
    return ((totalKeystrokes - errorCount) / totalKeystrokes).clamp(0.0, 1.0);
  }

  /// XP earned for a session.
  int calculateXp({
    required bool sessionCompleted,
    required double wpm,
    required double personalBestWpm,
    required bool drillCleared,
    required bool sevenDayStreak,
  }) {
    var xp = 0;
    if (sessionCompleted) xp += 10;
    if (wpm > personalBestWpm) xp += 5;
    if (drillCleared) xp += 20;
    if (sevenDayStreak) xp += 50;
    return xp;
  }
}

class _WpmSample {
  final DateTime timestamp;
  final bool isCorrect;
  _WpmSample(this.timestamp, this.isCorrect);
}
