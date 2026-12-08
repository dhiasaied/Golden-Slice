import 'package:flutter/material.dart';

/// A bread the toaster can take.
class Bread {
  const Bread({
    required this.id,
    required this.name,
    required this.price,
    required this.crumb,
    required this.crust,
    required this.description,
    this.seeded = false,
  });

  final String id;
  final String name;
  final double price;

  /// Raw crumb and crust colours; toasting darkens them.
  final Color crumb;
  final Color crust;
  final String description;
  final bool seeded;
}

enum IngredientKind { spread, topping, finish }

enum Flavor { sweet, savory }

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.price,
    required this.kind,
    required this.flavor,
    required this.description,
    required this.swatch,
  });

  final String id;
  final String name;
  final double price;
  final IngredientKind kind;
  final Flavor flavor;
  final String description;

  /// Representative colour (used for chips and accents).
  final Color swatch;
}

/// How dark the toaster should go.
enum ToastShade {
  light('Light', .45),
  golden('Golden', .72),
  dark('Bold', 1.0);

  const ToastShade(this.label, this.level);
  final String label;
  final double level;
}

/// A signature combination on the menu.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.accentWord,
    required this.tagline,
    required this.breadId,
    required this.ingredientIds,
    required this.shade,
    required this.tags,
    this.topSlice = false,
  });

  final String id;

  /// Display name; [accentWord] is rendered in the italic serif.
  final String name;
  final String accentWord;
  final String tagline;
  final String breadId;
  final List<String> ingredientIds;
  final ToastShade shade;
  final Set<String> tags;
  final bool topSlice;

  Bread get bread => Catalog.bread(breadId);
  List<Ingredient> get ingredients => ingredientIds.map(Catalog.ingredient).toList();
  double get price => Catalog.priceOf(bread, ingredients, topSlice: topSlice);
}

abstract final class Catalog {
  static const topSlicePrice = 2.00;

  static const breads = <Bread>[
    Bread(
      id: 'sourdough',
      name: 'Sourdough',
      price: 4.00,
      crumb: Color(0xFFF4E4C4),
      crust: Color(0xFFC88A47),
      description: '48-hour wild-yeast loaf, thick cut.',
    ),
    Bread(
      id: 'brioche',
      name: 'Brioche',
      price: 4.50,
      crumb: Color(0xFFFBE7B0),
      crust: Color(0xFFD08A2E),
      description: 'Buttery, pillowy and a little sweet.',
    ),
    Bread(
      id: 'rye',
      name: 'Dark rye',
      price: 4.25,
      crumb: Color(0xFFC9A27C),
      crust: Color(0xFF7A4E2D),
      description: 'Malty Nordic rye with caraway.',
    ),
    Bread(
      id: 'multigrain',
      name: 'Multigrain',
      price: 4.25,
      crumb: Color(0xFFE6CFA4),
      crust: Color(0xFFA9733F),
      description: 'Seven grains, sunflower and flax.',
      seeded: true,
    ),
  ];

