import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/tokens.dart';
import '../../data/catalog.dart';
import '../../data/order_store.dart';
import '../../widgets/common.dart';
import '../shell/shell_controller.dart';
import 'builder_controller.dart';
import 'widgets/board_station.dart';
import 'widgets/ingredient_tray.dart';
import 'widgets/order_dialog.dart';
import 'widgets/receipt.dart';
import 'widgets/toaster_station.dart';

/// "Build your golden slice" — the interactive toast builder.
class BuilderScreen extends StatefulWidget {
  const BuilderScreen({super.key});

  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  bool _wrapping = false;
  ShellController? _shell;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shell = context.read<ShellController>();
    if (shell != _shell) {
      _shell?.removeListener(_onShell);
      _shell = shell..addListener(_onShell);
    }
  }

  @override
  void dispose() {
    _shell?.removeListener(_onShell);
    super.dispose();
  }

  void _onShell() {
    if (_shell!.tab == AppTab.build && _shell!.consumeWrapRequest()) {
      // Let the tab transition settle before wrapping.
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted) _wrap();
      });
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(milliseconds: 1800)));
  }

  Future<void> _wrap() async {
    final c = context.read<BuilderController>();
    final store = context.read<OrderStore>();
    if (!c.canWrap || _wrapping) return;
    _wrapping = true;
    HapticFeedback.mediumImpact();
    final order = store.place(bread: c.bread, items: c.layers, shade: c.shade, topSlice: c.topSlice);
    c.markWrapped();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final again = await showOrderWrappedDialog(context, order: order, name: store.greetingName);
    if (!mounted) return;
    c.reset();
    _wrapping = false;
    if (again != true) _shell?.goTo(AppTab.orders);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom + 96;
    return CheckerBackground(
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 900;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _Header(wide: wide)),
              SliverToBoxAdapter(child: wide ? _WideStage(onRejected: _toast) : _PhoneStage(onRejected: _toast)),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              if (!wide)
                const SliverToBoxAdapter(
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: ReceiptBar()),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              const SliverToBoxAdapter(child: BreadSelector()),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              SliverToBoxAdapter(child: IngredientTray(onRejected: _toast)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPad),
                  child: _ActionBar(onWrap: _wrap, wide: wide),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Column(children: [
        const OpenPill(),
        const SizedBox(height: 12),
        AccentTitle(before: 'Build your ', accent: 'golden', after: ' slice.', size: wide ? 48 : 31, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Thick-cut bread, toasted to order. '),
              TextSpan(text: 'Butter it, pile on toppings, stack a top slice', style: TextStyle(color: gs.ink, fontWeight: FontWeight.w700)),
              const TextSpan(text: ' — we\'ll wrap it while it\'s warm.'),
            ]),
            textAlign: TextAlign.center,
            style: TextStyle(color: gs.inkMuted, fontSize: 13.5, height: 1.4),
          ),
        ),
      ]),
    );
  }
}

class _PhoneStage extends StatelessWidget {
  const _PhoneStage({required this.onRejected});

  final ValueChanged<String> onRejected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final side = (w * .38).clamp(120.0, 190.0);
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 16, 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox(
            width: side,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ToasterStation(size: side * .92),
              const SizedBox(height: 18),
              ButterStation(width: side * .7),
            ]),
          ),
          const SizedBox(width: 6),
          Expanded(child: BoardStation(onRejected: onRejected)),
        ]),
      );
    });
  }
}

class _WideStage extends StatelessWidget {
  const _WideStage({required this.onRejected});

  final ValueChanged<String> onRejected;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            const Expanded(
              flex: 3,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ToasterStation(size: 210),
                SizedBox(height: 26),
                ButterStation(width: 150),
              ]),
            ),
            const SizedBox(width: 20),
            Expanded(flex: 4, child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 560), child: BoardStation(onRejected: onRejected))),
            const SizedBox(width: 28),
            const Expanded(flex: 3, child: Receipt()),
          ]),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.onWrap, required this.wide});

  final VoidCallback onWrap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final c = context.watch<BuilderController>();
    final canUndo = c.phase == BuildPhase.ready && (c.layers.isNotEmpty || c.topSlice);
    final bar = Row(children: [
      _RoundIcon(icon: Icons.undo_rounded, label: 'Undo last topping', onTap: canUndo ? c.undo : null),
      const SizedBox(width: 10),
      Expanded(
        child: GsButton(
          label: c.phase == BuildPhase.wrapped ? 'Wrapping…' : 'Wrap it up',
          icon: Icons.shopping_bag_outlined,
          expand: true,
          onTap: c.canWrap ? onWrap : null,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: gs.onAccent.withValues(alpha: .18), borderRadius: BorderRadius.circular(10)),
            child: AnimatedPrice(c.total, style: TextStyle(color: gs.onAccent, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ),
      ),
      const SizedBox(width: 10),
      _RoundIcon(
        icon: Icons.refresh_rounded,
        label: 'Start over',
        onTap: c.phase == BuildPhase.empty || c.phase == BuildPhase.wrapped ? null : c.reset,
      ),
    ]);
    return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: wide ? 560 : double.infinity), child: bar));
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: onTap == null ? .4 : 1,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: gs.card, shape: BoxShape.circle, border: Border.all(color: gs.line)),
            child: Icon(icon, color: gs.ink),
          ),
        ),
      ),
    );
  }
}

/// Loads a recipe/order onto the board and jumps to the builder.
void openInBuilder(BuildContext context,
    {required Bread bread, required List<Ingredient> items, required ToastShade shade, bool topSlice = false, bool wrap = false}) {
  context.read<BuilderController>().load(bread: bread, items: items, shade: shade, topSlice: topSlice);
  final shell = context.read<ShellController>();
  if (wrap) {
    shell.requestWrap();
  } else {
    shell.goTo(AppTab.build);
  }
}
