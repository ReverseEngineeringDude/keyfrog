import 'package:isar/isar.dart';

part 'keystroke_event.g.dart';

@collection
class KeystrokeEvent {
  Id id = Isar.autoIncrement;

  @Index()
  late String sessionId;
  late DateTime timestamp;
  late String expectedKey;
  late String actualKey;
  late bool isCorrect;
  late int reactionTimeMs;

  @Index()
  late bool isCapital;

  @Index()
  late bool requiresShift;
}
