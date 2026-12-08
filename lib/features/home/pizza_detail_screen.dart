import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../../state/favorites_controller.dart';
import '../builder/builder_screen.dart';
import '../builder/widgets/ingredient_tile.dart';
import '../builder/widgets/pizza_view.dart';
import '../cart/cart_screen.dart';

class PizzaDetailScreen extends StatefulWidget {
  const PizzaDetailScreen({super.key, required this.pizza, required this.heroTag});
  final SignaturePizza pizza;
  final Object heroTag;

  @override
  State<PizzaDetailScreen> createState() => _PizzaDetailScreenState();
}

class _PizzaDetailScreenState extends State<PizzaDetailScreen> {
  late PizzaConfig _config = widget.pizza.config;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final fav = context.watch<FavoritesController>();
    final saved = fav.contains(_config);
    final p = widget.pizza;
    final ingredients = [
      Catalog.byId(_config.crustId),
      Catalog.byId(_config.sauceId),
      ..._config.toppings.keys.map(Catalog.byId),
    ];

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(children: [
                  PzIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context), tooltip: 'Back'),
                  const Spacer(),
                  PzIconButton(
                    icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    active: saved,
                    tooltip: 'Favourite',
                    onTap: () => fav.toggle(_config),
                  ),
                ]),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    const SizedBox(height: 8),
                    LayoutBuilder(builder: (context, box) {
                      final d = min(box.maxWidth * 0.82, 340.0);
                      return Center(
                        child: Hero(
                          tag: widget.heroTag,
                          child: PizzaView(config: _config, diameter: d, animated: true, applySizeScale: true),
                        ),
                      );
                    }),
                    const SizedBox(height: 22),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Text(p.name, style: context.text.displaySmall?.copyWith(fontSize: 30))),
                      const SizedBox(width: 12),
                      AnimatedPrice(Pricing.pizza(_config) * _qty,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: pz.accent)),
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      _Meta(icon: Icons.star_rounded, label: '${p.rating}'),
                      _Meta(icon: Icons.schedule_rounded, label: '${p.prepMinutes} min'),
                      _Meta(icon: Icons.local_fire_department_outlined, label: '${Pricing.calories(_config)} kcal'),
                    ]),
                    const SizedBox(height: 16),
                    Text(p.description, style: context.text.bodyMedium?.copyWith(color: pz.textMuted, height: 1.5)),
                    const SizedBox(height: 22),
                    Text('Size', style: context.text.titleMedium),
                    const SizedBox(height: 10),
                    Row(children: [
                      for (final s in PizzaSize.values)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: s == PizzaSize.large ? 0 : 10),
                            child: Pressable(
                              onTap: () => setState(() => _config = _config.copyWith(size: s)),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _config.size == s ? pz.accentSoft : pz.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: _config.size == s ? pz.accent : pz.outline),
                                ),
                                child: Column(children: [
                                  Text(s.short,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                          color: _config.size == s ? pz.accent : pz.text)),
                                  Text(s.label.split('·').last.trim(), style: context.text.bodySmall),
                                ]),
                              ),
                            ),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 22),
                    Text('What\'s on it', style: context.text.titleMedium),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 92,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: ingredients.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) => SizedBox(
                          width: 66,
                          child: Column(children: [
                            Container(
                              width: 58,
                              height: 58,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(color: pz.surface, shape: BoxShape.circle, border: Border.all(color: pz.outline)),
                              child: IngredientThumb(ingredient: ingredients[i]),
                            ),
                            const SizedBox(height: 6),
                            Text(ingredients[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(context, fadeRoute(BuilderScreen(initial: _config))),
                      icon: const Icon(Icons.tune_rounded),
                      label: const Text('Customise ingredients'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: pz.text,
                        minimumSize: const Size.fromHeight(52),
                        side: BorderSide(color: pz.outline),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(children: [
                  Container(
                    height: 58,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: pz.surface,
                      borderRadius: BorderRadius.circular(29),
                      border: Border.all(color: pz.outline),
                    ),
                    child: QuantityStepper(value: _qty, onChanged: (q) => setState(() => _qty = q.clamp(1, 20))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AccentButton(
                      label: 'Add to order',
                      height: 58,
                      onTap: () {
                        context.read<CartController>().add(_config, quantity: _qty);
                        showPzSnack(
                          context,
                          '$_qty × ${p.name} added',
                          action: SnackBarAction(
                            label: 'VIEW',
                            onPressed: () => Navigator.push(context, fadeRoute(const CartScreen())),
                          ),
                        );
                      },
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: pz.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: pz.accent),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
