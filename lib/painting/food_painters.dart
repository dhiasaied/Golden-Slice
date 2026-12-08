import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/catalog.dart';

// ---------------------------------------------------------------------------
// Geometry helpers
// ---------------------------------------------------------------------------

/// Classic sandwich-loaf silhouette inside [r].
Path slicePath(Rect r) {
  final l = r.left, t = r.top, w = r.width, h = r.height;
  return Path()
    ..moveTo(l + w * .08, t + h * .30)
    ..cubicTo(l - w * .03, t + h * .22, l - w * .01, t + h * .02, l + w * .25, t + h * .02)
    ..cubicTo(l + w * .40, t + h * .02, l + w * .44, t + h * .06, l + w * .5, t + h * .06)
    ..cubicTo(l + w * .56, t + h * .06, l + w * .60, t + h * .02, l + w * .75, t + h * .02)
    ..cubicTo(l + w * 1.01, t + h * .02, l + w * 1.03, t + h * .22, l + w * .92, t + h * .30)
    ..lineTo(l + w * .92, t + h * .92)
    ..quadraticBezierTo(l + w * .92, t + h, l + w * .84, t + h)
    ..lineTo(l + w * .16, t + h)
    ..quadraticBezierTo(l + w * .08, t + h, l + w * .08, t + h * .92)
    ..close();
}

/// Area of the slice where toppings sit.
Rect crumbRect(Rect slice) => Rect.fromLTRB(
      slice.left + slice.width * .17,
      slice.top + slice.height * .17,
      slice.right - slice.width * .17,
      slice.bottom - slice.height * .09,
    );

Path _scaled(Path p, Offset center, double sx, double sy) {
  final m = Matrix4.identity()
    ..translate(center.dx, center.dy)
    ..scale(sx, sy)
    ..translate(-center.dx, -center.dy);
  return p.transform(m.storage);
}

