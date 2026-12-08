import 'package:flutter/material.dart';

import 'palette.dart';
import 'pz_colors.dart';

/// Builds the complete [ThemeData] from the user's theme choices so that every
/// screen picks up accent / appearance changes automatically.
abstract final class AppTheme {
  static const String displayFont = 'serif';

  static ThemeData build({
    required Color accent,
    required Brightness brightness,
    required SurfaceTone tone,
  }) {
    final isDark = brightness == Brightness.dark;
    final onAccent =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark ? Colors.white : const Color(0xFF16110D);

    final colors = isDark
        ? PzColors(
            background: tone.background,
            surface: tone.surface,
            surfaceHigh: tone.surfaceHigh,
            outline: Colors.white.withValues(alpha: 0.08),
            text: const Color(0xFFF7F3EE),
            textMuted: const Color(0xFFF7F3EE).withValues(alpha: 0.56),
            accent: accent,
            onAccent: onAccent,
            accentSoft: accent.withValues(alpha: 0.16),
            success: const Color(0xFF3DBE7A),
          )
        : PzColors(
            background: const Color(0xFFF8F4EE),
            surface: Colors.white,
            surfaceHigh: const Color(0xFFF0EAE1),
            outline: Colors.black.withValues(alpha: 0.07),
            text: const Color(0xFF1B1612),
            textMuted: const Color(0xFF1B1612).withValues(alpha: 0.55),
            accent: accent,
            onAccent: onAccent,
            accentSoft: accent.withValues(alpha: 0.14),
            success: const Color(0xFF23A363),
          );

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      error: const Color(0xFFE5484D),
      onError: Colors.white,
      surface: colors.surface,
      onSurface: colors.text,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: brightness);
    final textTheme = base.textTheme.apply(bodyColor: colors.text, displayColor: colors.text).copyWith(
          displaySmall: TextStyle(
            fontFamily: displayFont,
            fontSize: 34,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: colors.text,
          ),
          headlineSmall: TextStyle(
            fontFamily: displayFont,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.text),
          titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colors.text),
          bodyMedium: TextStyle(fontSize: 14, color: colors.text, height: 1.35),
          bodySmall: TextStyle(fontSize: 12, color: colors.textMuted),
          labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        );

    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      textTheme: textTheme,
      extensions: [colors],
      splashFactory: InkSparkle.splashFactory,
      dividerColor: colors.outline,
      iconTheme: IconThemeData(color: colors.text),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: colors.text,
        centerTitle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceHigh,
        contentTextStyle: TextStyle(color: colors.text, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBackgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        showDragHandle: true,
        dragHandleColor: colors.textMuted,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? onAccent : colors.textMuted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : colors.surfaceHigh),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        inactiveTrackColor: colors.surfaceHigh,
        overlayColor: accent.withValues(alpha: 0.15),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
