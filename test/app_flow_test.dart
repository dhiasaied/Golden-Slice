import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_slice/app.dart';
import 'package:golden_slice/core/theme/typography.dart';
import 'package:golden_slice/features/builder/builder_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => GsType.useGoogleFonts = false);

  Future<SemanticsHandle> pumpApp(WidgetTester tester, {Size size = const Size(400, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(GoldenSliceApp(
      prefs: prefs,
      showSplash: false,
      builder: BuilderController(toastDuration: const Duration(milliseconds: 300)),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    return semantics;
  }

  testWidgets('build, top and wrap a toast end to end', (tester) async {
    final semantics = await pumpApp(tester);

    await tester.tap(find.bySemanticsLabel(RegExp('^Build')).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.bySemanticsLabel(RegExp('^Toaster')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^Toaster')));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(seconds: 2));

    await tester.ensureVisible(find.bySemanticsLabel(RegExp('^Butter the toast')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^Butter the toast')));
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.bySemanticsLabel(RegExp('^Add Fried egg')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^Add Fried egg')));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Added · Fried egg'), findsOneWidget);

    await tester.ensureVisible(find.text('Wrap it up').first);
    await tester.pump();
    await tester.tap(find.text('Wrap it up').first);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('wrapped'), findsWidgets);
    expect(find.text('Make another'), findsOneWidget);

    await tester.tap(find.text('Make another'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Make another'), findsNothing);
    expect(find.text('tap to toast'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('accent presets recolour the theme', (tester) async {
    final semantics = await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel(RegExp('^Studio')).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.bySemanticsLabel(RegExp('^Matcha accent')));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(RegExp('^Matcha accent')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final ctx = tester.element(find.text('Mix your own'.toUpperCase()));
    expect(Theme.of(ctx).colorScheme.primary, const Color(0xFF4F8A3C));
    semantics.dispose();
  });

  testWidgets('wide layout renders without overflow', (tester) async {
    final semantics = await pumpApp(tester, size: const Size(1400, 1000));
    await tester.tap(find.bySemanticsLabel(RegExp('^Build')).last);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
