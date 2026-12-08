import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/cart_controller.dart';
import '../../state/favorites_controller.dart';
import '../cart/cart_screen.dart';
import '../profile/theme_studio.dart';
import 'widgets/ingredient_tile.dart';
import 'widgets/pizza_view.dart';

/// "Build your pizza": the heart of Pizzune.
class BuilderScreen extends StatelessWidget {
  const BuilderScreen({super.key, this.initial, this.heroTag, this.embedded = false});

  final PizzaConfig? initial;
  final Object? heroTag;

  /// True when shown as a tab (no back button, no route pop on add).
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BuilderController(initial: initial),
      child: _BuilderView(heroTag: heroTag, embedded: embedded),
    );
  }
}

class _BuilderView extends StatelessWidget {
  const _BuilderView({this.heroTag, required this.embedded});
  final Object? heroTag;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: !embedded,
        child: ResponsiveCenter(
          child: Column(
            children: [
              _TopBar(embedded: embedded),
              const _TitleRow(),
              Expanded(child: _PizzaStage(heroTag: heroTag)),
              const _AmountSelector(),
              const _CategoryTabs(),
              const SizedBox(height: 12),
              const _IngredientStrip(),
              _OrderBar(embedded: embedded),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.embedded});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartController, int>((c) => c.itemCount);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          if (!embedded && Navigator.canPop(context))
            PzIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context), tooltip: 'Back')
          else
            PzIconButton(icon: Icons.palette_outlined, onTap: () => showThemeSheet(context), tooltip: 'Theme colours'),
          const Spacer(),
          const Wordmark(),
          const Spacer(),
          if (!embedded && Navigator.canPop(context)) ...[
            PzIconButton(icon: Icons.palette_outlined, onTap: () => showThemeSheet(context), size: 40, tooltip: 'Theme colours'),
            const SizedBox(width: 8),
          ],
          PzIconButton(
            icon: Icons.shopping_bag_outlined,
            badge: count,
            tooltip: 'Cart',
            onTap: () => Navigator.push(context, fadeRoute(const CartScreen())),
          ),
        ],
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow();

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final pz = context.pz;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AccentTitle(lead: 'Build your ', accent: 'pizza'),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    b.config.name != null ? 'Based on ${b.config.name}' : '${b.config.size.label} · custom',
                    key: ValueKey('${b.config.name}${b.config.size}'),
                    style: TextStyle(color: pz.textMuted, fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          _SizeSelector(value: b.config.size, onChanged: b.setSize),
        ],
      ),
    );
  }
}

class _SizeSelector extends StatelessWidget {
  const _SizeSelector({required this.value, required this.onChanged});
  final PizzaSize value;
  final ValueChanged<PizzaSize> onChanged;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    const item = 38.0;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: pz.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pz.outline),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            left: value.index * item,
            top: 0,
            child: Container(
              width: item,
              height: item,
              decoration: BoxDecoration(gradient: pz.accentGradient, shape: BoxShape.circle),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in PizzaSize.values)
                Semantics(
                  button: true,
                  selected: s == value,
                  label: s.label,
                  child: Pressable(
                    onTap: () => onChanged(s),
                    child: SizedBox.square(
                      dimension: item,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: s == value ? pz.onAccent : pz.textMuted,
                          ),
                          child: Text(s.short),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PizzaStage extends StatelessWidget {
  const _PizzaStage({this.heroTag});
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final pz = context.pz;
    return LayoutBuilder(builder: (context, box) {
      final diameter = min(box.maxWidth * 0.84, box.maxHeight * 0.92).clamp(120.0, 440.0);
      Widget pizza = PizzaView(
        config: b.config,
        diameter: diameter,
        animated: true,
        applySizeScale: true,
        spin: b.spin,
      );
      if (heroTag != null) pizza = Hero(tag: heroTag!, child: pizza);

      return Stack(
        alignment: Alignment.center,
        children: [
          // Halo in the accent colour behind the pie.
          Container(
            width: diameter * 1.05,
            height: diameter * 1.05,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [pz.accent.withValues(alpha: 0.22), pz.accent.withValues(alpha: 0)]),
            ),
          ),
          Container(
            width: diameter * 0.98,
            height: diameter * 0.98,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: pz.outline, width: 1.2),
            ),
          ),
          pizza,
          Positioned(
            left: 16,
            bottom: 4,
            child: _InfoChip(icon: Icons.local_fire_department_outlined, label: '${b.calories} kcal'),
          ),
          Positioned(
            right: 16,
            bottom: 0,
            child: Row(
              children: [
                PzIconButton(
                  icon: Icons.restart_alt_rounded,
                  size: 38,
                  tooltip: 'Start over',
                  onTap: b.reset,
                ),
                const SizedBox(width: 8),
                PzIconButton(
                  icon: Icons.casino_outlined,
                  size: 38,
                  tooltip: 'Surprise me',
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    b.surprise(Random().nextInt(1 << 20));
                  },
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: pz.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pz.outline),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: pz.accent),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: pz.text)),
      ]),
    );
  }
}

