import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand type: a chunky grotesque for display, an italic serif for the
/// signature accent word, and a friendly sans for body copy.
abstract final class GsType {
  /// Tests switch this off so no font fetching happens.
  static bool useGoogleFonts = true;

  static TextStyle display({double size = 32, FontWeight weight = FontWeight.w800, Color? color, double? height}) {
    final base = TextStyle(fontSize: size, fontWeight: weight, color: color, height: height ?? 1.02, letterSpacing: -size * .035);
    return useGoogleFonts ? GoogleFonts.bricolageGrotesque(textStyle: base) : base;
  }

  static TextStyle serif({double size = 32, Color? color, double? height}) {
    final base = TextStyle(fontSize: size, fontStyle: FontStyle.italic, color: color, height: height ?? 1.0, letterSpacing: -size * .01);
    return useGoogleFonts ? GoogleFonts.instrumentSerif(textStyle: base) : base;
  }

  static TextStyle label({double size = 11, Color? color, FontWeight weight = FontWeight.w700}) {
    final base = TextStyle(fontSize: size, fontWeight: weight, color: color, letterSpacing: size * .16);
    return useGoogleFonts ? GoogleFonts.dmSans(textStyle: base) : base;
  }

  static TextTheme textTheme(TextTheme base) => useGoogleFonts ? GoogleFonts.dmSansTextTheme(base) : base;
}
