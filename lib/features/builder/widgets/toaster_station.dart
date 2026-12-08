import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../data/catalog.dart';
import '../../../painting/kitchen_painters.dart';
import '../../../widgets/common.dart';
import '../builder_controller.dart';

/// The tappable toaster with its lever, glow, pop-up and shade dial.
class ToasterStation extends StatefulWidget {
  const ToasterStation({super.key, this.size = 150});

  final double size;

  @override
  State<ToasterStation> createState() => _ToasterStationState();
}

class _ToasterStationState extends State<ToasterStation> with TickerProviderStateMixin {
  late final _lever = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: .22);
  late final _heat = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final _heatLevel = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final _toast = AnimationController(vsync: this);
  BuilderController? _c;
  BuildPhase? _last;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = context.read<BuilderController>();
    if (c != _c) {
      _c?.removeListener(_onChange);
      _c = c..addListener(_onChange);
      _last = c.phase;
      _toast.duration = c.toastDuration;
      _pop.value = _peekTarget(c);
    }
  }

  double _peekTarget(BuilderController c) => (c.phase == BuildPhase.empty || c.canAddTopSlice) ? .22 : 0;

  void _onChange() {
    final c = _c!;
    final phase = c.phase;
    if (phase == _last) return;
    final prev = _last;
    _last = phase;
    if (phase == BuildPhase.toasting) {
      HapticFeedback.mediumImpact();
      _lever.forward();
      _heatLevel.forward();
      _heat.repeat();
      _pop.animateTo(0, duration: const Duration(milliseconds: 200));
      _toast.forward(from: 0);
    } else if (prev == BuildPhase.toasting && phase == BuildPhase.ready) {
      HapticFeedback.heavyImpact();
      _lever.reverse();
      _heatLevel.reverse().whenComplete(() => _heat.stop());
      _pop.value = 0;
      _pop.animateTo(1, curve: Curves.elasticOut, duration: const Duration(milliseconds: 750)).whenComplete(() async {
        await Future<void>.delayed(const Duration(milliseconds: 220));
        if (!mounted) return;
        _toast.value = 0;
        _pop.animateTo(_peekTarget(c), duration: const Duration(milliseconds: 380), curve: Curves.easeInCubic);
      });
    } else {
      _lever.reverse();
      _heatLevel.reverse();
      _heat.stop();
      _toast.value = 0;
      _pop.animateTo(_peekTarget(c), duration: const Duration(milliseconds: 420), curve: Curves.easeOutBack);
    }
  }

  @override
  void dispose() {
    _c?.removeListener(_onChange);
    for (final a in [_lever, _pop, _heat, _heatLevel, _toast]) {
      a.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final tappable = c.phase == BuildPhase.empty || c.canAddTopSlice;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Row(
          key: ValueKey(c.toasterHint),
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(c.toasterHint, maxLines: 1, overflow: TextOverflow.ellipsis, style: GsType.serif(size: 17, color: gs.accent))),
            if (tappable) Icon(Icons.south_rounded, size: 15, color: gs.accent),
          ],
        ),
      ),
      const SizedBox(height: 2),
      Pressable(
        onTap: tappable ? c.pressToaster : null,
        scale: .93,
        semanticLabel: 'Toaster. ${c.toasterHint}',
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([_lever, _pop, _heat, _heatLevel, _toast]),
            builder: (_, __) {
              final shake = sin(_heat.value * pi * 2 * 7) * .012 * _heatLevel.value;
              return Transform.rotate(
                angle: shake,
                child: CustomPaint(
                  painter: ToasterPainter(
                    accent: gs.accent,
                    bread: c.bread,
                    lever: Curves.easeOut.transform(_lever.value),
                    pop: _pop.value,
                    heat: _heatLevel.value,
                    phase: _heat.value,
                    toastLevel: _toast.value * c.shade.level,
                    shadeIndex: c.shade.index,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      const SizedBox(height: 8),
      _ShadePicker(value: c.shade, enabled: c.phase != BuildPhase.toasting && c.phase != BuildPhase.wrapped, onChanged: c.selectShade),
    ]);
  }
}

class _ShadePicker extends StatelessWidget {
  const _ShadePicker({required this.value, required this.onChanged, required this.enabled});

  final ToastShade value;
  final ValueChanged<ToastShade> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: gs.card, borderRadius: BorderRadius.circular(30), border: Border.all(color: gs.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final s in ToastShade.values)
            Pressable(
              onTap: enabled ? () => onChanged(s) : null,
              semanticLabel: '${s.label} toast',
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(color: s == value ? gs.ink : Colors.transparent, borderRadius: BorderRadius.circular(30)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Color.lerp(const Color(0xFFF2D7A0), const Color(0xFF8A4A1C), s.level)),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: s == value
                        ? Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: Text(s.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: gs.canvas)),
                          )
                        : const SizedBox.shrink(),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Butter dish — tap to butter the toast.
class ButterStation extends StatelessWidget {
  const ButterStation({super.key, this.width = 110});

  final double width;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final butter = Catalog.ingredient('butter');
    final on = c.contains(butter);
    return Pressable(
      onTap: () {
        if (!c.toggle(butter)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text('Toast a slice first — tap the toaster.')));
        }
      },
      semanticLabel: on ? 'Remove butter' : 'Butter the toast',
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: width,
          height: width * .62,
          child: Stack(clipBehavior: Clip.none, children: [
            const Positioned.fill(child: CustomPaint(painter: ButterDishPainter())),
            Positioned(
              right: -width * .05,
              top: -width * .02,
              width: width * .7,
              height: width * .12,
              child: Transform.rotate(angle: -.5, child: CustomPaint(painter: KnifePainter(gs.accent))),
            ),
          ]),
        ),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Row(
            key: ValueKey(on),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(on ? 'buttered' : 'butter it', style: GsType.serif(size: 16, color: on ? gs.success : gs.inkMuted)),
              if (on) Icon(Icons.check_rounded, size: 15, color: gs.success),
            ],
          ),
        ),
      ]),
    );
  }
}
