import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/session.dart';
import '../../app/theme.dart';

// ---------------------------------------------------------------------------
// Lesson definitions
// ---------------------------------------------------------------------------

enum LessonTier { homeRow, fullKeyboard, numbers, symbols, bigrams, speedRuns }

class Lesson {
  final String id;
  final String title;
  final String description;
  final LessonTier tier;
  final double requiredWpm;
  final String practiceText;

  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.tier,
    required this.requiredWpm,
    required this.practiceText,
  });
}

const kLessons = <Lesson>[
  // Home Row
  Lesson(
    id: 'hr_index',
    title: 'Home Row - Index',
    description: 'Focus on F and J with index fingers.',
    tier: LessonTier.homeRow,
    requiredWpm: 0,
    practiceText: 'ffff jjjj ffff jjjj fjfj jfjf ffjj jjff ffff jjjj fjfj',
  ),
  Lesson(
    id: 'hr_mid_ring',
    title: 'Home Row - Middle/Ring',
    description: 'Add D, S, K, and L to your fingers.',
    tier: LessonTier.homeRow,
    requiredWpm: 0,
    practiceText: 'dddd kkkk ssss llll dksl lskd ddss kkll dsdk slkl',
  ),
  Lesson(
    id: 'hr_pinky',
    title: 'Home Row - Pinkies',
    description: 'Master A and semicolon (;).',
    tier: LessonTier.homeRow,
    requiredWpm: 0,
    practiceText: 'aaaa ;;;; aa;; ;;aa a;a; ;a;a aaaa ;;;; aa;; ;;aa',
  ),
  Lesson(
    id: 'hr_1',
    title: 'Home Row Basics',
    description: 'Combine all asdf jkl; positions.',
    tier: LessonTier.homeRow,
    requiredWpm: 0,
    practiceText: 'aaa sss ddd fff jjj kkk lll asd fkl sad jak fad lad ask fall salk flask',
  ),
  Lesson(
    id: 'hr_2',
    title: 'Home Row Flow',
    description: 'Practice multi-finger home row flow.',
    tier: LessonTier.homeRow,
    requiredWpm: 15,
    practiceText: 'flash flask slad falk jald salk flak flask jads flask fall slak',
  ),
  // Full Keyboard
  Lesson(
    id: 'fk_1',
    title: 'Top Row Introduction',
    description: 'Add qwerty uiop to home row.',
    tier: LessonTier.fullKeyboard,
    requiredWpm: 20,
    practiceText: 'quit wow power tower lower world riot write proof quite pour',
  ),
  Lesson(
    id: 'fk_2',
    title: 'Bottom Row',
    description: 'Master zxcvbnm keys.',
    tier: LessonTier.fullKeyboard,
    requiredWpm: 25,
    practiceText: 'zone vibe calm brave next mix zinc bulb combine valve',
  ),
  // Numbers
  Lesson(
    id: 'num_1',
    title: 'Number Row',
    description: 'Type numbers with confidence.',
    tier: LessonTier.numbers,
    requiredWpm: 30,
    practiceText: '1234 5678 90 1029 3847 5610 2938 4756 0192 3847',
  ),
  // Symbols
  Lesson(
    id: 'sym_1',
    title: 'Punctuation',
    description: 'Commas, periods, and apostrophes.',
    tier: LessonTier.symbols,
    requiredWpm: 35,
    practiceText: "it's a dog, not a cat. hello, world! let's go, now.",
  ),
  Lesson(
    id: 'sym_2',
    title: 'Code Symbols',
    description: 'Brackets, braces, and operators.',
    tier: LessonTier.symbols,
    requiredWpm: 35,
    practiceText: '() [] {} = == != < > <= >= && || ! ++ -- -> => /* */',
  ),
  // Bigrams
  Lesson(
    id: 'bi_1',
    title: 'Common Bigrams',
    description: 'th, he, in, er, an, re, on.',
    tier: LessonTier.bigrams,
    requiredWpm: 40,
    practiceText: 'the then them there other another rather whether rather the in',
  ),
  // Speed Runs
  Lesson(
    id: 'sp_1',
    title: 'Speed Sprint 50',
    description: 'Aim for 50 WPM.',
    tier: LessonTier.speedRuns,
    requiredWpm: 45,
    practiceText: 'the quick fox jumps over the lazy dog and runs back to start all over again every single time',
  ),
  Lesson(
    id: 'sp_2',
    title: 'Speed Sprint 70',
    description: 'Aim for 70 WPM.',
    tier: LessonTier.speedRuns,
    requiredWpm: 60,
    practiceText: 'when you type fast enough the words begin to flow from your fingers effortlessly into the machine',
  ),
];

