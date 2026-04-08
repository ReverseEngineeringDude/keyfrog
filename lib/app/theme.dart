import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Dark palette
  static const _darkBg = Color(0xFF0E0E10);
  static const _darkSurface = Color(0xFF1A1A1F);
  static const _darkText = Color(0xFFE8E8E8);
  static const _accent = Color(0xFF7C6EF5);
  static const _accentLight = Color(0xFF534AB7);
  static const _error = Color(0xFFE24B4A);
  static const _success = Color(0xFF00C896);

  // Light palette
  static const _lightBg = Color(0xFFF4F4F6);
  static const _lightSurface = Color(0xFFFFFFFF);
  static const _lightText = Color(0xFF1A1A1F);

  static TextTheme _buildTextTheme(Color base) {
    final mono = GoogleFonts.jetBrainsMono(color: base);
    final sans = GoogleFonts.inter(color: base);
    return TextTheme(
      displayLarge: mono.copyWith(fontSize: 84, fontWeight: FontWeight.w700),
      displayMedium: mono.copyWith(fontSize: 56, fontWeight: FontWeight.w700),
      displaySmall: mono.copyWith(fontSize: 42, fontWeight: FontWeight.w600),
      headlineLarge: sans.copyWith(fontSize: 32, fontWeight: FontWeight.w700),
      headlineMedium: sans.copyWith(fontSize: 26, fontWeight: FontWeight.w600),
      headlineSmall: sans.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
      titleLarge: sans.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleMedium: sans.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
      titleSmall: sans.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
      bodyLarge: mono.copyWith(fontSize: 22),
      bodyMedium: mono.copyWith(fontSize: 18),
      bodySmall: mono.copyWith(fontSize: 15),
      labelLarge: sans.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      labelMedium: sans.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
      labelSmall: sans.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
    );
  }

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _darkBg,
        colorScheme: const ColorScheme.dark(
          surface: _darkSurface,
          primary: _accent,
          onPrimary: Colors.white,
          error: _error,
          onError: Colors.white,
          secondary: _success,
          onSecondary: Colors.black,
          onSurface: _darkText,
        ),
        textTheme: _buildTextTheme(_darkText),
        cardTheme: CardThemeData(
          color: _darkSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _darkSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _accent, width: 2),
          ),
        ),
        extensions: [
          KeyForgeColors(
            background: _darkBg,
            surface: _darkSurface,
            textPrimary: _darkText,
            accent: _accent,
            error: _error,
            success: _success,
            textMuted: const Color(0xFF555566),
            textCorrect: _accent,
            textWrong: _error,
            ghostCaret: const Color(0xFF555566),
          ),
        ],
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: _lightBg,
        colorScheme: const ColorScheme.light(
          surface: _lightSurface,
          primary: _accentLight,
          onPrimary: Colors.white,
          error: _error,
          onError: Colors.white,
          secondary: _success,
          onSecondary: Colors.black,
          onSurface: _lightText,
        ),
        textTheme: _buildTextTheme(_lightText),
        cardTheme: CardThemeData(
          color: _lightSurface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        extensions: [
          KeyForgeColors(
            background: _lightBg,
            surface: _lightSurface,
            textPrimary: _lightText,
            accent: _accentLight,
            error: _error,
            success: _success,
            textMuted: const Color(0xFFAAAAAA),
            textCorrect: _accentLight,
            textWrong: _error,
            ghostCaret: const Color(0xFFCCCCCC),
          ),
        ],
      );
}

/// Custom theme extension for KeyForge-specific semantic colors.
@immutable
class KeyForgeColors extends ThemeExtension<KeyForgeColors> {
  const KeyForgeColors({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.accent,
    required this.error,
    required this.success,
    required this.textMuted,
    required this.textCorrect,
    required this.textWrong,
    required this.ghostCaret,
  });

  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color accent;
  final Color error;
  final Color success;
  final Color textMuted;
  final Color textCorrect;
  final Color textWrong;
  final Color ghostCaret;

  @override
  KeyForgeColors copyWith({
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? accent,
    Color? error,
    Color? success,
    Color? textMuted,
    Color? textCorrect,
    Color? textWrong,
    Color? ghostCaret,
  }) {
    return KeyForgeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      accent: accent ?? this.accent,
      error: error ?? this.error,
      success: success ?? this.success,
      textMuted: textMuted ?? this.textMuted,
      textCorrect: textCorrect ?? this.textCorrect,
      textWrong: textWrong ?? this.textWrong,
      ghostCaret: ghostCaret ?? this.ghostCaret,
    );
  }

  @override
  KeyForgeColors lerp(KeyForgeColors? other, double t) {
    if (other == null) return this;
    return KeyForgeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textCorrect: Color.lerp(textCorrect, other.textCorrect, t)!,
      textWrong: Color.lerp(textWrong, other.textWrong, t)!,
      ghostCaret: Color.lerp(ghostCaret, other.ghostCaret, t)!,
    );
  }
}

extension ThemeContextExt on BuildContext {
  KeyForgeColors get kfColors =>
      Theme.of(this).extension<KeyForgeColors>()!;
}
