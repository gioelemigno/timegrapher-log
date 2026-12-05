import 'package:flutter/material.dart';

/// Colour tokens from section 8 of the brief, available as a theme extension.
@immutable
class TgColors extends ThemeExtension<TgColors> {
  const TgColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.accentContainer,
    required this.onAccent,
    required this.warning,
    required this.line,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color accentContainer;
  final Color onAccent;
  final Color warning;
  final Color line;

  static const dark = TgColors(
    background: Color(0xFF0B0F0E),
    surface: Color(0xFF141A18),
    card: Color(0xFF1E2623),
    ink: Color(0xFFE6EBE8),
    muted: Color(0xFF8F9A95),
    accent: Color(0xFF5FBF9F),
    accentContainer: Color(0xFF23403A),
    onAccent: Color(0xFF0B1F18),
    warning: Color(0xFFE0954A),
    line: Color(0xFF2D3834),
  );

  static const light = TgColors(
    background: Color(0xFFECE8DF),
    surface: Color(0xFFFBF9F4),
    card: Color(0xFFF1EDE3),
    ink: Color(0xFF1D2623),
    muted: Color(0xFF6B746F),
    accent: Color(0xFF1F5C4D),
    accentContainer: Color(0xFFD3E6DF),
    onAccent: Color(0xFFFFFFFF),
    warning: Color(0xFFB5651D),
    line: Color(0xFFD9D3C5),
  );

  @override
  TgColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? accentContainer,
    Color? onAccent,
    Color? warning,
    Color? line,
  }) {
    return TgColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccent: onAccent ?? this.onAccent,
      warning: warning ?? this.warning,
      line: line ?? this.line,
    );
  }

  @override
  TgColors lerp(ThemeExtension<TgColors>? other, double t) {
    if (other is! TgColors) return this;
    return TgColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      line: Color.lerp(line, other.line, t)!,
    );
  }
}

extension TgColorsContext on BuildContext {
  TgColors get tg => Theme.of(this).extension<TgColors>()!;
}
