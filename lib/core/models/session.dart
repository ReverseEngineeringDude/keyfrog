import 'package:isar/isar.dart';

part 'session.g.dart';

enum SessionMode { lesson, wordBurst, timed, quote, code, custom, game }

@collection
class Session {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String sessionId;

  @Index()
  @Enumerated(EnumType.name)
  late SessionMode mode;

  late DateTime startedAt;
  late int durationSeconds;
  late double rawWpm;
  late double adjustedWpm;
  late double accuracy;
  late int totalKeystrokes;
  late int errorCount;
  late String textUsed;

  /// Rolling WPM samples over the session (one per second)
  late List<double> wpmTimeline;

  /// Best ghost timestamp positions (ms offset → char index)
  late List<int> ghostPositions;

  String? lessonId;
  String? lessonTitle;
}
