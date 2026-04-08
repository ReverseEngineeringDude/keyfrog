import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/app_providers.dart';
import '../../app/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.kfColors;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: (ev) {
        if (ev is! KeyDownEvent) return;
        if (ev.logicalKey == LogicalKeyboardKey.escape) context.pop();
        final alt = HardwareKeyboard.instance.isAltPressed;
        if (alt && ev.logicalKey == LogicalKeyboardKey.keyT) {
          notifier.toggleTheme();
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('Settings',
                          style: Theme.of(context).textTheme.headlineLarge),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        color: colors.textMuted,
                        onPressed: () => context.pop(),
                      ),
                    ]),
                    const SizedBox(height: 32),

                    _Section('Appearance', context, colors, children: [
                      _ToggleTile(
                        title: 'Dark Mode',
                        subtitle: 'Alt+T to toggle',
                        value: settings.isDark,
                        onChanged: (_) => notifier.toggleTheme(),
                        context: context,
                        colors: colors,
                      ),
                    ]),

                    const SizedBox(height: 20),

                    _Section('Practice', context, colors, children: [
                      _ToggleTile(
                        title: 'Sound Feedback',
                        subtitle: 'Subtle click/thud on keystrokes',
                        value: settings.soundEnabled,
                        onChanged: (_) => notifier.toggleSound(),
                        context: context,
                        colors: colors,
                      ),
                      const SizedBox(height: 8),
                      _ToggleTile(
                        title: 'Blind Mode',
                        subtitle: 'Hide typed characters — muscle memory training',
                        value: settings.blindMode,
                        onChanged: (_) => notifier.toggleBlindMode(),
                        context: context,
                        colors: colors,
                      ),
                    ]),

                    const SizedBox(height: 20),

                    _Section('Keyboard Shortcuts', context, colors, children: [
                      _ShortcutRow('1–6', 'Launch typing mode', context, colors),
                      _ShortcutRow('Alt+T', 'Toggle dark/light theme', context, colors),
                      _ShortcutRow('Alt+B', 'Toggle blind mode', context, colors),
                      _ShortcutRow('Alt+R', 'Restart session', context, colors),
                      _ShortcutRow('Alt+D', 'Open weak key drill', context, colors),
                      _ShortcutRow('Alt+N', 'New drill', context, colors),
                      _ShortcutRow('F1', 'Shortcut overlay', context, colors),
                    ]),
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

Widget _Section(String title, BuildContext context, KeyForgeColors colors,
    {required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: colors.accent.withOpacity(0.1)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title.toUpperCase(),
          style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
              color: colors.accent)),
      const SizedBox(height: 12),
      ...children,
    ]),
  );
}

class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final void Function(bool) onChanged;
  final BuildContext context;
  final KeyForgeColors colors;

  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.context,
    required this.colors,
  });

  @override
  Widget build(_) {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: colors.textPrimary)),
        Text(subtitle,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.textMuted)),
      ])),
      Switch(
        value: value,
        onChanged: onChanged,
        activeColor: colors.accent,
      ),
    ]);
  }
}

Widget _ShortcutRow(
    String key, String label, BuildContext context, KeyForgeColors colors) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: colors.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(key,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.accent, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(width: 12),
      Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.textMuted)),
    ]),
  );
}
