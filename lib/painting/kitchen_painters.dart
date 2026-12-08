import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import 'food_painters.dart';

/// Retro two-slot toaster, body tinted with the brand accent.
class ToasterPainter extends CustomPainter {
  const ToasterPainter({
    required this.accent,
    required this.bread,
    required this.lever,
    required this.pop,
    required this.heat,
    required this.phase,
    required this.toastLevel,
    required this.shadeIndex,
  });

  final Color accent;
  final Bread bread;

  /// 0 = up, 1 = pressed down.
  final double lever;

  /// How far the slice sticks out of the slot (0 hidden … 1 fully popped).
  final double pop;

  /// Toasting intensity 0..1 (slot glow, heat waves).
  final double heat;

  /// Free-running phase for heat shimmer.
  final double phase;
  final double toastLevel;
  final int shadeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final body = Rect.fromLTRB(w * .1, h * .40, w * .86, h * .88);
    final rr = RRect.fromRectAndCorners(body,
        topLeft: Radius.circular(w * .2), topRight: Radius.circular(w * .2), bottomLeft: Radius.circular(w * .08), bottomRight: Radius.circular(w * .08));

    // Floor shadow.
    canvas.drawOval(
        Rect.fromCenter(center: Offset(w * .48, h * .95), width: w * .9, height: h * .07),
        Paint()
          ..color = Colors.black.withValues(alpha: .18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));