/// Irregular organic blob (jam puddles, egg whites, spreads).
Path blob(Offset c, double r, int seed, {double wobble = .12, int lobes = 6, double squash = .94}) {
  final rnd = Random(seed);
  final ph = List.generate(3, (_) => rnd.nextDouble() * pi * 2);
  final path = Path();
  const n = 72;
  for (var i = 0; i <= n; i++) {
    final a = i / n * pi * 2;
    final k = 1 + wobble * (.55 * sin(lobes * a + ph[0]) + .3 * sin((lobes - 2) * a + ph[1]) + .25 * sin(2 * a + ph[2]));
    final pt = c + Offset(cos(a) * r * k, sin(a) * r * k * squash);
    i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  return path..close();
}

/// Maps a 0..1 toast level onto crumb colours: raw → golden → bold.
Color toastedCrumb(Bread bread, double level) {
  const golden = Color(0xFFE59D3E);
  const bold = Color(0xFFB0662C);
  final g = Color.lerp(bread.crumb, golden, bread.id == 'rye' ? .25 : .9)!;
  final d = Color.lerp(bread.crumb, bold, bread.id == 'rye' ? .55 : 1)!;
  if (level <= .6) return Color.lerp(bread.crumb, g, level / .6)!;
  return Color.lerp(g, d, (level - .6) / .4)!;
}

Color toastedCrust(Bread bread, double level) => Color.lerp(bread.crust, const Color(0xFF6B3615), (level * .55).clamp(0, 1))!;

// ---------------------------------------------------------------------------
// Bread slice
// ---------------------------------------------------------------------------

class SlicePainter extends CustomPainter {
  const SlicePainter({required this.bread, required this.level, this.shadow = true, this.glow = 0});

  final Bread bread;

  /// 0 = raw bread, 1 = bold toast.
  final double level;
  final bool shadow;

  /// Extra warm glow (used while toasting).
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final path = slicePath(r);
    if (shadow) {
      canvas.drawShadow(path.shift(Offset(0, size.height * .015)), Colors.black.withValues(alpha: .55), size.width * .03, false);
    }
    final crust = toastedCrust(bread, level);
    final crumb = toastedCrumb(bread, level);

    canvas.drawPath(
      path,
      Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [crust.lighten(.06), crust, crust.darken(.08)], [0, .5, 1]),
    );

    final inner = _scaled(path, r.center + Offset(0, size.height * .02), .86, .87);
    final edgeCol = Color.lerp(crumb, crust, .55)!;
    canvas.drawPath(
      inner,
      Paint()
        ..shader = ui.Gradient.radial(
          r.center + Offset(-size.width * .06, size.height * .02),
          size.width * .62,
          [crumb.lighten(.06), crumb, edgeCol],
          [0, .62, 1],
        ),
    );

    // Pores and texture.
    canvas.save();
    canvas.clipPath(inner);
    final rnd = Random(bread.id.hashCode);
    final pore = Paint();
    for (var i = 0; i < 140; i++) {
      final p = Offset(r.left + rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height);
      final dark = rnd.nextBool();
      pore.color = (dark ? crumb.darken(.10) : crumb.lighten(.07)).withValues(alpha: .55);
      canvas.drawOval(
          Rect.fromCenter(center: p, width: size.width * (.008 + rnd.nextDouble() * .022), height: size.width * (.006 + rnd.nextDouble() * .012)), pore);
    }
    if (bread.seeded) {
      final seed = Paint();
      for (var i = 0; i < 46; i++) {
        final p = Offset(r.left + rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height);
        seed.color = [const Color(0xFF5B3A1F), const Color(0xFFE9D8A6), const Color(0xFF3B2A1C)][i % 3];
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(rnd.nextDouble() * pi);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: size.width * .03, height: size.width * .014), seed);
        canvas.restore();
      }
    }
    if (glow > 0) {
      canvas.drawPath(inner, Paint()..color = const Color(0xFFFF8A1F).withValues(alpha: .18 * glow));
    }
    canvas.restore();

    // Crust rim highlight.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .012
        ..color = Colors.white.withValues(alpha: .14),
    );
  }

  @override
  bool shouldRepaint(SlicePainter oldDelegate) =>
      oldDelegate.bread != bread || oldDelegate.level != level || oldDelegate.glow != glow || oldDelegate.shadow != shadow;
}

// ---------------------------------------------------------------------------
// Toppings, drawn inside the crumb area of a slice of [size]
// ---------------------------------------------------------------------------

class LayerPainter extends CustomPainter {
  const LayerPainter(this.ingredient, {this.progress = 1, this.seed = 0});

  final Ingredient ingredient;

  /// Used by butter (spreading) and honey (drizzling).
  final double progress;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final cr = crumbRect(Offset.zero & size);
    final u = cr.shortestSide;
    final c = cr.center;
    paintTopping(canvas, ingredient.id, c, u, progress: progress, seed: seed);
  }

  @override
  bool shouldRepaint(LayerPainter oldDelegate) => oldDelegate.ingredient != ingredient || oldDelegate.progress != progress || oldDelegate.seed != seed;
}

/// Paints [id] centred on [c] at unit size [u] (the crumb width).
void paintTopping(Canvas canvas, String id, Offset c, double u, {double progress = 1, int seed = 0}) {
  switch (id) {
    case 'butter':
      _butter(canvas, c, u, progress, seed);
    case 'jam':
      _jam(canvas, c, u, seed);
    case 'cheese':
      _ricotta(canvas, c, u, seed);
    case 'avocado':
      _avocado(canvas, c, u);
    case 'egg':
      _egg(canvas, c, u, seed);
    case 'salmon':
      _salmon(canvas, c, u);
    case 'banana':
      _banana(canvas, c, u);
    case 'berries':
      _berries(canvas, c, u);
    case 'strawberry':
      _strawberries(canvas, c, u);
    case 'honey':
      _honey(canvas, c, u, progress);
    case 'chili':
      _chili(canvas, c, u, seed);
  }
}

