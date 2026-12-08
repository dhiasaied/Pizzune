import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../../state/favorites_controller.dart';
import '../builder/builder_screen.dart';
import '../builder/widgets/pizza_view.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.onBuild});
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesController>();
    final pz = context.pz;
    final items = fav.items;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
                child: AccentTitle(lead: 'Saved ', accent: 'favourites'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Your go-to builds, one tap from the oven.', style: context.text.bodySmall),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(color: pz.accentSoft, shape: BoxShape.circle),
                              child: Icon(Icons.favorite_border_rounded, size: 50, color: pz.accent),
                            ),
                            const SizedBox(height: 18),
                            Text('No favourites yet', style: context.text.headlineSmall),
                            const SizedBox(height: 8),
                            Text('Tap the heart while building to save a pizza here.',
                                textAlign: TextAlign.center, style: context.text.bodySmall),
                            const SizedBox(height: 22),
                            AccentButton(label: 'Start building', expand: false, height: 52, onTap: onBuild),
                          ]),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final s = items[i];
                          return Pressable(
                            scale: 0.98,
                            onTap: () => Navigator.push(context, fadeRoute(BuilderScreen(initial: s.config))),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: pz.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: pz.outline),
                              ),
                              child: Row(children: [
                                PizzaView(config: s.config, diameter: 74),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(s.title, style: context.text.titleMedium),
                                    const SizedBox(height: 3),
                                    Text(describe(s.config, maxToppings: 3),
                                        maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                                    const SizedBox(height: 6),
                                    Text(money(Pricing.pizza(s.config)),
                                        style: TextStyle(fontWeight: FontWeight.w800, color: pz.accent)),
                                  ]),
                                ),
                                Column(children: [
                                  PzIconButton(
                                    icon: Icons.add_shopping_cart_rounded,
                                    size: 38,
                                    active: true,
                                    tooltip: 'Add to cart',
                                    onTap: () {
                                      context.read<CartController>().add(s.config);
                                      showPzSnack(context, '${s.title} added to cart');
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  PzIconButton(
                                    icon: Icons.delete_outline_rounded,
                                    size: 38,
                                    tooltip: 'Remove',
                                    onTap: () => fav.remove(s.id),
                                  ),
                                ]),
                              ]),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