    // Slice rising from the slot (drawn behind the body).
    if (pop > 0.001) {
      final sw = w * .46, sh = h * .44;
      final top = body.top + h * .04 - pop * h * .30;
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, -h, w, body.top + h * .03));
      canvas.translate(body.center.dx - sw / 2, top);
      SlicePainter(bread: bread, level: toastLevel, shadow: false, glow: heat).paint(canvas, Size(sw, sh));
      canvas.restore();
    }

    // Lever track + handle on the right.
    final track = RRect.fromRectAndRadius(Rect.fromLTWH(body.right - w * .015, body.top + h * .12, w * .05, h * .24), Radius.circular(w * .02));
    canvas.drawRRect(track, Paint()..color = const Color(0xFF2B2523));
    final ly = body.top + h * .12 + lever * h * .17;
    final handle = RRect.fromRectAndRadius(Rect.fromLTWH(body.right - w * .02, ly, w * .14, h * .06), Radius.circular(w * .03));
    canvas.drawRRect(handle.shift(Offset(0, h * .008)), Paint()..color = Colors.black.withValues(alpha: .25));
    canvas.drawRRect(handle,
        Paint()..shader = ui.Gradient.linear(handle.outerRect.topCenter, handle.outerRect.bottomCenter, [const Color(0xFF4A4340), const Color(0xFF1C1918)]));

    // Body.
    canvas.drawRRect(
      rr,
      Paint()..shader = ui.Gradient.linear(body.topLeft, body.bottomRight, [_shift(accent, .12), accent, _shift(accent, -.16)], [0, .45, 1]),
    );
    // Top lip and slot.
    final lip = RRect.fromRectAndRadius(Rect.fromLTWH(body.left + w * .06, body.top + h * .015, body.width - w * .12, h * .05), Radius.circular(h * .025));
    canvas.drawRRect(lip, Paint()..color = _shift(accent, .18).withValues(alpha: .7));
    final slot = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(body.center.dx, body.top + h * .04), width: w * .52, height: h * .022), Radius.circular(h * .011));
    canvas.drawRRect(slot, Paint()..color = Color.lerp(const Color(0xFF1B1412), const Color(0xFFFF7A1A), heat)!);
    if (heat > 0) {
      canvas.drawRRect(
          slot.inflate(h * .012),
          Paint()
            ..color = const Color(0xFFFF8A2A).withValues(alpha: .45 * heat)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      final wave = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w * .012
        ..color = const Color(0xFFFFB066).withValues(alpha: .55 * heat);
      for (var i = 0; i < 3; i++) {
        final x = body.center.dx + (i - 1) * w * .14;
        final p = Path()..moveTo(x, body.top - h * .02);
        for (var k = 1; k <= 4; k++) {
          final y = body.top - h * .02 - k * h * .035;
          p.quadraticBezierTo(x + sin(phase * pi * 2 + i + k) * w * .03, y + h * .017, x, y);
        }
        canvas.drawPath(p, wave);
      }
    }

    // Glossy reflection.
    final refl = RRect.fromRectAndRadius(Rect.fromLTWH(body.left + w * .07, body.top + h * .1, w * .05, body.height * .5), Radius.circular(w * .03));
    canvas.drawRRect(refl, Paint()..color = Colors.white.withValues(alpha: .32));

    // Chrome base band.
    final band = Rect.fromLTWH(body.left, body.bottom - h * .09, body.width, h * .09);
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
        band,
        Paint()
          ..shader =
              ui.Gradient.linear(band.topCenter, band.bottomCenter, [const Color(0xFFF4F4F4), const Color(0xFFB9B9B9), const Color(0xFF8E8E8E)], [0, .5, 1]));
    canvas.restore();

    // Name plate.
    final plate = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(body.left + body.width * .36, body.bottom - h * .17), width: w * .26, height: h * .05), Radius.circular(h * .025));
    canvas.drawRRect(plate, Paint()..color = const Color(0xFFFFF4DC));
    canvas.drawCircle(plate.center - Offset(w * .07, 0), h * .012, Paint()..color = accent);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(plate.center.dx - w * .045, plate.center.dy - h * .005, w * .14, h * .01), Radius.circular(h * .005)),
        Paint()..color = const Color(0xFF8A6D4A));

    // Shade knob.
    final kc = Offset(body.left + body.width * .76, body.bottom - h * .17);
    final kr = w * .07;
    canvas.drawCircle(kc + Offset(0, h * .008), kr, Paint()..color = Colors.black.withValues(alpha: .25));
    canvas.drawCircle(
        kc,
        kr,
        Paint()
          ..shader = ui.Gradient.radial(kc - Offset(kr * .3, kr * .3), kr * 1.2, [Colors.white, const Color(0xFFC9C9C9), const Color(0xFF8B8B8B)], [0, .6, 1]));
    final ang = -pi * .75 + shadeIndex * pi * .75;
    canvas.drawLine(
        kc,
        kc + Offset(cos(ang), sin(ang)) * kr * .75,
        Paint()
          ..color = const Color(0xFF2B2523)
          ..strokeWidth = w * .016
          ..strokeCap = StrokeCap.round);
    for (var i = 0; i < 3; i++) {
      final a = -pi * .75 + i * pi * .75;
      canvas.drawCircle(
          kc + Offset(cos(a), sin(a)) * kr * 1.35, w * .008, Paint()..color = i == shadeIndex ? const Color(0xFFFFF4DC) : Colors.black.withValues(alpha: .3));
    }

    // Feet.
    final foot = Paint()..color = const Color(0xFF2B2523);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(body.left + w * .08, body.bottom - h * .005, w * .12, h * .035), Radius.circular(h * .015)), foot);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(body.right - w * .2, body.bottom - h * .005, w * .12, h * .035), Radius.circular(h * .015)), foot);
  }

  Color _shift(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(ToasterPainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.lever != lever ||
      oldDelegate.pop != pop ||
      oldDelegate.heat != heat ||
      oldDelegate.phase != phase ||
      oldDelegate.toastLevel != toastLevel ||
      oldDelegate.shadeIndex != shadeIndex ||
      oldDelegate.bread != bread;
}

/// Wooden cutting board with a hanging hole.
class BoardPainter extends CustomPainter {
  const BoardPainter({this.dark = false});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(w * .09));
    final hole = Path()..addOval(Rect.fromCircle(center: Offset(w / 2, h * .065), radius: w * .055));
    final shape = Path.combine(PathOperation.difference, Path()..addRRect(r), hole);
    canvas.drawShadow(shape.shift(Offset(0, h * .01)), Colors.black, w * .04, false);
    // Edge (thickness).
    canvas.drawPath(shape.shift(Offset(0, h * .012)), Paint()..color = const Color(0xFF8A5426));
    canvas.drawPath(
      shape,
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, h), [const Color(0xFFD9A066), const Color(0xFFC6874B), const Color(0xFFB57638)], [0, .5, 1]),
    );
    canvas.save();
    canvas.clipPath(shape);
    final grain = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .006;
    final rnd = Random(12);
    for (var i = 0; i < 26; i++) {
      final x = rnd.nextDouble() * w;
      final p = Path()..moveTo(x, -10);
      var cx = x;
      for (var y = 0.0; y < h + 20; y += h / 6) {
        final nx = cx + (rnd.nextDouble() - .5) * w * .05;
        p.quadraticBezierTo(cx + (rnd.nextDouble() - .5) * w * .06, y + h / 12, nx, y + h / 6);
        cx = nx;
      }
      grain.color = (i.isEven ? const Color(0xFF8E5728) : const Color(0xFFE8B57F)).withValues(alpha: .16 + rnd.nextDouble() * .12);
      canvas.drawPath(p, grain);
    }
    canvas.restore();
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .01
        ..color = Colors.white.withValues(alpha: .18),
    );
    canvas.drawPath(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * .01
          ..color = const Color(0xFF8A5426));
  }

  @override
  bool shouldRepaint(BoardPainter oldDelegate) => oldDelegate.dark != dark;
}

