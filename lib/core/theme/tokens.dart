import 'package:flutter/material.dart';

import 'palettes.dart';

/// Golden Slice design tokens. Lives on [ThemeData.extensions] so every
/// colour change animates through [ThemeExtension.lerp].
@immutable
class GsTokens extends ThemeExtension<GsTokens> {
  const GsTokens({
    required this.canvas,
    required this.checker,
    required this.ink,
    required this.inkMuted,
    required this.card,
    required this.paper,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.gold,
    required this.success,
    required this.showChecker,
  });

  factory GsTokens.from({
    required Color accent,
    required CanvasTone tone,
    required Brightness brightness,
    required bool showChecker,
  }) {
    final dark = brightness == Brightness.dark;
    final canvas = Color.lerp(dark ? tone.dark : tone.light, accent, dark ? .05 : .03)!;
    final ink = dark ? const Color(0xFFF7EEDF) : const Color(0xFF24170E);
    return GsTokens(
      canvas: canvas,
      checker: Color.lerp(canvas, accent, dark ? .10 : .13)!,
      ink: ink,
      inkMuted: ink.withValues(alpha: .58),
      card: dark ? Color.lerp(const Color(0xFF221A14), accent, .04)! : Colors.white,
      paper: dark ? const Color(0xFF2A221B) : const Color(0xFFFFFDF7),
      line: ink.withValues(alpha: dark ? .14 : .10),
      accent: accent,
      onAccent: accent.onColor,
      accentSoft: Color.lerp(canvas, accent, dark ? .22 : .14)!,
      gold: const Color(0xFFE7A93B),
      success: const Color(0xFF2FA35A),
      showChecker: showChecker,
    );
  }

  final Color canvas;
  final Color checker;
  final Color ink;
  final Color inkMuted;
  final Color card;
  final Color paper;
  final Color line;
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color gold;
  final Color success;
  final bool showChecker;

  @override
  GsTokens copyWith({Color? accent, bool? showChecker}) => GsTokens(
        canvas: canvas,
        checker: checker,
        ink: ink,
        inkMuted: inkMuted,
        card: card,
        paper: paper,
        line: line,
        accent: accent ?? this.accent,
        onAccent: (accent ?? this.accent).onColor,
        accentSoft: accentSoft,
        gold: gold,
        success: success,
        showChecker: showChecker ?? this.showChecker,
      );

  @override
  GsTokens lerp(ThemeExtension<GsTokens>? other, double t) {
    if (other is! GsTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return GsTokens(
      canvas: l(canvas, other.canvas),
      checker: l(checker, other.checker),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      card: l(card, other.card),
      paper: l(paper, other.paper),
      line: l(line, other.line),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      accentSoft: l(accentSoft, other.accentSoft),
      gold: l(gold, other.gold),
      success: l(success, other.success),
      showChecker: t < .5 ? showChecker : other.showChecker,
    );
  }
}

extension GsTokensContext on BuildContext {
  GsTokens get gs => Theme.of(this).extension<GsTokens>()!;
}
