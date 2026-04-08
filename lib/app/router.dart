import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/home/home_screen.dart';
import '../features/practice/practice_screen.dart';
import '../features/results/results_screen.dart';
import '../features/weak_keys/weak_key_trainer_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/lessons/lessons_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/game_mode/game_mode_screen.dart';
import '../core/models/session.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (ctx, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/practice',
        name: 'practice',
        builder: (ctx, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final mode = extra?['mode'] as SessionMode? ?? SessionMode.wordBurst;
          final customText = extra?['customText'] as String?;
          final lessonTitle = extra?['lessonTitle'] as String?;
          final lessonId = extra?['lessonId'] as String?;
          return PracticeScreen(
            mode: mode,
            customText: customText,
            lessonTitle: lessonTitle,
            lessonId: lessonId,
          );
        },
      ),
      GoRoute(
        path: '/game',
        name: 'game',
        builder: (ctx, state) => const GameModeScreen(),
      ),
      GoRoute(
        path: '/results',
        name: 'results',
        builder: (ctx, state) {
          final session = state.extra as String; // sessionId
          return ResultsScreen(sessionId: session);
        },
      ),
      GoRoute(
        path: '/weak-keys',
        name: 'weak-keys',
        builder: (ctx, state) => const WeakKeyTrainerScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (ctx, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/lessons',
        name: 'lessons',
        builder: (ctx, state) => const LessonsScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (ctx, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (ctx, state) => const _ErrorScreen(),
  );
});

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Page not found', style: Theme.of(context).textTheme.headlineMedium),
      ),
    );
  }
}
