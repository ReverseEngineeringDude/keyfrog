import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/session.dart';
import '../models/user_stats.dart';
import '../providers/app_providers.dart';

// ---------------------------------------------------------------------------
// Achievement definitions
// ---------------------------------------------------------------------------

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
  });
}

const kAllAchievements = <Achievement>[
  Achievement(
    id: 'first_flight',
    title: 'First Flight',
    description: 'Complete your first session.',
    emoji: '🚀',
  ),
  Achievement(
    id: 'speed_demon',
    title: 'Speed Demon',
    description: 'Reach 60 WPM.',
    emoji: '⚡',
  ),
  Achievement(
    id: 'surgeon',
    title: 'Surgeon',
    description: 'Complete a session with 100% accuracy.',
    emoji: '🎯',
  ),
  Achievement(
    id: 'streak_master',
    title: 'Streak Master',
    description: '7-day practice streak.',
    emoji: '🔥',
  ),
  Achievement(
    id: 'key_whisperer',
    title: 'Key Whisperer',
    description: 'All keys below 5% error rate.',
    emoji: '🗝️',
  ),
  Achievement(
    id: 'recovered',
    title: 'Recovered',
    description: 'Fix 5 previously weak keys.',
    emoji: '💪',
  ),
  Achievement(
    id: 'marathon',
    title: 'Marathon',
    description: 'Practise for 60 minutes in one day.',
    emoji: '🏃',
  ),
  Achievement(
    id: 'code_monkey',
    title: 'Code Monkey',
    description: 'Complete 10 code typing sessions.',
    emoji: '🐒',
  ),
];

// ---------------------------------------------------------------------------
// AchievementService
// ---------------------------------------------------------------------------

final achievementServiceProvider =
    Provider<AchievementService>((ref) => AchievementService(ref));

class AchievementService {
  final Ref _ref;

  AchievementService(this._ref);

  /// Check and unlock applicable achievements after a session.
  Future<List<Achievement>> checkAfterSession({
    required Session session,
    required UserStats stats,
    required Map<String, double> keyErrorRates,
    required int codeSessions,
    required double todayMinutes,
  }) async {
    final notifier = _ref.read(userStatsProvider.notifier);
    final unlocked = <Achievement>[];

    Future<void> tryUnlock(String id) async {
      if (!stats.unlockedAchievements.contains(id)) {
        await notifier.unlockAchievement(id);
        unlocked.add(kAllAchievements.firstWhere((a) => a.id == id));
      }
    }

    // First Flight
    if (stats.totalSessions >= 1) await tryUnlock('first_flight');

    // Speed Demon
    if (session.adjustedWpm >= 60) await tryUnlock('speed_demon');

    // Surgeon
    if (session.accuracy >= 1.0) await tryUnlock('surgeon');

    // Streak Master
    if (stats.currentStreakDays >= 7) await tryUnlock('streak_master');

    // Key Whisperer
    if (keyErrorRates.isNotEmpty &&
        keyErrorRates.values.every((r) => r < 0.05)) {
      await tryUnlock('key_whisperer');
    }

    // Recovered
    if (stats.recoveredKeys.length >= 5) await tryUnlock('recovered');

    // Marathon
    if (todayMinutes >= 60) await tryUnlock('marathon');

    // Code Monkey
    if (codeSessions >= 10) await tryUnlock('code_monkey');

    return unlocked;
  }
}