Paint _fill(Color c) => Paint()..color = c;

void _soft(Canvas canvas, Path p, double u) => canvas.drawShadow(p, Colors.black.withValues(alpha: .35), u * .02, false);

void _butter(Canvas canvas, Offset c, double u, double p, int seed) {
  final spread = blob(c, u * (.12 + .22 * p), 3 + seed, wobble: .12, lobes: 7);
  canvas.drawPath(
    spread,
    Paint()..shader = ui.Gradient.radial(c, u * .45, [const Color(0xFFFFEDA8).withValues(alpha: .8), const Color(0xFFF6C94A).withValues(alpha: .22)]),
  );
  // A melting pat in the middle.
  final s = u * (.24 - .08 * p);
  canvas.save();
  canvas.translate(c.dx, c.dy - u * .02);
  canvas.rotate(-.18);
  final top = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s * .8), Radius.circular(s * .2));
  canvas.drawRRect(top.shift(Offset(0, s * .12)), _fill(const Color(0xFFE9BF4C)));
  canvas.drawRRect(top, _fill(const Color(0xFFFFF0B4)));
  canvas.drawOval(Rect.fromCenter(center: Offset(-s * .18, -s * .16), width: s * .32, height: s * .12), _fill(Colors.white.withValues(alpha: .7)));
  canvas.restore();
}

void _jam(Canvas canvas, Offset c, double u, int seed) {
  final p = blob(c, u * .37, 11 + seed, wobble: .14);
  canvas.drawPath(
    p,
    Paint()
      ..shader =
          ui.Gradient.radial(c - Offset(u * .05, u * .05), u * .42, [const Color(0xFFEF4A5E), const Color(0xFFC8102E), const Color(0xFF9E0B22)], [0, .7, 1]),
  );
  final rnd = Random(5 + seed);
  for (var i = 0; i < 26; i++) {
    final a = rnd.nextDouble() * pi * 2, d = rnd.nextDouble() * u * .3;
    canvas.drawCircle(c + Offset(cos(a) * d, sin(a) * d), u * .009, _fill(const Color(0xFF7A0717).withValues(alpha: .8)));
  }
  final hl = _fill(Colors.white.withValues(alpha: .38));
  canvas.drawOval(Rect.fromCenter(center: c + Offset(-u * .14, -u * .16), width: u * .14, height: u * .05), hl);
  canvas.drawOval(Rect.fromCenter(center: c + Offset(u * .16, u * .08), width: u * .07, height: u * .03), hl);
}

void _ricotta(Canvas canvas, Offset c, double u, int seed) {
  final p = blob(c, u * .38, 21 + seed, wobble: .09, lobes: 8);
  _soft(canvas, p, u * .5);
  canvas.drawPath(p, Paint()..shader = ui.Gradient.radial(c, u * .4, [const Color(0xFFFFFDF6), const Color(0xFFF1E7D5)]));
  final swirl = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = u * .014
    ..color = const Color(0xFFE2D3B8);
  for (var i = 0; i < 4; i++) {
    canvas.drawArc(
        Rect.fromCircle(center: c + Offset((i - 1.5) * u * .08, (i.isEven ? -1 : 1) * u * .06), radius: u * (.08 + i * .02)), i * 1.3, 2.2, false, swirl);
  }
  for (final o in [Offset(-.12, .1), Offset(.14, -.12), Offset(.05, .16), Offset(-.18, -.08)]) {
    canvas.drawCircle(c + o * u, u * .022, _fill(const Color(0xFFC9B03A).withValues(alpha: .55)));
  }
}

