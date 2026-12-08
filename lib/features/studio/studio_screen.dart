import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palettes.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../data/catalog.dart';
import '../../data/order_store.dart';
import '../../painting/kitchen_painters.dart';
import '../../widgets/common.dart';

/// Appearance studio: accent colour, canvas tone, mode and profile.
class StudioScreen extends StatelessWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final theme = context.watch<ThemeController>();
    return CheckerBackground(
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.paddingOf(context).bottom + 110),
              children: [
                const SectionLabel('Studio'),
                const SizedBox(height: 6),
                const AccentTitle(before: 'Make it ', accent: 'yours', after: '.', size: 34),
                const SizedBox(height: 6),
                Text('Every colour you pick flows through the whole app — toaster included.', style: TextStyle(color: gs.inkMuted, height: 1.4)),
                const SizedBox(height: 18),
                const _PreviewCard(),
                const SizedBox(height: 24),
                _Section(
                  title: 'Accent colour',
                  trailing: Text(theme.activePreset?.name ?? 'Custom', style: GsType.serif(size: 18, color: gs.accent)),
                  child: const _PresetGrid(),
                ),
                const SizedBox(height: 16),
                const _Section(title: 'Mix your own', child: _CustomMixer()),
                const SizedBox(height: 16),
                _Section(
                  title: 'Canvas',
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final tone in Palettes.canvases) _ToneChip(tone: tone, selected: theme.canvas.id == tone.id, onTap: () => theme.setCanvas(tone)),
                  ]),
                ),
                const SizedBox(height: 16),
                _Section(
                  title: 'Appearance',
                  child: Column(children: [
                    _ModeSwitcher(value: theme.mode, onChanged: theme.setMode),
                    const SizedBox(height: 10),
                    Row(children: [
                      Icon(Icons.grid_view_rounded, color: gs.inkMuted, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Diner checkerboard', style: TextStyle(fontWeight: FontWeight.w600, color: gs.ink))),
                      Switch(value: theme.showChecker, onChanged: theme.setShowChecker),
                    ]),
                  ]),
                ),
                const SizedBox(height: 16),
                const _Section(title: 'Your name', child: _NameField()),
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(
                    child: GsButton(
                      label: 'Reset theme',
                      icon: Icons.restart_alt_rounded,
                      secondary: true,
                      expand: true,
                      onTap: () {
                        theme.reset();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Back to Golden Hour.')));
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GsButton(
                      label: 'Clear orders',
                      icon: Icons.delete_sweep_outlined,
                      secondary: true,
                      expand: true,
                      onTap: () => _confirmClear(context),
                    ),
                  ),
                ]),
                const SizedBox(height: 26),
                Center(child: Text('Golden Slice · v1.0.0', style: TextStyle(color: gs.inkMuted, fontSize: 12))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final store = context.read<OrderStore>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.gs.paper,
        title: Text('Clear order history?', style: GsType.display(size: 22, color: ctx.gs.ink)),
        content: Text('This removes all ${store.orders.length} saved orders from this device.', style: TextStyle(color: ctx.gs.inkMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel', style: TextStyle(color: ctx.gs.ink))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text('Clear', style: TextStyle(color: ctx.gs.accent, fontWeight: FontWeight.w800))),
        ],
      ),
    );
    if (ok == true) store.clear();
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GsCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: SectionLabel(title)),
          if (trailing != null) Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: trailing!))
        ]),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return GsCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 170,
          child: CheckerBackground(
            tile: 22,
            child: Row(children: [
              const SizedBox(width: 10),
              SizedBox.square(
                dimension: 140,
                child: CustomPaint(
                  painter: ToasterPainter(
                    accent: gs.accent,
                    bread: Catalog.breads.first,
                    lever: 0,
                    pop: .45,
                    heat: 0,
                    phase: 0,
                    toastLevel: .7,
                    shadeIndex: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AccentTitle(before: 'Live ', accent: 'preview', size: 22),
                    const SizedBox(height: 10),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: gs.accentSoft, borderRadius: BorderRadius.circular(20)),
                        child: Text('ADDED · JAM', style: GsType.label(size: 8.5, color: gs.accent)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: gs.ink, borderRadius: BorderRadius.circular(20)),
                        child: Text('\$10.75', style: GsType.label(size: 9, color: gs.canvas)),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    GsButton(label: 'Wrap it up', compact: true, icon: Icons.shopping_bag_outlined, onTap: () => HapticFeedback.lightImpact()),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  const _PresetGrid();

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final theme = context.watch<ThemeController>();
    final active = theme.activePreset?.id;
    return Wrap(spacing: 14, runSpacing: 14, children: [
      for (final p in Palettes.accents)
        Pressable(
          onTap: () {
            HapticFeedback.selectionClick();
            theme.setAccent(p.color);
          },
          semanticLabel: '${p.name} accent. ${p.note}',
          child: SizedBox(
            width: 64,
            child: Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                width: 52,
                height: 52,
                padding: EdgeInsets.all(active == p.id ? 4 : 0),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: active == p.id ? p.color : Colors.transparent, width: 2)),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.color.lighten(.1), p.color, p.color.darken(.1)]),
                    boxShadow: [BoxShadow(color: p.color.withValues(alpha: .35), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: AnimatedScale(
                    scale: active == p.id ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: Icon(Icons.check_rounded, color: p.color.onColor, size: 22),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: gs.ink)),
            ]),
          ),
        ),
    ]);
  }
}

