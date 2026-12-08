import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../data/order_store.dart';
import '../../widgets/common.dart';
import '../../widgets/toast_art.dart';
import '../menu/recipe_card.dart';
import '../shell/shell_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final shell = context.read<ShellController>();
    final name = context.select<OrderStore, String>((s) => s.name.trim());
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    return CheckerBackground(
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 0),
              child: Row(children: [
                const Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: BrandMark(size: 19))),
                const SizedBox(width: 12),
                const Spacer(),
                GsButton(label: 'Order now', icon: Icons.north_east_rounded, compact: true, onTap: () => shell.goTo(AppTab.build)),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: wide ? 5 : 0,
                        child: Column(crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
                          const OpenPill(),
                          const SizedBox(height: 16),
                          AccentTitle(
                            before: name.isEmpty ? 'Toast, but make it ' : 'Morning $name, make it ',
                            accent: 'golden',
                            after: '.',
                            size: wide ? 58 : 40,
                            textAlign: wide ? TextAlign.start : TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Thick-cut loaves, toasted to your shade, topped your way and wrapped warm for pick-up.',
                            textAlign: wide ? TextAlign.start : TextAlign.center,
                            style: TextStyle(color: gs.inkMuted, fontSize: 15, height: 1.45),
                          ),
                          const SizedBox(height: 20),
                          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                            GsButton(label: 'Build your slice', icon: Icons.bakery_dining_outlined, onTap: () => shell.goTo(AppTab.build)),
                            GsButton(label: 'See the menu', secondary: true, onTap: () => shell.goTo(AppTab.menu)),
                          ]),
                        ]),
                      ),
                      SizedBox(width: wide ? 40 : 0, height: wide ? 0 : 30),
                      Flexible(flex: wide ? 4 : 0, child: const _FloatingHero()),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 34)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                const AccentTitle(before: 'Today\'s ', accent: 'signatures', size: 24),
                const Spacer(),
                TextButton(onPressed: () => shell.goTo(AppTab.menu), child: Text('View all', style: TextStyle(color: gs.accent, fontWeight: FontWeight.w700))),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 352,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                itemCount: Catalog.recipes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => RecipeCard(recipe: Catalog.recipes[i], width: 190),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
          const SliverToBoxAdapter(child: _HowItWorks()),
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
          const SliverToBoxAdapter(child: _VisitCard()),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 110)),
        ]),
      ),
    );
  }
}

/// A signature toast floating gently above its board.
class _FloatingHero extends StatefulWidget {
  const _FloatingHero();

  @override
  State<_FloatingHero> createState() => _FloatingHeroState();
}

class _FloatingHeroState extends State<_FloatingHero> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final recipe = Catalog.recipe('berry');
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(alignment: Alignment.center, children: [
          // Accent sun behind the toast.
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [gs.accent.withValues(alpha: .35), gs.accent.withValues(alpha: 0)]),
            ),
          ),
          AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final t = _c.value * pi * 2;
              return Transform.translate(
                offset: Offset(0, sin(t) * 10),
                child: Transform.rotate(angle: sin(t + 1) * .05, child: child),
              );
            },
            child: SizedBox(width: 230, child: ToastArt.recipe(recipe)),
          ),
          // Floating ingredient satellites.
          for (final (i, id) in const ['berries', 'egg', 'jam', 'strawberry'].indexed)
            AnimatedBuilder(
              animation: _c,
              builder: (_, child) {
                final a = _c.value * pi * 2 + i * pi / 2;
                return Transform.translate(offset: Offset(cos(a) * 150, sin(a) * 130), child: child);
              },
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: gs.card,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 14, offset: const Offset(0, 6))],
                ),
                padding: const EdgeInsets.all(7),
                child: IngredientIcon(id),
              ),
            ),
        ]),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    const steps = [
      (Icons.local_fire_department_outlined, 'Toast', 'Pick a loaf and a shade. Tap the toaster.'),
      (Icons.layers_outlined, 'Top', 'Butter it, then pile on up to eight toppings.'),
      (Icons.shopping_bag_outlined, 'Wrap', 'We wrap it warm — ready in about 12 minutes.'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionLabel('How it works'),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth > 700;
          final cards = [
            for (final (i, s) in steps.indexed)
              GsCard(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(14)),
                    child: Icon(s.$1, color: gs.accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${i + 1}. ${s.$2}', style: GsType.display(size: 18, color: gs.ink)),
                      const SizedBox(height: 2),
                      Text(s.$3, style: TextStyle(color: gs.inkMuted, fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
          ];
          return wide
              ? Row(children: [for (final c in cards) Expanded(child: Padding(padding: const EdgeInsets.only(right: 10), child: c))])
              : Column(children: [for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: 10), child: c)]);
        }),
      ]),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard();

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GsCard(
        color: gs.ink,
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SectionLabel('Visit the toast bar', color: gs.canvas.withValues(alpha: .6)),
              const SizedBox(height: 6),
              Text('14 Crumb Lane', style: GsType.display(size: 24, color: gs.canvas)),
              Text('Mon – Sun · 7am – 3pm', style: TextStyle(color: gs.canvas.withValues(alpha: .7))),
              const SizedBox(height: 14),
              GsButton(
                label: 'Get directions',
                icon: Icons.near_me_outlined,
                compact: true,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Directions to 14 Crumb Lane copied — see you soon!'))),
              ),
            ]),
          ),
          SizedBox(width: 90, child: Transform.rotate(angle: .2, child: ToastArt.recipe(Catalog.recipe('golden')))),
        ]),
      ),
    );
  }
}