void _avocado(Canvas canvas, Offset c, double u) {
  for (var k = 0; k < 5; k++) {
    final ctr = c + Offset((k - 2) * u * .115, ((k - 2).abs() * u * .025) - u * .02);
    canvas.save();
    canvas.translate(ctr.dx, ctr.dy);
    canvas.rotate((k - 2) * .16 + .25);
    final rect = Rect.fromCenter(center: Offset.zero, width: u * .15, height: u * .58);
    final path = Path()..addOval(rect);
    _soft(canvas, path, u * .6);
    canvas.drawOval(rect, _fill(const Color(0xFF3E5B1F)));
    canvas.drawOval(
      rect.deflate(u * .012),
      Paint()
        ..shader =
            ui.Gradient.linear(rect.centerLeft, rect.centerRight, [const Color(0xFFEFF2B4), const Color(0xFFBCD65F), const Color(0xFF76A12F)], [0, .45, 1]),
    );
    canvas.drawOval(Rect.fromCenter(center: Offset(-u * .03, -u * .12), width: u * .03, height: u * .16), _fill(Colors.white.withValues(alpha: .35)));
    canvas.restore();
  }
}

void _eggShape(Canvas canvas, Offset c, double u, int seed, {bool shadow = true}) {
  final white = blob(c + Offset(u * .02, 0), u * .31, 31 + seed, wobble: .16, lobes: 5);
  if (shadow) _soft(canvas, white, u);
  canvas.drawPath(white, _fill(const Color(0xFFFFFDF6)));
  canvas.drawPath(
    white,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * .022
      ..color = const Color(0xFFE3B66A).withValues(alpha: .7),
  );
  final yc = c + Offset(-u * .02, -u * .02);
  canvas.drawCircle(yc + Offset(0, u * .015), u * .12, _fill(const Color(0xFFDA7C08).withValues(alpha: .5)));
  canvas.drawCircle(
      yc, u * .12, Paint()..shader = ui.Gradient.radial(yc - Offset(u * .03, u * .03), u * .14, [const Color(0xFFFFCF4A), const Color(0xFFF59A12)]));
  canvas.drawOval(Rect.fromCenter(center: yc + Offset(-u * .04, -u * .045), width: u * .06, height: u * .035), _fill(Colors.white.withValues(alpha: .75)));
}

void _egg(Canvas canvas, Offset c, double u, int seed) {
  _eggShape(canvas, c, u, seed);
  final rnd = Random(77);
  for (var i = 0; i < 10; i++) {
    canvas.drawCircle(c + Offset((rnd.nextDouble() - .5) * u * .4, (rnd.nextDouble() - .5) * u * .4), u * .006, _fill(const Color(0xFF2B2018)));
  }
}

void _salmon(Canvas canvas, Offset c, double u) {
  for (var k = 0; k < 3; k++) {
    final y = c.dy + (k - 1) * u * .19;
    final path = Path()..moveTo(c.dx - u * .32, y + u * .03);
    for (var i = 1; i <= 4; i++) {
      final x = c.dx - u * .32 + i * u * .16;
      path.quadraticBezierTo(x - u * .08, y + (i.isEven ? u * .07 : -u * .07), x, y + (k.isEven ? -u * .02 : u * .02));
    }
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = u * .14;
    canvas.drawShadow(path, Colors.black.withValues(alpha: .25), u * .02, false);
    canvas.drawPath(path, base..color = const Color(0xFFF27F52));
    canvas.drawPath(
        path.shift(Offset(0, -u * .02)),
        base
          ..strokeWidth = u * .08
          ..color = const Color(0xFFFF9C73));
    canvas.drawPath(
        path.shift(Offset(0, -u * .035)),
        base
          ..strokeWidth = u * .012
          ..color = Colors.white.withValues(alpha: .55));
  }
  final dill = Paint()
    ..color = const Color(0xFF4E7D33)
    ..strokeWidth = u * .008
    ..strokeCap = StrokeCap.round;
  final rnd = Random(9);
  for (var i = 0; i < 12; i++) {
    final p = c + Offset((rnd.nextDouble() - .5) * u * .6, (rnd.nextDouble() - .5) * u * .55);
    canvas.drawLine(p, p + Offset(u * .03, -u * .02), dill);
  }
}