/// Hue / saturation / brightness mixer for a fully custom accent.
class _CustomMixer extends StatelessWidget {
  const _CustomMixer();

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final theme = context.watch<ThemeController>();
    final hsv = HSVColor.fromColor(theme.accent);
    final hex = '#${(theme.accent.toArgbInt() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return Column(children: [
      _GradientSlider(
        label: 'Hue',
        value: hsv.hue / 360,
        colors: [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h.toDouble(), hsv.saturation.clamp(.35, 1), hsv.value.clamp(.5, 1)).toColor()],
        onChanged: (v) => theme.setAccent(hsv.withHue((v * 360).clamp(0, 359.9)).toColor()),
      ),
      _GradientSlider(
        label: 'Saturation',
        value: hsv.saturation,
        colors: [hsv.withSaturation(.05).toColor(), hsv.withSaturation(1).toColor()],
        onChanged: (v) => theme.setAccent(hsv.withSaturation(v.clamp(.05, 1)).toColor()),
      ),
      _GradientSlider(
        label: 'Brightness',
        value: hsv.value,
        colors: [hsv.withValue(.2).toColor(), hsv.withValue(1).toColor()],
        onChanged: (v) => theme.setAccent(hsv.withValue(v.clamp(.2, 1)).toColor()),
      ),
      const SizedBox(height: 6),
      Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: theme.accent, borderRadius: BorderRadius.circular(10)),
        ),
        const SizedBox(width: 12),
        Text(hex, style: GsType.display(size: 18, color: gs.ink)),
        const Spacer(),
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: hex));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$hex copied')));
          },
          icon: Icon(Icons.copy_rounded, size: 16, color: gs.accent),
          label: Text('Copy', style: TextStyle(color: gs.accent, fontWeight: FontWeight.w700)),
        ),
      ]),
    ]);
  }
}

class _GradientSlider extends StatelessWidget {
  const _GradientSlider({required this.label, required this.value, required this.colors, required this.onChanged});

  final String label;
  final double value;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: gs.ink)),
          const Spacer(),
          Text('${(value * 100).round()}%', style: TextStyle(color: gs.inkMuted, fontSize: 12)),
        ]),
        const SizedBox(height: 8),
        Semantics(
          slider: true,
          label: label,
          value: '${(value * 100).round()}%',
          increasedValue: '${((value + .05).clamp(0, 1) * 100).round()}%',
          decreasedValue: '${((value - .05).clamp(0, 1) * 100).round()}%',
          onIncrease: () => onChanged((value + .05).clamp(0, 1)),
          onDecrease: () => onChanged((value - .05).clamp(0, 1)),
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            void update(Offset local) => onChanged((local.dx / w).clamp(0, 1));
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => update(d.localPosition),
              onHorizontalDragUpdate: (d) => update(d.localPosition),
              child: SizedBox(
                height: 30,
                child: Stack(alignment: Alignment.centerLeft, clipBehavior: Clip.none, children: [
                  Container(
                    height: 16,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(colors: colors),
                      border: Border.all(color: gs.line),
                    ),
                  ),
                  Positioned(
                    left: (value.clamp(0, 1) * w) - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: gs.ink.withValues(alpha: .15)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                    ),
                  ),
                ]),
              ),
            );
          }),
        ),
      ]),
    );
  }
}

class _ToneChip extends StatelessWidget {
  const _ToneChip({required this.tone, required this.selected, required this.onTap});

  final CanvasTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Pressable(
      onTap: onTap,
      semanticLabel: '${tone.name} canvas',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(
          color: selected ? gs.accentSoft : gs.card,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: selected ? gs.accent : gs.line, width: selected ? 1.6 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: dark ? tone.dark : tone.light, shape: BoxShape.circle, border: Border.all(color: gs.line)),
          ),
          const SizedBox(width: 8),
          Text(tone.name, style: TextStyle(fontWeight: FontWeight.w700, color: gs.ink, fontSize: 13)),
        ]),
      ),
    );
  }
}

class _ModeSwitcher extends StatelessWidget {
  const _ModeSwitcher({required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    const modes = [
      (ThemeMode.light, Icons.light_mode_outlined, 'Light'),
      (ThemeMode.dark, Icons.dark_mode_outlined, 'Dark'),
      (ThemeMode.system, Icons.phone_iphone_rounded, 'System'),
    ];
    return LayoutBuilder(builder: (context, box) {
      final segW = (box.maxWidth - 8) / modes.length;
      final idx = modes.indexWhere((m) => m.$1 == value);
      return Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: gs.canvas, borderRadius: BorderRadius.circular(16), border: Border.all(color: gs.line)),
        child: Stack(children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            left: idx * segW,
            top: 0,
            bottom: 0,
            width: segW,
            child: Container(decoration: BoxDecoration(color: gs.accent, borderRadius: BorderRadius.circular(12))),
          ),
          Row(children: [
            for (final m in modes)
              Expanded(
                child: Pressable(
                  onTap: () => onChanged(m.$1),
                  semanticLabel: '${m.$3} mode',
                  child: Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(m.$2, size: 17, color: m.$1 == value ? gs.onAccent : gs.inkMuted),
                      const SizedBox(width: 6),
                      Text(m.$3, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: m.$1 == value ? gs.onAccent : gs.ink)),
                    ]),
                  ),
                ),
              ),
          ]),
        ]),
      );
    });
  }
}

class _NameField extends StatefulWidget {
  const _NameField();

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _ctrl = TextEditingController(text: context.read<OrderStore>().name);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gs = context.gs;
    return TextField(
      controller: _ctrl,
      textCapitalization: TextCapitalization.words,
      maxLength: 24,
      style: TextStyle(color: gs.ink, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: 'So we can call your order',
        hintStyle: TextStyle(color: gs.inkMuted),
        prefixIcon: Icon(Icons.person_outline_rounded, color: gs.inkMuted),
        counterText: '',
      ),
      onChanged: context.read<OrderStore>().setName,
    );
  }
}
