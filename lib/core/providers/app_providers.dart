import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/session.dart';
import '../models/user_stats.dart';
import 'database_provider.dart';

const _uuid = Uuid();

// ---------------------------------------------------------------------------
// UserStats provider
// ---------------------------------------------------------------------------

final userStatsProvider =
    AsyncNotifierProvider<UserStatsNotifier, UserStats>(UserStatsNotifier.new);

class UserStatsNotifier extends AsyncNotifier<UserStats> {
  static const _userId = 'local_user';

  @override
  Future<UserStats> build() async {
    final isar = await ref.watch(isarProvider.future);
    // Load all stats and pick the one for this user
    final all = await isar.userStats.buildQuery<UserStats>().findAll();
    final existing = all.where((s) => s.userId == _userId).firstOrNull;
    if (existing != null) return existing;

    // First launch — create default stats
    final fresh = UserStats()
      ..userId = _userId
      ..totalSessions = 0
      ..totalMinutesPractised = 0
      ..currentStreakDays = 0
      ..longestStreakDays = 0
      ..xpPoints = 0
      ..level = UserLevel.beginner
      ..weakKeys = []
      ..recoveredKeys = []
      ..unlockedAchievements = []
      ..lastSessionDate = null
      ..allTimeBestWpm = 0;

    await isar.writeTxn(() => isar.userStats.put(fresh));
    return fresh;
  }

  Future<void> addXp(int amount) async {
    final stats = state.valueOrNull;
    if (stats == null) return;
    final isar = await ref.read(isarProvider.future);
    stats.xpPoints += amount;
    stats.level = _levelFromXp(stats.xpPoints);
    await isar.writeTxn(() => isar.userStats.put(stats));
    state = AsyncData(stats);
  }

  Future<void> recordSession(Session session) async {
    final stats = state.valueOrNull;
    if (stats == null) return;
    final isar = await ref.read(isarProvider.future);

    stats.totalSessions++;
    stats.totalMinutesPractised += session.durationSeconds / 60.0;
    if (session.adjustedWpm > stats.allTimeBestWpm) {
      stats.allTimeBestWpm = session.adjustedWpm;
    }

    // Streak calculation
    final now = DateTime.now();
    final last = stats.lastSessionDate;
    if (last != null) {
      final diff = DateTime(now.year, now.month, now.day)
          .difference(DateTime(last.year, last.month, last.day))
          .inDays;
      if (diff == 1) {
        stats.currentStreakDays++;
      } else if (diff > 1) {
        stats.currentStreakDays = 1;
      }
    } else {
      stats.currentStreakDays = 1;
    }
    if (stats.currentStreakDays > stats.longestStreakDays) {
      stats.longestStreakDays = stats.currentStreakDays;
    }
    stats.lastSessionDate = now;

    await isar.writeTxn(() => isar.userStats.put(stats));
    state = AsyncData(stats);
  }

  Future<void> updateWeakKeys(List<String> keys) async {
    final stats = state.valueOrNull;
    if (stats == null) return;
    final isar = await ref.read(isarProvider.future);
    stats.weakKeys = keys;
    await isar.writeTxn(() => isar.userStats.put(stats));
    state = AsyncData(stats);
  }

  Future<void> unlockAchievement(String id) async {
    final stats = state.valueOrNull;
    if (stats == null || stats.unlockedAchievements.contains(id)) return;
    final isar = await ref.read(isarProvider.future);
    stats.unlockedAchievements = [...stats.unlockedAchievements, id];
    await isar.writeTxn(() => isar.userStats.put(stats));
    state = AsyncData(stats);
  }

  UserLevel _levelFromXp(int xp) {
    if (xp >= 8000) return UserLevel.master;
    if (xp >= 4000) return UserLevel.expert;
    if (xp >= 1500) return UserLevel.advanced;
    if (xp >= 500) return UserLevel.intermediate;
    return UserLevel.beginner;
  }
}

// ---------------------------------------------------------------------------
// Session provider — manages current in-flight session
// ---------------------------------------------------------------------------

final currentSessionProvider =
    StateNotifierProvider<CurrentSessionNotifier, Session?>(
        CurrentSessionNotifier.new);

class CurrentSessionNotifier extends StateNotifier<Session?> {
  CurrentSessionNotifier(this._ref) : super(null);

  final Ref _ref;

  void startSession(SessionMode mode, String text, {String? lessonId}) {
    state = Session()
      ..sessionId = _uuid.v4()
      ..mode = mode
      ..startedAt = DateTime.now()
      ..durationSeconds = 0
      ..rawWpm = 0
      ..adjustedWpm = 0
      ..accuracy = 1.0
      ..totalKeystrokes = 0
      ..errorCount = 0
      ..textUsed = text
      ..lessonId = lessonId
      ..lessonTitle = mode == SessionMode.lesson ? text : null
      ..wpmTimeline = []
      ..ghostPositions = [];
  }

  void updateLiveStats({
    required double rawWpm,
    required double adjustedWpm,
    required double accuracy,
    required int totalKeystrokes,
    required int errorCount,
  }) {
    if (state == null) return;
    state = state!
      ..rawWpm = rawWpm
      ..adjustedWpm = adjustedWpm
      ..accuracy = accuracy
      ..totalKeystrokes = totalKeystrokes
      ..errorCount = errorCount;
  }

  void appendWpmSample(double wpm) {
    state?.wpmTimeline.add(wpm);
  }

  Future<String?> finaliseSession(int durationSeconds) async {
    if (state == null) return null;
    final isar = await _ref.read(isarProvider.future);
    state!.durationSeconds = durationSeconds;
    await isar.writeTxn(() => isar.sessions.put(state!));
    final id = state!.sessionId;
    return id;
  }

  void reset() => state = null;
}

// ---------------------------------------------------------------------------
// Settings provider
// ---------------------------------------------------------------------------

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
        SettingsNotifier.new);

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._ref) : super(const AppSettings());

  final Ref _ref;

  void toggleTheme() => state = state.copyWith(isDark: !state.isDark);
  void toggleSound() => state = state.copyWith(soundEnabled: !state.soundEnabled);
  void toggleBlindMode() =>
      state = state.copyWith(blindMode: !state.blindMode);
}

class AppSettings {
  final bool isDark;
  final bool soundEnabled;
  final bool blindMode;

  const AppSettings({
    this.isDark = true,
    this.soundEnabled = false,
    this.blindMode = false,
  });

  AppSettings copyWith({bool? isDark, bool? soundEnabled, bool? blindMode}) {
    return AppSettings(
      isDark: isDark ?? this.isDark,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      blindMode: blindMode ?? this.blindMode,
    );
  }
}
