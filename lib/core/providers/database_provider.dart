import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/keystroke_event.dart';
import '../models/session.dart';
import '../models/user_stats.dart';

// ---------------------------------------------------------------------------
// Database provider — opened once at app start
// ---------------------------------------------------------------------------

final isarProvider = FutureProvider<Isar>((ref) async {
  final String path;
  if (kIsWeb) {
    path = '';
  } else {
    final dir = await getApplicationDocumentsDirectory();
    path = dir.path;
  }

  return Isar.open(
    [KeystrokeEventSchema, SessionSchema, UserStatsSchema],
    directory: path,
    name: 'keyforge',
  );
});

// ---------------------------------------------------------------------------
// Helper: expose the opened Isar instance synchronously for services that
// are called AFTER the FutureProvider has resolved.
// ---------------------------------------------------------------------------

final isarSyncProvider = Provider<Isar?>((ref) {
  return ref.watch(isarProvider).valueOrNull;
});
