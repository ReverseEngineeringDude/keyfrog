import 'package:isar/isar.dart';

part 'user_stats.g.dart';

enum UserLevel { beginner, intermediate, advanced, expert, master }

@collection
class UserStats {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String userId;

  late int totalSessions;
  late double totalMinutesPractised;
  late int currentStreakDays;
  late int longestStreakDays;
  late int xpPoints;

  @Enumerated(EnumType.name)
  late UserLevel level;

  late List<String> weakKeys;
  late List<String> recoveredKeys;
  late List<String> unlockedAchievements;
  late DateTime? lastSessionDate;
  late double allTimeBestWpm;
}
