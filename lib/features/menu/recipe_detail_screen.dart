import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../widgets/common.dart';
import '../../widgets/toast_art.dart';
import '../builder/builder_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  static Route<void> route(Recipe r) => PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => RecipeDetailScreen(recipe: r),
        transitionsBuilder: (_, a, __, child) {
          final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: c,
            child: SlideTransition(position: Tween(begin: const Offset(0, .06), end: Offset.zero).animate(c), child: child),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final before = recipe.name.replaceFirst(recipe.accentWord, '');
    final accentFirst = recipe.name.startsWith(recipe.accentWord);
    return Scaffold(
      body: CheckerBackground(
        child: CustomScrollView(slivers: [
          SliverAppBar(
            pinned: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Pressable(
                onTap: () => Navigator.pop(context),
                semanticLabel: 'Back',
                child: Container(
                  decoration: BoxDecoration(color: gs.card, shape: BoxShape.circle, border: Border.all(color: gs.line)),
                  child: Icon(Icons.arrow_back_rounded, color: gs.ink),
                ),
              ),
            ),
            backgroundColor: gs.canvas.withValues(alpha: .85),
            title: Text(recipe.name, style: GsType.display(size: 18, color: gs.ink)),
            centerTitle: true,
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Center(
                      child: SizedBox(
                        width: 300,
                        child: BoardedToast(toast: Hero(tag: 'recipe-${recipe.id}', child: ToastArt.recipe(recipe))),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final t in recipe.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(20)),
                          child: Text(t.toUpperCase(), style: GsType.label(size: 9, color: gs.accent)),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    accentFirst
                        ? AccentTitle(before: '', accent: recipe.accentWord, after: before, size: 38)
                        : AccentTitle(before: before, accent: recipe.accentWord, size: 38),
                    const SizedBox(height: 8),
                    Text(recipe.tagline, style: TextStyle(color: gs.inkMuted, fontSize: 15, height: 1.45)),
                    const SizedBox(height: 22),
                    const SectionLabel('What\'s on it'),
                    const SizedBox(height: 10),
                    GsCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(children: [
                        _Row(
                            icon: _BreadDot(recipe.bread),
                            title: '${recipe.bread.name} · ${recipe.shade.label.toLowerCase()} toast',
                            subtitle: recipe.bread.description,
                            price: recipe.bread.price),
                        for (final i in recipe.ingredients) _Row(icon: IngredientIcon(i.id, size: 36), title: i.name, subtitle: i.description, price: i.price),
                        if (recipe.topSlice)
                          _Row(icon: _BreadDot(recipe.bread), title: 'Top slice', subtitle: 'A second slice, stacked on top.', price: Catalog.topSlicePrice),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Row(children: [
                      const SectionLabel('Total'),
                      const Spacer(),
                      Text(money(recipe.price), style: GsType.display(size: 32, color: gs.ink)),
                    ]),
                    const SizedBox(height: 18),
                    Row(children: [
                      Expanded(
                        child: GsButton(
                          label: 'Customize',
                          icon: Icons.tune_rounded,
                          secondary: true,
                          expand: true,
                          onTap: () {
                            Navigator.pop(context);
                            openInBuilder(context, bread: recipe.bread, items: recipe.ingredients, shade: recipe.shade, topSlice: recipe.topSlice);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GsButton(
                          label: 'Wrap it up',
                          icon: Icons.shopping_bag_outlined,
                          expand: true,
                          onTap: () {
                            Navigator.pop(context);
                            openInBuilder(context, bread: recipe.bread, items: recipe.ingredients, shade: recipe.shade, topSlice: recipe.topSlice, wrap: true);
                          },
                        ),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.subtitle, required this.price});

  final Widget icon;
  final String title;
  final String subtitle;
  final double price;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        SizedBox(width: 40, child: Center(child: icon)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: gs.ink)),
            Text(subtitle, style: TextStyle(color: gs.inkMuted, fontSize: 12)),
          ]),
        ),
        Text(money(price), style: TextStyle(fontWeight: FontWeight.w700, color: gs.ink)),
      ]),
    );
  }
}

class _BreadDot extends StatelessWidget {
  const _BreadDot(this.bread);

  final Bread bread;

  @override
  Widget build(BuildContext context) => SizedBox(width: 32, child: ToastArt(bread: bread, level: .7, layers: const []));
}