/// Light / Regular / Extra for the most recently added topping.
class _AmountSelector extends StatelessWidget {
  const _AmountSelector();

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final pz = context.pz;
    final focused = b.focused;
    final hint = 'Choose your ${b.category.noun}';

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: focused == null
            ? Row(children: [
                Flexible(
                  child: Text(hint,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: pz.textMuted, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    b.category.singleChoice ? 'Pick one' : 'Tap to add or remove',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: pz.accent, fontWeight: FontWeight.w600, fontSize: 12.5),
                  ),
                ),
              ])
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      focused.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: pz.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: pz.outline),
                    ),
                    child: Row(
                      children: [
                        for (final a in Amount.values)
                          Pressable(
                            onTap: () => b.setAmount(focused.id, a),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                color: b.amountOf(focused.id) == a ? pz.accentSoft : Colors.transparent,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: b.amountOf(focused.id) == a ? pz.accent : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                a.label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: b.amountOf(focused.id) == a ? pz.accent : pz.textMuted,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs();

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final pz = context.pz;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: IngredientCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = IngredientCategory.values[i];
          final selected = c == b.category;
          final count = c.singleChoice ? 0 : b.selectedCountIn(c);
          return Pressable(
            onTap: () => b.setCategory(c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? pz.text : pz.surface,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(color: selected ? Colors.transparent : pz.outline),
              ),
              child: Row(
                children: [
                  Text(
                    c.label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: selected ? pz.background : pz.text,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: pz.accent, shape: BoxShape.circle),
                      child: Text('$count',
                          style: TextStyle(fontSize: 10, color: pz.onAccent, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IngredientStrip extends StatelessWidget {
  const _IngredientStrip();

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final items = Catalog.inCategory(b.category);
    return SizedBox(
      height: 128,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(anim),
            child: child,
          ),
        ),
        child: ListView.separated(
          key: ValueKey(b.category),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) => IngredientTile(
            ingredient: items[i],
            selected: b.isSelected(items[i]),
            amount: b.amountOf(items[i].id),
            sizeFactor: b.config.size.toppingFactor,
            onTap: () {
              HapticFeedback.lightImpact();
              b.toggle(items[i]);
            },
          ),
        ),
      ),
    );
  }
}

class _OrderBar extends StatelessWidget {
  const _OrderBar({required this.embedded});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final fav = context.watch<FavoritesController>();
    final pz = context.pz;
    final saved = fav.contains(b.config);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          PzIconButton(
            icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            active: saved,
            size: 58,
            tooltip: saved ? 'Remove from favourites' : 'Save to favourites',
            onTap: () {
              final now = fav.toggle(b.config);
              showPzSnack(context, now ? 'Saved to favourites' : 'Removed from favourites',
                  icon: now ? Icons.favorite_rounded : Icons.heart_broken_outlined);
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AccentButton(
              label: 'Add to order',
              icon: Icons.add_shopping_cart_rounded,
              height: 58,
              trailing: AnimatedPrice(b.price, style: TextStyle(color: pz.onAccent, fontWeight: FontWeight.w800, fontSize: 16)),
              onTap: () {
                HapticFeedback.mediumImpact();
                context.read<CartController>().add(b.config);
                showPzSnack(
                  context,
                  '${b.config.name ?? 'Your pizza'} is in the cart',
                  action: SnackBarAction(
                    label: 'VIEW',
                    textColor: pz.accent,
                    onPressed: () => Navigator.push(context, fadeRoute(const CartScreen())),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
