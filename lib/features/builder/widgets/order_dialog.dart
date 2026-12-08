import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../data/catalog.dart';
import '../../../data/order_store.dart';
import '../../../widgets/common.dart';

String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "Order N° 042 is *wrapped*." Returns true for "Make another".
Future<bool?> showOrderWrappedDialog(BuildContext context, {required Order order, required String name}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black.withValues(alpha: .18),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (_, __, ___) => _OrderWrappedDialog(order: order, name: name),
    transitionBuilder: (context, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8 * anim.value, sigmaY: 8 * anim.value),
        child: FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: .86, end: 1.0).animate(curved), child: child),
        ),
      );
    },
  );
}

class _OrderWrappedDialog extends StatelessWidget {
  const _OrderWrappedDialog({required this.order, required this.name});

  final Order order;
  final String name;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Material(
            color: gs.paper,
            elevation: 0,
            borderRadius: BorderRadius.circular(26),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: gs.line),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 40, offset: const Offset(0, 20))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  SectionLabel('Order up!', color: gs.accent),
                  const Spacer(),
                  Pressable(
                    onTap: () => Navigator.pop(context, false),
                    semanticLabel: 'Close',
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(color: gs.card, shape: BoxShape.circle, border: Border.all(color: gs.line)),
                      child: Icon(Icons.close_rounded, size: 18, color: gs.ink),
                    ),
                  ),
                ]),
                const SizedBox(height: 6),
                AccentTitle(before: 'Order ${order.label} is ', accent: 'wrapped', after: '.', size: 26),
                const SizedBox(height: 10),
                Text(
                  'Wrapped and ready for pick-up at ${hhmm(order.pickupAt)}. See you soon, $name!',
                  style: TextStyle(color: gs.inkMuted, height: 1.4),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.timer_outlined, size: 18, color: gs.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${order.bread.name} · ${order.ingredientIds.length} toppings${order.topSlice ? ' · top slice' : ''}',
                          style: TextStyle(fontWeight: FontWeight.w600, color: gs.ink, fontSize: 13)),
                    ),
                    Text(money(order.total), style: GsType.display(size: 18, color: gs.ink)),
                  ]),
                ),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: GsButton(label: 'Make another', expand: true, onTap: () => Navigator.pop(context, true))),
                  const SizedBox(width: 10),
                  Expanded(child: GsButton(label: 'Close', secondary: true, expand: true, onTap: () => Navigator.pop(context, false))),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