void _coin(Canvas canvas, Offset p, double r) {
  canvas.drawCircle(p + Offset(0, r * .12), r, _fill(Colors.black.withValues(alpha: .12)));
  canvas.drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p, r, [const Color(0xFFFFF4C8), const Color(0xFFEBCB78)]));
  canvas.drawCircle(
    p,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .16
      ..color = const Color(0xFFC9A24A),
  );
  for (var i = 0; i < 5; i++) {
    final a = i / 5 * pi * 2;
    canvas.drawCircle(p + Offset(cos(a), sin(a)) * r * .28, r * .07, _fill(const Color(0xFF94733A)));
  }
}

void _banana(Canvas canvas, Offset c, double u) {
  for (var i = 0; i < 6; i++) {
    final a = i / 6 * pi * 2 + .3;
    _coin(canvas, c + Offset(cos(a) * u * .24, sin(a) * u * .22), u * .09);
  }
  _coin(canvas, c, u * .09);
}

void _berry(Canvas canvas, Offset p, double r) {
  canvas.drawCircle(p + Offset(0, r * .2), r, _fill(Colors.black.withValues(alpha: .22)));
  canvas.drawCircle(
      p,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
            p - Offset(r * .35, r * .35), r * 1.3, [const Color(0xFF7084D6), const Color(0xFF2B3380), const Color(0xFF151A47)], [0, .55, 1]));
  final crown = Paint()
    ..color = const Color(0xFF0D1030)
    ..strokeWidth = r * .16
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < 5; i++) {
    final a = i / 5 * pi * 2;
    canvas.drawLine(p, p + Offset(cos(a), sin(a)) * r * .28, crown);
  }
  canvas.drawCircle(p - Offset(r * .4, r * .42), r * .16, _fill(Colors.white.withValues(alpha: .55)));
}

void _berries(Canvas canvas, Offset c, double u) {
  const n = 10;
  for (var i = 0; i < n; i++) {
    final a = i / n * pi * 2;
    _berry(canvas, c + Offset(cos(a) * u * .31, sin(a) * u * .29), u * .052);
  }
}

Path _strawberryHalf(double s) => Path()
  ..moveTo(0, s * .55)
  ..cubicTo(-s * .62, s * .12, -s * .5, -s * .52, 0, -s * .42)
  ..cubicTo(s * .5, -s * .52, s * .62, s * .12, 0, s * .55)
  ..close();

void _strawberries(Canvas canvas, Offset c, double u) {
  final s = u * .2;
  for (var i = 0; i < 6; i++) {
    final a = i / 6 * pi * 2 + .5;
    final p = c + Offset(cos(a) * u * .22, sin(a) * u * .21);
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(a + pi / 2);
    final outer = _strawberryHalf(s);
    _soft(canvas, outer, u * .5);
    canvas.drawPath(outer, _fill(const Color(0xFFD8202F)));
    canvas.drawPath(_scaled(outer, Offset.zero, .74, .74), _fill(const Color(0xFFF2737F)));
    canvas.drawPath(_scaled(outer, Offset(0, s * .05), .3, .62), _fill(const Color(0xFFFCD3D6)));
    canvas.restore();
  }
}

