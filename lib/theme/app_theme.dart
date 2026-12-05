import 'package:flutter/material.dart';

import 'tg_colors.dart';

/// Builds the Material 3 theme from the colour tokens (dark is the primary design).
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final tg = isDark ? TgColors.dark : TgColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: tg.accent,
    onPrimary: tg.onAccent,
    primaryContainer: tg.accentContainer,
    onPrimaryContainer: tg.accent,
    secondary: tg.accent,
    onSecondary: tg.onAccent,
    secondaryContainer: tg.accentContainer,
    onSecondaryContainer: tg.accent,
    error: isDark ? const Color(0xFFE57373) : const Color(0xFFB3261E),
    onError: isDark ? const Color(0xFF1B0B0B) : Colors.white,
    surface: tg.surface,
    onSurface: tg.ink,
    onSurfaceVariant: tg.muted,
    outline: tg.line,
    outlineVariant: tg.line,
    surfaceContainerLowest: tg.background,
    surfaceContainerLow: tg.surface,
    surfaceContainer: tg.card,
    surfaceContainerHigh: tg.card,
    surfaceContainerHighest: tg.card,
    inverseSurface: tg.ink,
    onInverseSurface: tg.surface,
    inversePrimary: tg.accent,
    scrim: Colors.black,
    shadow: Colors.black,
  );

  const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: tg.surface,
    extensions: <ThemeExtension<dynamic>>[tg],
    dividerTheme: DividerThemeData(color: tg.line, space: 1, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: tg.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: tg.ink,
      centerTitle: false,
      toolbarHeight: 76,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tg.accent,
        foregroundColor: tg.onAccent,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: tg.accent,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
        side: BorderSide(color: tg.accent, width: 1.5),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tg.accent,
        minimumSize: const Size(48, 48),
        textStyle: buttonText,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? tg.onAccent : tg.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? tg.accent : tg.card,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : tg.line,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: tg.surface,
      selectedColor: tg.accentContainer,
      side: BorderSide(color: tg.line),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tg.card,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tg.card,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: tg.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: tg.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: tg.accent, width: 1.5),
      ),
    ),
  );
}