// ---------------------------------------------------------------------------
// Lessons Screen
// ---------------------------------------------------------------------------

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    final tierLabels = {
      LessonTier.homeRow: 'Home Row',
      LessonTier.fullKeyboard: 'Full Keyboard',
      LessonTier.numbers: 'Numbers',
      LessonTier.symbols: 'Symbols',
      LessonTier.bigrams: 'Bigrams',
      LessonTier.speedRuns: 'Speed Runs',
    };

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (ev) {
        if (ev is! KeyDownEvent) return;
        if (ev.logicalKey == LogicalKeyboardKey.escape) {
          context.pop();
        } else if (ev.logicalKey == LogicalKeyboardKey.arrowDown) {
          setState(() => _selectedIdx = (_selectedIdx + 1).clamp(0, kLessons.length - 1));
        } else if (ev.logicalKey == LogicalKeyboardKey.arrowUp) {
          setState(() => _selectedIdx = (_selectedIdx - 1).clamp(0, kLessons.length - 1));
        } else if (ev.logicalKey == LogicalKeyboardKey.enter) {
          final lesson = kLessons[_selectedIdx];
          context.pushNamed('practice', extra: {
            'mode': SessionMode.lesson,
            'customText': lesson.practiceText,
            'lessonTitle': lesson.title,
            'lessonId': lesson.id,
          });
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(children: [
                      Text('Lessons',
                          style: Theme.of(context).textTheme.headlineLarge),
                      const Spacer(),
                      Text('↑↓ navigate  ·  Enter start  ·  Esc back',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: colors.textMuted)),
                    ]),
                    const SizedBox(height: 24),

                    // Lesson list
                    Expanded(
                      child: ListView.builder(
                        itemCount: kLessons.length,
                        itemBuilder: (ctx, i) {
                          final lesson = kLessons[i];
                          final isFirst = i == 0 ||
                              kLessons[i - 1].tier != lesson.tier;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isFirst) ...[
                                if (i != 0) const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    tierLabels[lesson.tier]!,
                                    style: Theme.of(context).textTheme.labelMedium
                                        ?.copyWith(color: colors.accent,
                                            letterSpacing: 1.2),
                                  ),
                                ),
                              ],
                              _LessonCard(
                                lesson: lesson,
                                isSelected: i == _selectedIdx,
                                onTap: () => setState(() => _selectedIdx = i),
                                onLaunch: () => context.pushNamed('practice',
                                    extra: {
                                      'mode': SessionMode.lesson,
                                      'customText': lesson.practiceText,
                                      'lessonTitle': lesson.title,
                                      'lessonId': lesson.id,
                                    }),
                              ),
                              const SizedBox(height: 6),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLaunch;

  const _LessonCard({
    required this.lesson,
    required this.isSelected,
    required this.onTap,
    required this.onLaunch,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.kfColors;
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onLaunch,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent.withOpacity(0.12) : colors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? colors.accent : colors.accent.withOpacity(0.08),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(lesson.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isSelected ? colors.accent : colors.textPrimary,
                    )),
            const SizedBox(height: 2),
            Text(lesson.description,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textMuted)),
          ])),
          if (lesson.requiredWpm > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colors.accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('${lesson.requiredWpm.toInt()} WPM',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.textMuted)),
            ),
          const SizedBox(width: 8),
          Icon(Icons.play_circle_rounded,
              color: isSelected ? colors.accent : colors.textMuted.withOpacity(0.3),
              size: 22),
        ]),
      ),
    );
  }
}