void _honey(Canvas canvas, Offset c, double u, double progress) {
  final path = Path()..moveTo(c.dx - u * .38, c.dy - u * .34);
  var left = true;
  for (var i = 0; i < 6; i++) {
    final y = c.dy - u * .34 + (i + 1) * u * .12;
    final x = left ? c.dx + u * .38 : c.dx - u * .38;
    path.quadraticBezierTo(c.dx, y - u * .1, x, y);
    left = !left;
  }
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (s, m) => s + m.length);
  var remain = total * progress.clamp(0, 1);
  final drawn = Path();
  for (final m in metrics) {
    final take = min(remain, m.length);
    drawn.addPath(m.extractPath(0, take), Offset.zero);
    remain -= take;
    if (remain <= 0) break;
  }
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawPath(
      drawn.shift(Offset(0, u * .01)),
      stroke
        ..strokeWidth = u * .045
        ..color = const Color(0xFFB86F05).withValues(alpha: .35));
  canvas.drawPath(
      drawn,
      stroke
        ..strokeWidth = u * .036
        ..color = const Color(0xFFF2A61C).withValues(alpha: .9));
  canvas.drawPath(
      drawn.shift(Offset(-u * .006, -u * .008)),
      stroke
        ..strokeWidth = u * .011
        ..color = const Color(0xFFFFE7A1).withValues(alpha: .9));
}

void _chili(Canvas canvas, Offset c, double u, int seed) {
  final rnd = Random(41 + seed);
  for (var i = 0; i < 28; i++) {
    final a = rnd.nextDouble() * pi * 2, d = sqrt(rnd.nextDouble()) * u * .4;
    final p = c + Offset(cos(a) * d, sin(a) * d * .95);
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(rnd.nextDouble() * pi);
    if (i % 4 == 0) {
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: u * .018, height: u * .012), _fill(const Color(0xFFF2D27A)));
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: u * .035, height: u * .02), Radius.circular(u * .006)),
        _fill(i.isEven ? const Color(0xFFD12A1E) : const Color(0xFF9E1B12)),
      );
    }
    canvas.restore();
  }
}

// ---------------------------------------------------------------------------
// Tray icons (standalone ingredient illustrations)
// ---------------------------------------------------------------------------