  static const ingredients = <Ingredient>[
    Ingredient(
        id: 'butter',
        name: 'Salted butter',
        price: .50,
        kind: IngredientKind.spread,
        flavor: Flavor.savory,
        swatch: Color(0xFFF7D66A),
        description: 'Cultured butter with flaky sea salt.'),
    Ingredient(
        id: 'jam',
        name: 'Strawberry jam',
        price: 1.50,
        kind: IngredientKind.spread,
        flavor: Flavor.sweet,
        swatch: Color(0xFFD3203A),
        description: 'Strawberries cooked down slow with a squeeze of lemon.'),
    Ingredient(
        id: 'cheese',
        name: 'Whipped ricotta',
        price: 1.50,
        kind: IngredientKind.spread,
        flavor: Flavor.savory,
        swatch: Color(0xFFF3EBDD),
        description: 'Whipped with lemon zest and olive oil.'),
    Ingredient(
        id: 'avocado',
        name: 'Avocado',
        price: 2.50,
        kind: IngredientKind.topping,
        flavor: Flavor.savory,
        swatch: Color(0xFF8DB33A),
        description: 'Ripe Hass, fanned and lightly salted.'),
    Ingredient(
        id: 'egg',
        name: 'Fried egg',
        price: 2.50,
        kind: IngredientKind.topping,
        flavor: Flavor.savory,
        swatch: Color(0xFFF7A21B),
        description: 'Free-range, crispy edges, runny yolk.'),
    Ingredient(
        id: 'salmon',
        name: 'Smoked salmon',
        price: 3.50,
        kind: IngredientKind.topping,
        flavor: Flavor.savory,
        swatch: Color(0xFFF58A5E),
        description: 'Cold-smoked over beechwood.'),
    Ingredient(
        id: 'banana',
        name: 'Banana',
        price: 1.75,
        kind: IngredientKind.topping,
        flavor: Flavor.sweet,
        swatch: Color(0xFFF5D35C),
        description: 'Sliced to order, perfectly ripe.'),
    Ingredient(
        id: 'berries',
        name: 'Blueberries',
        price: 2.25,
        kind: IngredientKind.topping,
        flavor: Flavor.sweet,
        swatch: Color(0xFF3A4592),
        description: 'Wild blueberries, plump and tart.'),
    Ingredient(
        id: 'strawberry',
        name: 'Strawberries',
        price: 2.00,
        kind: IngredientKind.topping,
        flavor: Flavor.sweet,
        swatch: Color(0xFFE23744),
        description: 'Halved local strawberries.'),
    Ingredient(
        id: 'honey',
        name: 'Wildflower honey',
        price: 1.00,
        kind: IngredientKind.finish,
        flavor: Flavor.sweet,
        swatch: Color(0xFFF0A81C),
        description: 'Raw honey, drizzled warm.'),
    Ingredient(
        id: 'chili',
        name: 'Chili flakes',
        price: .50,
        kind: IngredientKind.finish,
        flavor: Flavor.savory,
        swatch: Color(0xFFD12A1E),
        description: 'Smoky Aleppo pepper flakes.'),
  ];

  static const recipes = <Recipe>[
    Recipe(
      id: 'sunrise',
      name: 'Sunrise',
      accentWord: 'Sunrise',
      tagline: 'Avocado, a crispy egg and a kiss of chili.',
      breadId: 'sourdough',
      ingredientIds: ['butter', 'avocado', 'egg', 'chili'],
      shade: ToastShade.golden,
      tags: {'Savory', 'Bestseller'},
    ),
    Recipe(
      id: 'berry',
      name: 'Berry Bliss',
      accentWord: 'Bliss',
      tagline: 'Jam, an egg and a halo of wild blueberries.',
      breadId: 'sourdough',
      ingredientIds: ['butter', 'jam', 'egg', 'berries'],
      shade: ToastShade.golden,
      tags: {'Sweet', 'Bestseller'},
    ),
    Recipe(
      id: 'golden',
      name: 'Golden Hour',
      accentWord: 'Golden',
      tagline: 'Brioche, banana coins and warm honey.',
      breadId: 'brioche',
      ingredientIds: ['butter', 'banana', 'honey'],
      shade: ToastShade.golden,
      tags: {'Sweet', 'Vegetarian'},
    ),
    Recipe(
      id: 'nordic',
      name: 'Nordic Club',
      accentWord: 'Nordic',
      tagline: 'Dark rye, ricotta, smoked salmon, top slice.',
      breadId: 'rye',
      ingredientIds: ['cheese', 'salmon', 'chili'],
      shade: ToastShade.dark,
      tags: {'Savory'},
      topSlice: true,
    ),
    Recipe(
      id: 'garden',
      name: 'Garden Party',
      accentWord: 'Garden',
      tagline: 'Multigrain, ricotta, avocado and strawberries.',
      breadId: 'multigrain',
      ingredientIds: ['cheese', 'avocado', 'strawberry'],
      shade: ToastShade.light,
      tags: {'Vegetarian', 'Sweet'},
    ),
    Recipe(
      id: 'sweetheart',
      name: 'Sweetheart',
      accentWord: 'Sweet',
      tagline: 'Ricotta, strawberries, berries and honey.',
      breadId: 'brioche',
      ingredientIds: ['cheese', 'strawberry', 'berries', 'honey'],
      shade: ToastShade.light,
      tags: {'Sweet', 'Vegetarian'},
    ),
  ];

  static Bread bread(String id) => breads.firstWhere((b) => b.id == id, orElse: () => breads.first);

  static Ingredient ingredient(String id) => ingredients.firstWhere((i) => i.id == id);

  static Recipe recipe(String id) => recipes.firstWhere((r) => r.id == id);

  static double priceOf(Bread bread, Iterable<Ingredient> items, {bool topSlice = false}) =>
      bread.price + items.fold<double>(0, (s, i) => s + i.price) + (topSlice ? topSlicePrice : 0);
}

String money(double v) => '\$${v.toStringAsFixed(2)}';
