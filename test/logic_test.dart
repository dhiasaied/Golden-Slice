import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_slice/core/theme/palettes.dart';
import 'package:golden_slice/core/theme/theme_controller.dart';
import 'package:golden_slice/data/catalog.dart';
import 'package:golden_slice/data/order_store.dart';
import 'package:golden_slice/features/builder/builder_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('BuilderController', () {
    test('toasts, tops, prices and wraps', () {
      fakeAsync((async) {
        final c = BuilderController(toastDuration: const Duration(milliseconds: 100));
        expect(c.total, 0);
        expect(c.toggle(Catalog.ingredient('jam')), isFalse, reason: 'cannot top before toasting');

        c.pressToaster();
        expect(c.phase, BuildPhase.toasting);
        async.elapse(const Duration(milliseconds: 120));
        expect(c.phase, BuildPhase.ready);
        expect(c.total, 4.00);

        c.toggle(Catalog.ingredient('butter'));
        c.toggle(Catalog.ingredient('egg'));
        c.toggle(Catalog.ingredient('berries'));
        c.toggle(Catalog.ingredient('jam'));
        // Matches the reference receipt: 4 + .5 + 2.5 + 2.25 + 1.5
        expect(c.total, closeTo(10.75, 1e-9));
        expect(c.lastAdded!.id, 'jam');

        c.toggle(Catalog.ingredient('jam')); // toggles off
        expect(c.contains(Catalog.ingredient('jam')), isFalse);
        expect(c.lastAdded!.id, 'berries');

        c.pressToaster(); // top slice
        async.elapse(const Duration(milliseconds: 120));
        expect(c.topSlice, isTrue);
        expect(c.total, closeTo(9.25 + Catalog.topSlicePrice, 1e-9));

        c.undo();
        expect(c.topSlice, isFalse);

        c.markWrapped();
        expect(c.phase, BuildPhase.wrapped);
        expect(c.toggle(Catalog.ingredient('honey')), isFalse);
        c.reset();
        expect(c.phase, BuildPhase.empty);
        expect(c.layers, isEmpty);
      });
    });

    test('respects the layer limit', () {
      final c = BuilderController()..load(bread: Catalog.breads.first, items: const [], shade: ToastShade.golden);
      final extras = Catalog.ingredients.take(BuilderController.maxLayers).toList();
      for (final i in extras) {
        expect(c.toggle(i), isTrue);
      }
      expect(c.toggle(Catalog.ingredients.last), isFalse);
    });

    test('recipe prices match the catalog', () {
      final r = Catalog.recipe('berry');
      expect(r.price, closeTo(10.75, 1e-9));
    });
  });

  group('OrderStore', () {
    test('places, numbers and persists orders', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = OrderStore(prefs);
      expect(store.nextNumber, 42);
      final o = store.place(bread: Catalog.breads.first, items: [Catalog.ingredient('jam')], shade: ToastShade.golden, topSlice: false, now: DateTime(2026, 12, 8, 8, 18));
      expect(o.label, 'N° 042');
      expect(o.pickupAt, DateTime(2026, 12, 8, 8, 30));
      expect(store.nextNumber, 43);
      expect(store.favourite!.id, 'jam');

      final reloaded = OrderStore(prefs);
      expect(reloaded.orders.single.total, closeTo(5.5, 1e-9));
      expect(reloaded.nextNumber, 43);
    });
  });

  group('ThemeController', () {
    test('persists accent, canvas and mode', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final t = ThemeController(prefs);
      expect(t.activePreset!.id, 'golden');
      t.setAccent(Palettes.accents[1].color);
      t.setCanvas(Palettes.canvases[2]);
      t.setMode(ThemeMode.dark);

      final again = ThemeController(prefs);
      expect(again.activePreset!.id, 'cherry');
      expect(again.canvas.id, 'blush');
      expect(again.mode, ThemeMode.dark);

      again.setAccent(const Color(0xFF123456));
      expect(ThemeController(prefs).activePreset, isNull);
      again.reset();
      expect(ThemeController(prefs).activePreset!.id, 'golden');
    });
  });
}
