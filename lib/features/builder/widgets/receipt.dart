import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../data/catalog.dart';
import '../../../data/order_store.dart';
import '../../../widgets/common.dart';
import '../builder_controller.dart';

/// The live paper receipt.
class Receipt extends StatelessWidget {
  const Receipt({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final number = context.select<OrderStore, int>((s) => s.nextNumber);
    final editable = c.phase == BuildPhase.ready;

    final lines = <_Line>[
      if (c.hasToast) _Line('${c.bread.name} toast', c.bread.price, null),
      for (final i in c.layers) _Line(i.name, i.price, editable ? () => c.remove(i) : null),
      if (c.topSlice) _Line('Top slice', Catalog.topSlicePrice, editable ? c.removeTopSlice : null),
    ];

    return ClipPath(
      clipper: const _ReceiptClipper(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        color: gs.paper,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const Center(child: BrandMark(size: 16)),
          const SizedBox(height: 6),
          Center(child: SectionLabel('Order N° ${number.toString().padLeft(3, '0')} · pick-up')),
          const _Dashes(),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: lines.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      c.isToasting ? 'Your toast is on its way…' : 'Nothing yet — tap the toaster to start your order.',
                      style: TextStyle(color: gs.inkMuted, fontSize: 13),
                    ),
                  )
                : Column(children: [for (final l in lines) _LineRow(key: ValueKey(l.label), line: l)]),
          ),
          const _Dashes(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, .2), end: Offset.zero).animate(a), child: child),
            ),
            child: c.lastAdded == null
                ? const SizedBox(key: ValueKey('none'), width: double.infinity)
                : Column(
                    key: ValueKey(c.lastAdded!.id),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel('Added · ${c.lastAdded!.name}', color: gs.accent),
                      const SizedBox(height: 4),
                      Text(c.lastAdded!.name, style: GsType.display(size: 20, color: gs.ink)),
                      const SizedBox(height: 4),
                      Text(c.lastAdded!.description, style: TextStyle(color: gs.inkMuted, fontSize: 12.5, height: 1.35)),
                      const SizedBox(height: 12),
                    ],
                  ),
          ),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const SectionLabel('Total'),
            const Spacer(),
            AnimatedPrice(c.total, style: GsType.display(size: 30, color: gs.ink)),
          ]),
        ]),
      ),
    );
  }
}

class _Line {
  const _Line(this.label, this.price, this.onRemove);

  final String label;
  final double price;
  final VoidCallback? onRemove;
}

class _LineRow extends StatelessWidget {
  const _LineRow({super.key, required this.line});

  final _Line line;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(-14 * (1 - t), 0), child: child)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(line.label, style: TextStyle(color: gs.ink, fontSize: 13.5, fontWeight: FontWeight.w500))),
          Text(money(line.price),
              style: TextStyle(color: gs.ink, fontSize: 13.5, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
          if (line.onRemove != null) ...[
            const SizedBox(width: 6),
            Pressable(
              onTap: line.onRemove,
              semanticLabel: 'Remove ${line.label}',
              child: Icon(Icons.close_rounded, size: 16, color: gs.inkMuted),
            ),
          ],
        ]),
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    final color = context.gs.line;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(builder: (_, box) {
        final n = (box.maxWidth / 7).floor();
        return Row(children: List.generate(n, (i) => Expanded(child: Container(height: 1.2, color: i.isEven ? color : Colors.transparent))));
      }),
    );
  }
}

class _ReceiptClipper extends CustomClipper<Path> {
  const _ReceiptClipper();

  @override
  Path getClip(Size size) {
    const t = 8.0;
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - t);
    var x = size.width;
    var down = true;
    while (x > 0) {
      x -= t;
      p.lineTo(max(x, 0), down ? size.height : size.height - t);
      down = !down;
    }
    return p..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Compact receipt bar for phones; opens the full receipt.
class ReceiptBar extends StatelessWidget {
  const ReceiptBar({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final number = context.select<OrderStore, int>((s) => s.nextNumber);
    final last = c.lastAdded;
    return Pressable(
      scale: .98,
      semanticLabel: 'Open receipt',
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.paddingOf(sheetContext).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(4))),
            // Re-provide the controllers so the sheet stays live.
            MultiProvider(
              providers: [
                ChangeNotifierProvider.value(value: c),
                ChangeNotifierProvider.value(value: context.read<OrderStore>()),
              ],
              child: const Receipt(),
            ),
          ]),
        ),
      ),
      child: GsCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        radius: 18,
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.receipt_long_rounded, color: gs.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionLabel('Order N° ${number.toString().padLeft(3, '0')} · ${c.layers.length + (c.hasToast ? 1 : 0) + (c.topSlice ? 1 : 0)} items'),
              const SizedBox(height: 3),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  last != null ? 'Added · ${last.name}' : (c.hasToast ? '${c.bread.name} toast' : 'Tap the toaster to begin'),
                  key: ValueKey(last?.id ?? c.hasToast.toString()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, color: gs.ink, fontSize: 14),
                ),
              ),
            ]),
          ),
          AnimatedPrice(c.total, style: GsType.display(size: 24, color: gs.ink)),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_up_rounded, color: gs.inkMuted),
        ]),
      ),
    );
  }
}
