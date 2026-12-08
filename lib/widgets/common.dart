import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/palettes.dart';
import '../core/theme/tokens.dart';
import '../core/theme/typography.dart';
import '../data/catalog.dart';

/// Diner checkerboard backdrop that follows the theme.
class CheckerBackground extends StatelessWidget {
  const CheckerBackground({super.key, required this.child, this.tile = 30, this.fade = true});

  final Widget child;
  final double tile;
  final bool fade;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return DecoratedBox(
      decoration: BoxDecoration(color: gs.canvas),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (gs.showChecker)
            RepaintBoundary(
              child: CustomPaint(painter: _CheckerPainter(gs.checker, tile)),
            ),
          if (gs.showChecker && fade)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -.2),
                  radius: 1.05,
                  colors: [gs.canvas.withValues(alpha: .92), gs.canvas.withValues(alpha: .25)],
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  _CheckerPainter(this.color, this.tile);

  final Color color;
  final double tile;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var y = 0; y * tile < size.height; y++) {
      for (var x = 0; x * tile < size.width; x++) {
        if ((x + y).isEven) canvas.drawRect(Rect.fromLTWH(x * tile, y * tile, tile, tile), p);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) => old.color != color || old.tile != tile;
}

/// Scales down while pressed, with a light haptic.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .95, this.haptic = true, this.semanticLabel});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.haptic) HapticFeedback.selectionClick();
                  widget.onTap!();
                },
          child: AnimatedScale(
            scale: _down ? widget.scale : 1,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Glossy pill button in the accent colour (or quiet secondary style).
class GsButton extends StatelessWidget {
  const GsButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.secondary = false,
    this.expand = false,
    this.compact = false,
    this.trailing,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool secondary;
  final bool expand;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final enabled = onTap != null;
    final bg = secondary ? gs.card : gs.accent;
    final fg = secondary ? gs.ink : gs.onAccent;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: compact ? 16 : 18, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: compact ? 13 : 15),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
    return Pressable(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : .45,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          padding: EdgeInsets.symmetric(horizontal: compact ? 16 : (expand ? 12 : 22), vertical: compact ? 10 : 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: secondary ? Border.all(color: gs.line) : null,
            gradient: secondary ? null : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bg.lighten(.06), bg, bg.darken(.06)]),
            color: secondary ? bg : null,
            boxShadow: [
              if (!secondary) BoxShadow(color: bg.withValues(alpha: .38), blurRadius: 18, offset: const Offset(0, 8)),
              if (!secondary) BoxShadow(color: bg.darken(.2), offset: const Offset(0, 2.5)),
              if (secondary) BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Title with one word in the italic serif accent ("Build your *perfect* toast.").
class AccentTitle extends StatelessWidget {
  const AccentTitle({super.key, required this.before, required this.accent, this.after = '', this.size = 34, this.textAlign = TextAlign.start, this.maxLines});

  final String before;
  final String accent;
  final String after;
  final double size;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: before, style: GsType.display(size: size, color: gs.ink)),
        TextSpan(text: accent, style: GsType.serif(size: size * 1.12, color: gs.accent)),
        TextSpan(text: after, style: GsType.display(size: size, color: gs.ink)),
      ]),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// "● TOAST BAR · OPEN 7AM – 3PM" status pill; the dot reflects real opening hours.
class OpenPill extends StatelessWidget {
  const OpenPill({super.key, this.now});

  final DateTime? now;

  static bool isOpen(DateTime t) => t.hour >= 7 && t.hour < 15;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final open = isOpen(now ?? DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: gs.card.withValues(alpha: .8), borderRadius: BorderRadius.circular(40), border: Border.all(color: gs.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _PulseDot(color: open ? gs.success : gs.inkMuted, pulse: open),
        const SizedBox(width: 8),
        Text(open ? 'TOAST BAR · OPEN 7AM – 3PM' : 'TOAST BAR · OPENS 7AM', style: GsType.label(size: 10, color: gs.inkMuted)),
      ]),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color, required this.pulse});

  final Color color;
  final bool pulse;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(alignment: Alignment.center, children: [
          if (widget.pulse)
            Container(
              width: 6 + 6 * _c.value,
              height: 6 + 6 * _c.value,
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: .4 * (1 - _c.value))),
            ),
          Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color)),
        ]),
      ),
    );
  }
}

/// The Golden Slice wordmark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
      Container(
        width: size * 1.25,
        height: size * 1.25,
        decoration: BoxDecoration(color: gs.accent, borderRadius: BorderRadius.circular(size * .38)),
        alignment: Alignment.center,
        child: Text('G', style: GsType.serif(size: size * 1.05, color: gs.onAccent, height: 1.1)),
      ),
      SizedBox(width: size * .4),
      Text('Golden', style: GsType.display(size: size, color: gs.ink)),
      Text(' Slice', style: GsType.serif(size: size * 1.12, color: gs.accent)),
    ]);
  }
}

/// Small uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: GsType.label(size: 10.5, color: color ?? context.gs.inkMuted));
}

/// Price that rolls smoothly between values.
class AnimatedPrice extends StatelessWidget {
  const AnimatedPrice(this.value, {super.key, this.style});

  final double value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(money(v), style: style),
    );
  }
}

/// Elevated card surface.
class GsCard extends StatelessWidget {
  const GsCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 22, this.color});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? gs.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: gs.line),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: child,
    );
  }
}
