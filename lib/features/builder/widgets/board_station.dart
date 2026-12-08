import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../data/catalog.dart';
import '../../../painting/food_painters.dart';
import '../../../painting/kitchen_painters.dart';
import '../../../widgets/toast_art.dart';
import '../builder_controller.dart';

/// Cutting board where the toast is assembled. Accepts dragged ingredients.
class BoardStation extends StatelessWidget {
  const BoardStation({super.key, required this.onRejected});

  /// Called when something is dropped/added while not allowed.
  final ValueChanged<String> onRejected;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BuilderController>();
    final gs = context.gs;
    return DragTarget<Ingredient>(
      onWillAcceptWithDetails: (d) => true,
      onAcceptWithDetails: (d) {
        if (c.contains(d.data)) return;
        if (!c.toggle(d.data)) onRejected(c.canTop ? 'Your toast is full — wrap it!' : 'Toast a slice first — tap the toaster.');
      },
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return AspectRatio(
          aspectRatio: .74,
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            return AnimatedScale(
              scale: hovering ? 1.03 : 1,
              duration: const Duration(milliseconds: 200),
              child: Stack(clipBehavior: Clip.none, children: [
                const Positioned.fill(child: CustomPaint(painter: BoardPainter())),
                if (hovering)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(w * .09),
                        border: Border.all(color: gs.accent, width: 3),
                        boxShadow: [BoxShadow(color: gs.accent.withValues(alpha: .35), blurRadius: 24)],
                      ),
                    ),
                  ),
                Positioned(
                  left: w * .1,
                  right: w * .1,
                  top: h * .2,
                  child: c.hasToast
                      ? ToastArt(
                          bread: c.bread,
                          level: c.shade.level,
                          layers: c.layers,
                          topSlice: c.topSlice,
                          animate: true,
                          generation: c.generation,
                        )
                      : _EmptySlot(toasting: c.isToasting),
                ),
                if (c.phase == BuildPhase.wrapped) Positioned.fill(child: _WrapOverlay(key: ValueKey('wrap-${c.generation}'))),
              ]),
            );
          }),
        );
      },
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.toasting});

  final bool toasting;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: ToastArt.aspect,
      child: CustomPaint(
        painter: _DashedSlicePainter(Colors.white.withValues(alpha: .7)),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                toasting ? 'Almost golden…' : 'Your slice\nlands here',
                key: ValueKey(toasting),
                textAlign: TextAlign.center,
                style: GsType.serif(size: 20, color: Colors.white.withValues(alpha: .92)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedSlicePainter extends CustomPainter {
  _DashedSlicePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = slicePath(Offset.zero & size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 14) {
        canvas.drawPath(m.extractPath(d, min(d + 7, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSlicePainter old) => old.color != color;
}

/// Parchment wrap that slides up over the board, then a sticker stamps it.
class _WrapOverlay extends StatelessWidget {
  const _WrapOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      builder: (context, t, _) {
        final paper = Curves.easeOutCubic.transform((t / .55).clamp(0, 1));
        final stamp = Curves.elasticOut.transform(((t - .5) / .5).clamp(0, 1));
        return LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -w * .04,
              right: -w * .04,
              bottom: -h * .02,
              height: h * .8 * paper,
              child: ClipPath(
                clipper: _ZigzagTopClipper(),
                child: CustomPaint(painter: _WrapPaperPainter(gs.accent)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: h * .42,
              child: Center(
                child: Transform.scale(
                  scale: stamp,
                  child: Transform.rotate(
                    angle: -.18,
                    child: Container(
                      width: w * .44,
                      height: w * .44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: gs.accent,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 12, offset: const Offset(0, 6))],
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('Golden', style: GsType.display(size: 18, color: gs.onAccent)),
                            Text('Slice', style: GsType.serif(size: 22, color: gs.onAccent)),
                            const SizedBox(height: 2),
                            Text('WRAPPED', style: GsType.label(size: 8, color: gs.onAccent.withValues(alpha: .8))),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ]);
        });
      },
    );
  }
}

class _ZigzagTopClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const tooth = 14.0;
    final p = Path()..moveTo(0, tooth);
    var x = 0.0;
    var up = true;
    while (x < size.width) {
      x += tooth;
      p.lineTo(min(x, size.width), up ? 0 : tooth);
      up = !up;
    }
    return p
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WrapPaperPainter extends CustomPainter {
  _WrapPaperPainter(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFBF6EC));
    final stripe = Paint()..color = accent.withValues(alpha: .85);
    // Gingham band along the top.
    const sq = 12.0;
    for (var x = 0; x * sq < size.width; x++) {
      for (var y = 0; y < 3; y++) {
        if ((x + y).isEven) canvas.drawRect(Rect.fromLTWH(x * sq, 14 + y * sq, sq, sq), stripe);
      }
    }
    final fold = Paint()
      ..color = Colors.black.withValues(alpha: .06)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(size.width * .2, 60), Offset(size.width * .35, size.height), fold);
    canvas.drawLine(Offset(size.width * .8, 60), Offset(size.width * .66, size.height), fold);
  }

  @override
  bool shouldRepaint(_WrapPaperPainter old) => old.accent != accent;
}
