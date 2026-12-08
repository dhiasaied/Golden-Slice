import 'package:flutter/material.dart';

/// A named accent colour the user can pick in the Studio.
class AccentPreset {
  const AccentPreset(this.id, this.name, this.color, this.note);

  final String id;
  final String name;
  final Color color;
  final String note;
}

/// The canvas (background) family. Each tone has a light and dark variant.
class CanvasTone {
  const CanvasTone(this.id, this.name, this.light, this.dark);

  final String id;
  final String name;
  final Color light;
  final Color dark;
}

abstract final class Palettes {
  static const accents = <AccentPreset>[
    AccentPreset('golden', 'Golden Hour', Color(0xFFD98E04), 'Our signature honey gold'),
    AccentPreset('cherry', 'Cherry Jam', Color(0xFFD7263D), 'Bright diner red'),
    AccentPreset('paprika', 'Paprika', Color(0xFFE2582B), 'Warm smoked orange'),
    AccentPreset('matcha', 'Matcha', Color(0xFF4F8A3C), 'Fresh avocado green'),
    AccentPreset('blueberry', 'Blueberry', Color(0xFF3B4CC0), 'Deep berry blue'),
    AccentPreset('fig', 'Fig', Color(0xFF8E2C62), 'Jammy plum'),
    AccentPreset('espresso', 'Espresso', Color(0xFF6B4226), 'Roasted brown'),
    AccentPreset('lagoon', 'Lagoon', Color(0xFF0E8C8C), 'Cool teal'),
  ];

  static const canvases = <CanvasTone>[
    CanvasTone('cream', 'Cream', Color(0xFFFBF4E4), Color(0xFF16110C)),
    CanvasTone('linen', 'Linen', Color(0xFFF6F1EA), Color(0xFF131211)),
    CanvasTone('blush', 'Blush', Color(0xFFFCEFEA), Color(0xFF1A1012)),
    CanvasTone('mint', 'Mint', Color(0xFFEFF6EE), Color(0xFF0E1511)),
    CanvasTone('mist', 'Mist', Color(0xFFEEF1F7), Color(0xFF0F1218)),
  ];

  static AccentPreset get defaultAccent => accents.first;
  static CanvasTone get defaultCanvas => canvases.first;

  static CanvasTone canvasById(String? id) => canvases.firstWhere((c) => c.id == id, orElse: () => defaultCanvas);
}

/// Colour helpers that avoid deprecated APIs.
extension ColorX on Color {
  int toArgbInt() {
    int ch(double v) => (v * 255).round() & 0xff;
    return ch(a) << 24 | ch(r) << 16 | ch(g) << 8 | ch(b);
  }

  Color darken([double amount = .1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color lighten([double amount = .1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  /// Readable foreground for this colour as a background.
  Color get onColor => ThemeData.estimateBrightnessForColor(this) == Brightness.dark ? Colors.white : const Color(0xFF22160D);
}
