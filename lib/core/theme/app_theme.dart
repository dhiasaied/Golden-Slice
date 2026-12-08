import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme_controller.dart';
import 'tokens.dart';
import 'typography.dart';

abstract final class AppTheme {
  static ThemeData build(ThemeController c, Brightness brightness) {
    final gs = GsTokens.from(
      accent: c.accent,
      tone: c.canvas,
      brightness: brightness,
      showChecker: c.showChecker,
    );
    final scheme = ColorScheme.fromSeed(seedColor: c.accent, brightness: brightness).copyWith(
      primary: gs.accent,
      onPrimary: gs.onAccent,
      surface: gs.canvas,
      onSurface: gs.ink,
      surfaceContainerHighest: gs.card,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: gs.canvas,
      splashFactory: InkSparkle.splashFactory,
    );
    final text = GsType.textTheme(base.textTheme).apply(bodyColor: gs.ink, displayColor: gs.ink);
    return base.copyWith(
      textTheme: text,
      extensions: [gs],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: gs.ink,
        systemOverlayStyle: brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: gs.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: gs.canvas, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: gs.accent,
        thumbColor: gs.accent,
        inactiveTrackColor: gs.line,
        overlayColor: gs.accent.withValues(alpha: .12),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? gs.onAccent : null),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? gs.accent : null),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: gs.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: gs.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: gs.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: gs.accent, width: 1.6)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      dividerColor: gs.line,
    );
  }

  /// Canvas colour used for things painted outside a [Theme] (splash etc.).
  static Color canvasFor(ThemeController c, Brightness b) => Color.lerp(b == Brightness.dark ? c.canvas.dark : c.canvas.light, c.accent, .03)!;
}
