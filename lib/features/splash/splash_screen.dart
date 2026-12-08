import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../painting/kitchen_painters.dart';
import '../../widgets/common.dart';
import '../shell/app_shell.dart';

/// Animated intro: the toaster pops a slice, then the wordmark appears.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_go);
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const AppShell(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          _c.stop();
          _go();
        },
        child: CheckerBackground(
          child: Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = _c.value;
                final enter = Curves.easeOutBack.transform(_seg(t, 0, .25));
                final lever = _seg(t, .2, .3) - _seg(t, .55, .6);
                final heat = _seg(t, .25, .4) * (1 - _seg(t, .5, .6));
                final pop = Curves.elasticOut.transform(_seg(t, .55, .85));
                final text = Curves.easeOutCubic.transform(_seg(t, .6, .9));
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Transform.scale(
                    scale: .6 + .4 * enter,
                    child: Opacity(
                      opacity: _seg(t, 0, .15),
                      child: SizedBox.square(
                        dimension: 190,
                        child: CustomPaint(
                          painter: ToasterPainter(
                            accent: gs.accent,
                            bread: Catalog.breads.first,
                            lever: lever,
                            pop: .2 + .8 * pop,
                            heat: heat,
                            phase: t * 3,
                            toastLevel: .72 * _seg(t, .25, .55),
                            shadeIndex: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Opacity(
                    opacity: text,
                    child: Transform.translate(
                      offset: Offset(0, 16 * (1 - text)),
                      child: Column(children: [
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text('Golden', style: GsType.display(size: 44, color: gs.ink)),
                          Text(' Slice', style: GsType.serif(size: 50, color: gs.accent)),
                        ]),
                        const SizedBox(height: 6),
                        const SectionLabel('Toast bar · est. 2026'),
                      ]),
                    ),
                  ),
                ]);
              },
            ),
          ),
        ),
      ),
    );
  }
}
