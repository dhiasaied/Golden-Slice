import 'package:flutter/material.dart';

import '../core/theme/tokens.dart';
import '../data/catalog.dart';
import '../painting/food_painters.dart';
import '../painting/kitchen_painters.dart';

/// A complete toast: slice, stacked toppings and an optional top slice.
///
/// With [animate] each layer drops in as it appears; otherwise it is a
/// static illustration (menu cards, order history).
class ToastArt extends StatelessWidget {
  const ToastArt({
    super.key,
    required this.bread,
    required this.level,
    required this.layers,
    this.topSlice = false,
    this.animate = false,
    this.generation = 0,
  });

  ToastArt.recipe(Recipe r, {super.key})
      : bread = r.bread,
        level = r.shade.level,
        layers = r.ingredients,
        topSlice = r.topSlice,
        animate = false,
        generation = 0;

  static const aspect = .88;

  final Bread bread;
  final double level;
  final List<Ingredient> layers;
  final bool topSlice;
  final bool animate;
  final int generation;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspect,
      child: LayoutBuilder(builder: (context, box) {
        final base = TweenAnimationBuilder<double>(
          tween: Tween(end: level),
          duration: const Duration(milliseconds: 600),
          builder: (_, l, __) => CustomPaint(painter: SlicePainter(bread: bread, level: l), size: box.biggest),
        );
        return Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
          animate ? DropIn(key: ValueKey('slice-$generation'), distance: 60, child: base) : base,
          for (var i = 0; i < layers.length; i++)
            animate
                ? _AnimatedLayer(key: ValueKey('${layers[i].id}-$generation'), ingredient: layers[i], seed: i)
                : CustomPaint(painter: LayerPainter(layers[i], seed: i)),
          if (topSlice)
            animate
                ? DropIn(key: ValueKey('top-$generation'), distance: 80, child: _TopSlice(bread: bread, level: level))
                : _TopSlice(bread: bread, level: level),
        ]);
      }),
    );
  }
}

class _TopSlice extends StatelessWidget {
  const _TopSlice({required this.bread, required this.level});

  final Bread bread;
  final double level;

  @override
  Widget build(BuildContext context) {
    return FractionalTranslation(
      translation: const Offset(.26, -.14),
      child: Transform.rotate(
        angle: .22,
        child: Transform.scale(scale: .82, child: CustomPaint(painter: SlicePainter(bread: bread, level: level))),
      ),
    );
  }
}

/// Generic "dropped onto the board" entrance.
class DropIn extends StatelessWidget {
  const DropIn({super.key, required this.child, this.distance = 26, this.duration = const Duration(milliseconds: 620)});

  final Widget child;
  final double distance;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.linear,
      child: child,
      builder: (_, t, child) {
        final pos = Curves.easeOutBack.transform(t);
        final fade = Curves.easeOut.transform((t * 2.2).clamp(0, 1));
        return Opacity(
          opacity: fade,
          child: Transform.translate(
            offset: Offset(0, -distance * (1 - pos)),
            child: Transform.scale(scale: 1.18 - .18 * pos, child: child),
          ),
        );
      },
    );
  }
}

class _AnimatedLayer extends StatelessWidget {
  const _AnimatedLayer({super.key, required this.ingredient, required this.seed});

  final Ingredient ingredient;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final progressive = ingredient.id == 'butter' || ingredient.id == 'honey';
    if (!progressive) {
      return DropIn(child: CustomPaint(painter: LayerPainter(ingredient, seed: seed)));
    }
    final accent = context.gs.accent;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
      builder: (_, t, __) => LayoutBuilder(builder: (context, box) {
        final cr = crumbRect(Offset.zero & box.biggest);
        final knifeW = cr.width * .95;
        final x = ingredient.id == 'butter' ? cr.left - knifeW * .1 + (cr.width * .5) * t : 0.0;
        final y = cr.top + cr.height * (.25 + .4 * t);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: CustomPaint(painter: LayerPainter(ingredient, progress: t, seed: seed))),
          if (ingredient.id == 'butter' && t < 1)
            Positioned(
              left: x,
              top: y,
              width: knifeW,
              height: knifeW * .16,
              child: Opacity(
                opacity: (1 - t) < .15 ? (1 - t) / .15 : 1,
                child: Transform.rotate(angle: -.35 + .25 * t, child: CustomPaint(painter: KnifePainter(accent))),
              ),
            ),
        ]);
      }),
    );
  }
}

/// A slice that sits on a cutting board (menu hero, splash…).
class BoardedToast extends StatelessWidget {
  const BoardedToast({super.key, required this.toast});

  final Widget toast;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: .74,
      child: LayoutBuilder(builder: (context, box) {
        return Stack(alignment: Alignment.center, children: [
          const Positioned.fill(child: CustomPaint(painter: BoardPainter())),
          Positioned(
            left: box.maxWidth * .1,
            right: box.maxWidth * .1,
            top: box.maxHeight * .2,
            child: toast,
          ),
        ]);
      }),
    );
  }
}

/// Ingredient illustration in a round plate.
class IngredientIcon extends StatelessWidget {
  const IngredientIcon(this.id, {super.key, this.size = 44});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size, child: CustomPaint(painter: IngredientIconPainter(id)));
}
