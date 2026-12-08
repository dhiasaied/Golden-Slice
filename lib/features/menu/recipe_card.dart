import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../widgets/common.dart';
import '../../widgets/toast_art.dart';
import 'recipe_detail_screen.dart';

/// Menu card with a painted preview; opens the detail page with a hero.
class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, this.width});

  final Recipe recipe;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Pressable(
      scale: .97,
      semanticLabel: '${recipe.name}, ${money(recipe.price)}',
      onTap: () => Navigator.of(context).push(RecipeDetailScreen.route(recipe)),
      child: SizedBox(
        width: width,
        child: GsCard(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: gs.accentSoft,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Hero(tag: 'recipe-${recipe.id}', child: ToastArt.recipe(recipe)),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              recipe.tags.take(2).map((t) => t.toUpperCase()).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GsType.label(size: 8.5, color: recipe.tags.contains('Bestseller') ? gs.accent : gs.inkMuted),
            ),
            const SizedBox(height: 4),
            Text(recipe.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: GsType.display(size: 19, color: gs.ink)),
            const SizedBox(height: 3),
            Text(recipe.tagline, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: gs.inkMuted, fontSize: 12, height: 1.3)),
            const SizedBox(height: 10),
            Row(children: [
              Text(money(recipe.price), style: GsType.display(size: 18, color: gs.ink)),
              const Spacer(),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: gs.accent, shape: BoxShape.circle),
                child: Icon(Icons.arrow_forward_rounded, size: 18, color: gs.onAccent),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
