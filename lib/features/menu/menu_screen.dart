import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../data/catalog.dart';
import '../../widgets/common.dart';
import 'recipe_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const _filters = ['All', 'Bestseller', 'Sweet', 'Savory', 'Vegetarian'];
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final recipes = Catalog.recipes.where((r) => _filter == 'All' || r.tags.contains(_filter)).toList();
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1100
        ? 4
        : width >= 760
            ? 3
            : 2;
    return CheckerBackground(
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SectionLabel('The menu'),
                const SizedBox(height: 6),
                const AccentTitle(before: 'Signature ', accent: 'slices', after: '.', size: 34),
                const SizedBox(height: 6),
                Text('Chef-built combinations. Order as is, or customize every layer.', style: TextStyle(color: gs.inkMuted, height: 1.4)),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                children: [
                  for (final f in _filters)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Pressable(
                        onTap: () => setState(() => _filter = f),
                        semanticLabel: 'Filter $f',
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: f == _filter ? gs.accent : gs.card,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: f == _filter ? gs.accent : gs.line),
                          ),
                          child: Text(f, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: f == _filter ? gs.onAccent : gs.ink)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.paddingOf(context).bottom + 110),
            sliver: SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: LayoutBuilder(
                  key: ValueKey(_filter),
                  builder: (context, box) {
                    const gap = 12.0;
                    final w = (box.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var i = 0; i < recipes.length; i++)
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: Duration(milliseconds: 350 + i * 70),
                            curve: Curves.easeOutCubic,
                            builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child)),
                            child: RecipeCard(recipe: recipes[i], width: w),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
