import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/catalog.dart';
import '../../../widgets/common.dart';
import '../../../widgets/toast_art.dart';
import '../builder_controller.dart';

/// Horizontal tray of toppings. Tap to add/remove, or drag onto the board.
class IngredientTray extends StatelessWidget {
  const IngredientTray({super.key, required this.onRejected});

  final ValueChanged<String> onRejected;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BuilderController>();
    final items = Catalog.ingredients.where((i) => i.id != 'butter').toList();
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final item = items[i];
          final selected = c.contains(item);
          void tap() {
            if (!c.toggle(item)) {
              onRejected(c.canTop ? 'Your toast is full — wrap it!' : 'Toast a slice first — tap the toaster.');
            } else {
              HapticFeedback.lightImpact();
            }
          }

          final tile = _TrayTile(item: item, selected: selected, enabled: c.canTop);
          return LongPressDraggable<Ingredient>(
            data: item,
            delay: const Duration(milliseconds: 180),
            hapticFeedbackOnStart: true,
            feedback: Material(
              color: Colors.transparent,
              child: Transform.scale(scale: 1.25, child: IngredientIcon(item.id, size: 64)),
            ),
            childWhenDragging: Opacity(opacity: .35, child: tile),
            child: Pressable(onTap: tap, semanticLabel: '${selected ? 'Remove' : 'Add'} ${item.name}, ${money(item.price)}', child: tile),
          );
        },
      ),
    );
  }
}

class _TrayTile extends StatelessWidget {
  const _TrayTile({required this.item, required this.selected, required this.enabled});

  final Ingredient item;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: enabled || selected ? 1 : .55,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 84,
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        decoration: BoxDecoration(
          color: selected ? gs.accentSoft : gs.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? gs.accent : gs.line, width: selected ? 1.8 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: IngredientIcon(item.id, size: 44),
            ),
            const SizedBox(height: 6),
            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: gs.ink)),
            Text(money(item.price), style: TextStyle(fontSize: 11, color: gs.inkMuted, fontWeight: FontWeight.w600)),
          ]),
          Positioned(
            right: -2,
            top: -2,
            child: AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: gs.accent, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, size: 14, color: gs.onAccent),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Bread choice chips.
class BreadSelector extends StatelessWidget {
  const BreadSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final locked = c.phase == BuildPhase.toasting || c.phase == BuildPhase.wrapped;
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final b in Catalog.breads)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Pressable(
                onTap: locked ? null : () => c.selectBread(b),
                semanticLabel: '${b.name} bread',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bread == b ? gs.ink : gs.card,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: c.bread == b ? gs.ink : gs.line),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                        width: 10, height: 10, decoration: BoxDecoration(color: b.crust, shape: BoxShape.circle, border: Border.all(color: b.crumb, width: 2))),
                    const SizedBox(width: 7),
                    Text(
                      '${b.name} · ${money(b.price)}',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: c.bread == b ? gs.canvas : gs.ink),
                    ),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
