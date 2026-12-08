import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../state/theme_controller.dart';
import '../builder/widgets/pizza_view.dart';

/// Full-screen Theme Studio.
class ThemeStudioScreen extends StatelessWidget {
  const ThemeStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(child: PzIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context))),
        ),
        title: const Text('Theme Studio'),
        actions: [
          TextButton(
            onPressed: () => context.read<ThemeController>().reset(),
            child: const Text('Reset'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: const ResponsiveCenter(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: ThemeStudioPanel(showPreview: true),
        ),
      ),
    );
  }
}

/// Quick colour picker sheet, reachable from the builder and home.
Future<void> showThemeSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.94,
      minChildSize: 0.4,
      builder: (context, scroll) => SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: const ResponsiveCenter(child: ThemeStudioPanel()),
      ),
    ),
  );
}

class ThemeStudioPanel extends StatelessWidget {
  const ThemeStudioPanel({super.key, this.showPreview = false});
  final bool showPreview;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final pz = context.pz;
    final hsv = HSVColor.fromColor(theme.accent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPreview) ...[
          const _PreviewCard(),
          const SizedBox(height: 28),
        ] else ...[
          const AccentTitle(lead: 'Make it ', accent: 'yours'),
          const SizedBox(height: 6),
          Text('Every screen updates instantly.', style: context.text.bodySmall),
          const SizedBox(height: 22),
        ],
        Text('Signature accents', style: context.text.titleMedium),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 16,
          children: [
            for (final p in Palette.presets)
              _Swatch(
                preset: p,
                selected: p.color.argb32 == theme.accent.argb32,
                onTap: () => theme.setAccent(p.color),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: Text('Custom colour', style: context.text.titleMedium)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: pz.accentSoft, borderRadius: BorderRadius.circular(10)),
              child: Text(
                '#${(theme.accent.argb32 & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                style: TextStyle(color: pz.accent, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SaturationValueBox(
          hsv: hsv,
          onChanged: (c) => theme.setAccent(c, persist: false),
          onEnd: theme.commitAccent,
        ),
        const SizedBox(height: 16),
        _HueSlider(
          hue: hsv.hue,
          onChanged: (h) => theme.setAccent(hsv.withHue(h).toColor(), persist: false),
          onEnd: theme.commitAccent,
        ),
        const SizedBox(height: 28),
        Text('Appearance', style: context.text.titleMedium),
        const SizedBox(height: 14),
        _ModeToggle(dark: theme.isDark, onChanged: theme.setDark),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: theme.isDark
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    children: [
                      for (final t in SurfaceTone.values)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: t == SurfaceTone.values.last ? 0 : 10),
                            child: _ToneChip(tone: t, selected: theme.tone == t, onTap: () => theme.setTone(t)),
                          ),
                        ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.preset, required this.selected, required this.onTap});
  final AccentPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final onColor =
        ThemeData.estimateBrightnessForColor(preset.color) == Brightness.dark ? Colors.white : Colors.black87;
    return Semantics(
      button: true,
      selected: selected,
      label: '${preset.name} accent',
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 64,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic, // no overshoot: padding must stay >= 0
                width: 54,
                height: 54,
                padding: EdgeInsets.all(selected ? 4 : 0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: selected ? preset.color : Colors.transparent, width: 2),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: preset.color,
                    boxShadow: [BoxShadow(color: preset.color.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: Icon(Icons.check_rounded, color: onColor, size: 22),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                preset.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? pz.text : pz.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 2D picker: x = saturation, y = brightness.
class _SaturationValueBox extends StatelessWidget {
  const _SaturationValueBox({required this.hsv, required this.onChanged, required this.onEnd});
  final HSVColor hsv;
  final ValueChanged<Color> onChanged;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      const height = 150.0;
      final width = box.maxWidth;
      void update(Offset p) {
        final s = (p.dx / width).clamp(0.08, 1.0); // keep hue recoverable
        // Keep the accent legible: never fully black.
        final v = (1 - p.dy / height).clamp(0.25, 1.0);
        onChanged(hsv.withSaturation(s).withValue(v).toColor());
      }

      final thumb = Offset(hsv.saturation * width, (1 - hsv.value) * height);
      return GestureDetector(
        onPanDown: (d) => update(d.localPosition),
        onPanUpdate: (d) => update(d.localPosition),
        onPanEnd: (_) => onEnd(),
        onTapUp: (_) => onEnd(),
        child: SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white, HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor()]),
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: thumb.dx - 13,
                top: thumb.dy - 13,
                child: _Thumb(color: hsv.toColor()),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _HueSlider extends StatelessWidget {
  const _HueSlider({required this.hue, required this.onChanged, required this.onEnd});
  final double hue;
  final ValueChanged<double> onChanged;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      slider: true,
      label: 'Hue',
      value: '${hue.round()} degrees',
      child: LayoutBuilder(builder: (context, box) {
        final width = box.maxWidth;
        void update(double x) => onChanged((x / width).clamp(0.0, 1.0) * 359.9);
        return GestureDetector(
          onHorizontalDragDown: (d) => update(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => update(d.localPosition.dx),
          onHorizontalDragEnd: (_) {
            HapticFeedback.selectionClick();
            onEnd();
          },
          onTapUp: (_) => onEnd(),
          child: SizedBox(
            height: 34,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 18,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: LinearGradient(
                      colors: [for (var h = 0; h <= 360; h += 30) HSVColor.fromAHSV(1, h.toDouble() % 360, 1, 1).toColor()],
                    ),
                  ),
                ),
                Positioned(
                  left: hue / 360 * width - 13,
                  child: _Thumb(color: HSVColor.fromAHSV(1, hue, 1, 1).toColor()),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 2))],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.dark, required this.onChanged});
  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    Widget option(String label, IconData icon, bool value) {
      final selected = dark == value;
      return Expanded(
        child: Pressable(
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            height: 48,
            decoration: BoxDecoration(
              color: selected ? pz.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? pz.onAccent : pz.textMuted),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(fontWeight: FontWeight.w700, color: selected ? pz.onAccent : pz.textMuted)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: pz.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pz.outline),
      ),
      child: Row(children: [
        option('Dark', Icons.dark_mode_rounded, true),
        option('Light', Icons.light_mode_rounded, false),
      ]),
    );
  }
}

class _ToneChip extends StatelessWidget {
  const _ToneChip({required this.tone, required this.selected, required this.onTap});
  final SurfaceTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: tone.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? pz.accent : Colors.white12, width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in [tone.background, tone.surfaceHigh])
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white24)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tone.label,
                style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard();

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: pz.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: pz.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Wordmark(size: 18),
              const Spacer(),
              PzIconButton(icon: Icons.favorite_rounded, size: 36, active: true, onTap: () {}),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(child: AccentTitle(lead: 'Live ', accent: 'preview')),
              PizzaView(config: Catalog.signatures[1].config, diameter: 92),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final (i, label) in ['Crust', 'Sauce', 'Cheese'].indexed)
              Chip(
                label: Text(label),
                backgroundColor: i == 0 ? pz.accent : pz.surfaceHigh,
                labelStyle: TextStyle(color: i == 0 ? pz.onAccent : pz.text, fontWeight: FontWeight.w600),
                side: BorderSide.none,
                shape: const StadiumBorder(),
              ),
          ]),
          const SizedBox(height: 14),
          AccentButton(
            label: 'Add to order',
            height: 52,
            onTap: () {},
            trailing: Text('\$19.50', style: TextStyle(color: pz.onAccent, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
