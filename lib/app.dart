import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'data/order_store.dart';
import 'features/builder/builder_controller.dart';
import 'features/shell/app_shell.dart';
import 'features/shell/shell_controller.dart';
import 'features/splash/splash_screen.dart';

class GoldenSliceApp extends StatelessWidget {
  const GoldenSliceApp({super.key, this.prefs, this.showSplash = true, this.builder});

  final SharedPreferences? prefs;
  final bool showSplash;

  /// Optional injected builder controller (tests use a short toast time).
  final BuilderController? builder;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        ChangeNotifierProvider(create: (_) => OrderStore(prefs)),
        ChangeNotifierProvider(create: (_) => builder ?? BuilderController()),
        ChangeNotifierProvider(create: (_) => ShellController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: 'Golden Slice',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(theme, Brightness.light),
          darkTheme: AppTheme.build(theme, Brightness.dark),
          themeMode: theme.mode,
          themeAnimationDuration: const Duration(milliseconds: 450),
          themeAnimationCurve: Curves.easeOutCubic,
          home: showSplash ? const SplashScreen() : const AppShell(),
        ),
      ),
    );
  }
}
