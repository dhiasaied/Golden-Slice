import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../data/order_store.dart';
import '../../widgets/common.dart';
import '../../widgets/toast_art.dart';
import '../builder/builder_screen.dart';
import '../builder/widgets/order_dialog.dart';
import '../shell/shell_controller.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final store = context.watch<OrderStore>();
    final orders = store.orders;
    return CheckerBackground(
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SectionLabel('Your orders'),
                    const SizedBox(height: 6),
                    const AccentTitle(before: 'Fresh from the ', accent: 'toaster', after: '.', size: 32),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: _Stat(label: 'Orders', value: '${orders.length}')),
                      const SizedBox(width: 10),
                      Expanded(child: _Stat(label: 'Spent', value: money(store.lifetimeSpend))),
                      const SizedBox(width: 10),
                      Expanded(child: _Stat(label: 'Favourite', value: store.favourite?.name.split(' ').last ?? '—')),
                    ]),
                  ]),
                ),
              ),
              if (orders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(30, 10, 30, 140),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      SizedBox(width: 150, child: Opacity(opacity: .9, child: ToastArt(bread: Catalog.breads.first, level: .7, layers: const []))),
                      const SizedBox(height: 18),
                      Text('No orders yet', style: GsType.display(size: 22, color: gs.ink)),
                      const SizedBox(height: 6),
                      Text('Your wrapped toasts will show up here.', style: TextStyle(color: gs.inkMuted)),
                      const SizedBox(height: 18),
                      GsButton(label: 'Build your first slice', onTap: () => context.read<ShellController>().goTo(AppTab.build)),
                    ]),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 110),
                  sliver: SliverList.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final o = orders[i];
                      return Dismissible(
                        key: ValueKey('order-${o.number}-${o.placedAt.millisecondsSinceEpoch}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(color: gs.accent, borderRadius: BorderRadius.circular(22)),
                          child: Icon(Icons.delete_outline_rounded, color: gs.onAccent),
                        ),
                        onDismissed: (_) {
                          store.remove(o);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text('Order ${o.label} removed'),
                              action: SnackBarAction(label: 'Undo', textColor: gs.accent, onPressed: () => store.restore(o, i)),
                            ));
                        },
                        child: _OrderTile(order: o, isNewest: i == 0),
                      );
                    },
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return GsCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 18,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SectionLabel(label),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: GsType.display(size: 20, color: gs.ink))),
      ]),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.isNewest});

  final Order order;
  final bool isNewest;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final ready = DateTime.now().isAfter(order.pickupAt);
    return GsCard(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 78,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(16)),
          child: ToastArt(bread: order.bread, level: order.shade.level, layers: order.ingredients, topSlice: order.topSlice),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('Order ${order.label}', style: GsType.display(size: 17, color: gs.ink)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: (ready ? gs.success : gs.accent).withValues(alpha: .14), borderRadius: BorderRadius.circular(20)),
                child: Text(ready ? 'PICKED UP' : 'READY ${hhmm(order.pickupAt)}', style: GsType.label(size: 8.5, color: ready ? gs.success : gs.accent)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(
              [order.bread.name, ...order.ingredients.map((i) => i.name), if (order.topSlice) 'top slice'].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: gs.inkMuted, fontSize: 12.5, height: 1.3),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Text(money(order.total), style: GsType.display(size: 18, color: gs.ink)),
              const Spacer(),
              GsButton(
                label: 'Reorder',
                icon: Icons.replay_rounded,
                compact: true,
                secondary: true,
                onTap: () => openInBuilder(context, bread: order.bread, items: order.ingredients, shade: order.shade, topSlice: order.topSlice),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
