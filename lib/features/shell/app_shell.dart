import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/tokens.dart';
import '../../data/order_store.dart';
import '../../widgets/common.dart';
import '../builder/builder_screen.dart';
import '../home/home_screen.dart';
import '../menu/menu_screen.dart';
import '../orders/orders_screen.dart';
import '../studio/studio_screen.dart';
import 'shell_controller.dart';

/// Root scaffold: keeps every tab alive and cross-fades between them.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _pages = <AppTab, Widget>{
    AppTab.home: HomeScreen(),
    AppTab.menu: MenuScreen(),
    AppTab.build: BuilderScreen(),
    AppTab.orders: OrdersScreen(),
    AppTab.studio: StudioScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<ShellController>().tab;
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        for (final e in _pages.entries)
          IgnorePointer(
            ignoring: e.key != tab,
            child: AnimatedOpacity(
              opacity: e.key == tab ? 1 : 0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              child: AnimatedSlide(
                offset: e.key == tab ? Offset.zero : const Offset(0, .015),
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: TickerMode(
                  enabled: e.key == tab,
                  child: ExcludeSemantics(excluding: e.key != tab, child: e.value),
                ),
              ),
            ),
          ),
      ]),
      bottomNavigationBar: const _NavBar(),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar();

  static const _items = [
    (AppTab.home, Icons.home_outlined, Icons.home_rounded, 'Home'),
    (AppTab.menu, Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, 'Menu'),
    (AppTab.build, Icons.bakery_dining_outlined, Icons.bakery_dining_rounded, 'Build'),
    (AppTab.orders, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders'),
    (AppTab.studio, Icons.palette_outlined, Icons.palette_rounded, 'Studio'),
  ];

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final shell = context.watch<ShellController>();
    final orderCount = context.select<OrderStore, int>((s) => s.orders.length);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: gs.ink,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 12))],
              ),
              child: Row(children: [
                for (final it in _items)
                  Expanded(
                    child: Pressable(
                      onTap: () => shell.goTo(it.$1),
                      semanticLabel: it.$4,
                      child: _NavItem(
                        icon: it.$1 == shell.tab ? it.$3 : it.$2,
                        label: it.$4,
                        active: it.$1 == shell.tab,
                        featured: it.$1 == AppTab.build,
                        badge: it.$1 == AppTab.orders && orderCount > 0 ? orderCount : null,
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active, required this.featured, this.badge});

  final IconData icon;
  final String label;
  final bool active;
  final bool featured;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final fg = active ? gs.onAccent : gs.canvas.withValues(alpha: .62);
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: active ? 10 : 6, vertical: 8),
        decoration: BoxDecoration(
          color: active ? gs.accent : (featured ? gs.canvas.withValues(alpha: .1) : Colors.transparent),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Badge(
            isLabelVisible: badge != null,
            label: Text('${badge ?? 0}'),
            backgroundColor: gs.gold,
            textColor: const Color(0xFF24170E),
            child: Icon(icon, color: fg, size: 22),
          ),
          const SizedBox(height: 3),
          Text(label, maxLines: 1, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
        ]),
      ),
    );
  }
}