class IngredientIconPainter extends CustomPainter {
  const IngredientIconPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = size.center(Offset.zero);
    switch (id) {
      case 'butter':
        canvas.drawOval(Rect.fromCenter(center: c + Offset(0, s * .2), width: s * .9, height: s * .3), _fill(const Color(0xFFECEAE6)));
        final front = Rect.fromLTWH(c.dx - s * .3, c.dy - s * .02, s * .5, s * .24);
        canvas.drawRRect(RRect.fromRectAndRadius(front, Radius.circular(s * .04)), _fill(const Color(0xFFF2C94C)));
        final top = Path()
          ..moveTo(front.left, front.top)
          ..lineTo(front.left + s * .14, front.top - s * .14)
          ..lineTo(front.right + s * .14, front.top - s * .14)
          ..lineTo(front.right, front.top)
          ..close();
        canvas.drawPath(top, _fill(const Color(0xFFFFE79A)));
        final side = Path()
          ..moveTo(front.right, front.top)
          ..lineTo(front.right + s * .14, front.top - s * .14)
          ..lineTo(front.right + s * .14, front.bottom - s * .14)
          ..lineTo(front.right, front.bottom)
          ..close();
        canvas.drawPath(side, _fill(const Color(0xFFDDB03A)));
      case 'jam':
        _jar(canvas, c, s, const Color(0xFFC8102E), const Color(0xFFE23744));
      case 'honey':
        final body = Rect.fromCenter(center: c + Offset(0, s * .08), width: s * .62, height: s * .58);
        canvas.drawOval(
            body, Paint()..shader = ui.Gradient.radial(body.center - Offset(s * .1, s * .1), s * .4, [const Color(0xFFFFC94A), const Color(0xFFE08E0B)]));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c - Offset(0, s * .22), width: s * .44, height: s * .12), Radius.circular(s * .04)),
            _fill(const Color(0xFFB36A06)));
        canvas.drawPath(blob(c - Offset(s * .05, s * .12), s * .08, 4, wobble: .2), _fill(const Color(0xFFFFB627)));
        canvas.drawOval(
            Rect.fromCenter(center: body.center - Offset(s * .14, s * .1), width: s * .1, height: s * .18), _fill(Colors.white.withValues(alpha: .45)));
      case 'cheese':
        final bowl = Path()
          ..moveTo(c.dx - s * .4, c.dy)
          ..quadraticBezierTo(c.dx, c.dy + s * .55, c.dx + s * .4, c.dy)
          ..close();
        canvas.drawPath(blob(c - Offset(0, s * .02), s * .26, 3, wobble: .14, squash: .6), _fill(const Color(0xFFFFFBF2)));
        canvas.drawPath(bowl, _fill(const Color(0xFF9FB7C9)));
        canvas.drawLine(
            Offset(c.dx - s * .4, c.dy),
            Offset(c.dx + s * .4, c.dy),
            Paint()
              ..color = const Color(0xFF7D97AB)
              ..strokeWidth = s * .04
              ..strokeCap = StrokeCap.round);
      case 'avocado':
        final outer = Path()
          ..moveTo(c.dx, c.dy - s * .42)
          ..cubicTo(c.dx + s * .22, c.dy - s * .42, c.dx + s * .2, c.dy - s * .1, c.dx + s * .32, c.dy + s * .12)
          ..cubicTo(c.dx + s * .42, c.dy + s * .42, c.dx - s * .42, c.dy + s * .42, c.dx - s * .32, c.dy + s * .12)
          ..cubicTo(c.dx - s * .2, c.dy - s * .1, c.dx - s * .22, c.dy - s * .42, c.dx, c.dy - s * .42)
          ..close();
        canvas.drawPath(outer, _fill(const Color(0xFF34501A)));
        canvas.drawPath(_scaled(outer, c, .84, .86),
            Paint()..shader = ui.Gradient.radial(c + Offset(0, s * .1), s * .4, [const Color(0xFFEFF2B4), const Color(0xFF9CC44A)]));
        canvas.drawCircle(c + Offset(0, s * .13), s * .13,
            Paint()..shader = ui.Gradient.radial(c + Offset(-s * .04, s * .09), s * .16, [const Color(0xFFB07B47), const Color(0xFF6E4320)]));
      case 'egg':
        _eggShape(canvas, c, s * 1.25, 2, shadow: false);
      case 'salmon':
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(-.35);
        final f = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s * .8, height: s * .42), Radius.circular(s * .2));
        canvas.drawRRect(
            f, Paint()..shader = ui.Gradient.linear(f.outerRect.topCenter, f.outerRect.bottomCenter, [const Color(0xFFFFA27A), const Color(0xFFEE6E3E)]));
        final stripe = Paint()
          ..color = Colors.white.withValues(alpha: .7)
          ..strokeWidth = s * .03
          ..strokeCap = StrokeCap.round;
        for (var i = -2; i <= 2; i++) {
          canvas.drawLine(Offset(i * s * .13 - s * .04, -s * .15), Offset(i * s * .13 + s * .04, s * .15), stripe);
        }
        canvas.restore();
      case 'banana':
        final arc = Path()
          ..moveTo(c.dx - s * .36, c.dy - s * .2)
          ..quadraticBezierTo(c.dx - s * .1, c.dy + s * .42, c.dx + s * .38, c.dy - s * .12);
        final st = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
            arc,
            st
              ..strokeWidth = s * .24
              ..color = const Color(0xFFE3B92E));
        canvas.drawPath(
            arc.shift(Offset(0, -s * .03)),
            st
              ..strokeWidth = s * .14
              ..color = const Color(0xFFFBDE63));
        canvas.drawCircle(Offset(c.dx - s * .36, c.dy - s * .2), s * .05, _fill(const Color(0xFF5B4120)));
        canvas.drawCircle(Offset(c.dx + s * .38, c.dy - s * .12), s * .04, _fill(const Color(0xFF5B4120)));
      case 'berries':
        _berry(canvas, c + Offset(-s * .16, s * .1), s * .2);
        _berry(canvas, c + Offset(s * .18, s * .12), s * .19);
        _berry(canvas, c + Offset(0, -s * .15), s * .2);
      case 'strawberry':
        final body = Path()
          ..moveTo(c.dx, c.dy + s * .42)
          ..cubicTo(c.dx - s * .46, c.dy + s * .1, c.dx - s * .38, c.dy - s * .3, c.dx, c.dy - s * .24)
          ..cubicTo(c.dx + s * .38, c.dy - s * .3, c.dx + s * .46, c.dy + s * .1, c.dx, c.dy + s * .42)
          ..close();
        canvas.drawPath(body, Paint()..shader = ui.Gradient.radial(c - Offset(s * .1, s * .05), s * .5, [const Color(0xFFFF5A64), const Color(0xFFC81627)]));
        final rnd = Random(3);
        for (var i = 0; i < 12; i++) {
          canvas.drawOval(
              Rect.fromCenter(center: c + Offset((rnd.nextDouble() - .5) * s * .5, (rnd.nextDouble() - .3) * s * .5), width: s * .035, height: s * .05),
              _fill(const Color(0xFFFFE08A)));
        }
        final leaf = _fill(const Color(0xFF3F8A2E));
        for (var i = -2; i <= 2; i++) {
          canvas.save();
          canvas.translate(c.dx, c.dy - s * .26);
          canvas.rotate(i * .45);
          canvas.drawOval(Rect.fromCenter(center: Offset(0, -s * .06), width: s * .1, height: s * .2), leaf);
          canvas.restore();
        }
      case 'chili':
        final pod = Path()
          ..moveTo(c.dx - s * .26, c.dy - s * .22)
          ..quadraticBezierTo(c.dx + s * .44, c.dy - s * .12, c.dx + s * .2, c.dy + s * .4);
        final st = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
            pod,
            st
              ..strokeWidth = s * .2
              ..color = const Color(0xFFC21E12));
        canvas.drawPath(
            pod.shift(Offset(-s * .02, -s * .03)),
            st
              ..strokeWidth = s * .06
              ..color = const Color(0xFFFF6A50));
        canvas.drawLine(
            Offset(c.dx - s * .26, c.dy - s * .22),
            Offset(c.dx - s * .38, c.dy - s * .36),
            Paint()
              ..color = const Color(0xFF3F8A2E)
              ..strokeWidth = s * .08
              ..strokeCap = StrokeCap.round);
    }
  }

  void _jar(Canvas canvas, Offset c, double s, Color fill, Color light) {
    final body = RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(0, s * .08), width: s * .6, height: s * .62), Radius.circular(s * .14));
    canvas.drawRRect(
        body, Paint()..shader = ui.Gradient.linear(body.outerRect.centerLeft, body.outerRect.centerRight, [light, fill, fill.darken(.08)], [0, .5, 1]));
    final lid = Rect.fromCenter(center: c - Offset(0, s * .28), width: s * .66, height: s * .16);
    canvas.drawRRect(RRect.fromRectAndRadius(lid, Radius.circular(s * .04)), _fill(Colors.white));
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(lid, Radius.circular(s * .04)));
    final sq = s * .08;
    for (var x = 0; x < 9; x++) {
      for (var y = 0; y < 2; y++) {
        if ((x + y).isEven) canvas.drawRect(Rect.fromLTWH(lid.left + x * sq, lid.top + y * sq, sq, sq), _fill(fill.withValues(alpha: .85)));
      }
    }
    canvas.restore();
    canvas.drawOval(Rect.fromCenter(center: c + Offset(0, s * .1), width: s * .34, height: s * .22), _fill(const Color(0xFFFFF5E1)));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c + Offset(-s * .2, s * .05), width: s * .06, height: s * .3), Radius.circular(s * .03)),
        _fill(Colors.white.withValues(alpha: .35)));
  }

  @override
  bool shouldRepaint(IngredientIconPainter oldDelegate) => oldDelegate.id != id;
}

extension on Color {
  Color darken(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color lighten(double amount) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