/// Butter knife; the handle takes the brand accent.
class KnifePainter extends CustomPainter {
  const KnifePainter(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final blade = Path()
      ..moveTo(0, h * .5)
      ..quadraticBezierTo(w * .02, h * .12, w * .16, h * .2)
      ..lineTo(w * .56, h * .34)
      ..lineTo(w * .56, h * .66)
      ..lineTo(w * .1, h * .8)
      ..quadraticBezierTo(w * .0, h * .8, 0, h * .5)
      ..close();
    canvas.drawShadow(blade, Colors.black, 4, false);
    canvas.drawPath(
        blade, Paint()..shader = ui.Gradient.linear(Offset(0, 0), Offset(0, h), [Colors.white, const Color(0xFFBFC3C7), const Color(0xFF8D9297)], [0, .5, 1]));
    final handle = RRect.fromRectAndRadius(Rect.fromLTWH(w * .52, h * .22, w * .48, h * .56), Radius.circular(h * .28));
    canvas.drawRRect(
        handle,
        Paint()
          ..shader = ui.Gradient.linear(handle.outerRect.topCenter, handle.outerRect.bottomCenter,
              [Color.lerp(accent, Colors.white, .25)!, accent, Color.lerp(accent, Colors.black, .25)!], [0, .5, 1]));
    for (final x in [.68, .86]) {
      canvas.drawCircle(Offset(w * x, h * .5), h * .07, Paint()..color = const Color(0xFFE6E6E6));
    }
  }

  @override
  bool shouldRepaint(KnifePainter oldDelegate) => oldDelegate.accent != accent;
}

/// Butter dish (left of the board on wide layouts).
class ButterDishPainter extends CustomPainter {
  const ButterDishPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final plate = Rect.fromCenter(center: Offset(w / 2, h * .7), width: w * .95, height: h * .4);
    canvas.drawOval(
        plate.shift(Offset(0, h * .04)),
        Paint()
          ..color = Colors.black.withValues(alpha: .15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawOval(plate, Paint()..color = const Color(0xFFF4F1EC));
    canvas.drawOval(plate.deflate(w * .08), Paint()..color = const Color(0xFFE6E1D9));
    IngredientIconPainter('butter').paint(canvas, Size(w, h * .95));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
