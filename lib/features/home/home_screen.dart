import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../builder/widgets/pizza_view.dart';
import '../cart/cart_screen.dart';
import '../orders/order_tracking_screen.dart';
import '../profile/theme_studio.dart';
import 'pizza_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onBuild});

  /// Switches the shell to the Build tab.
  final VoidCallback onBuild;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _filter = 'all';
  String _query = '';

  List<SignaturePizza> get _visible => Catalog.signatures.where((p) {
        final matchesFilter = _filter == 'all' || p.tags.contains(_filter);
        final q = _query.toLowerCase();
        final matchesQuery = q.isEmpty || p.name.toLowerCase().contains(q) || p.tagline.toLowerCase().contains(q);
        return matchesFilter && matchesQuery;
      }).toList();

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final cartCount = context.select<CartController, int>((c) => c.itemCount);
    // Watch (not select): the active order mutates its stage in place.
    final active = context.watch<CartController>().activeOrder;
    final visible = _visible;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 760,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList.list(children: [
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_greeting, style: context.text.bodySmall),
                        const SizedBox(height: 2),
                        Row(children: [
                          Icon(Icons.location_on_rounded, size: 16, color: pz.accent),
                          const SizedBox(width: 4),
                          const Flexible(
                            child: Text('12 Via Roma', overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ]),
                      ]),
                    ),
                    PzIconButton(icon: Icons.palette_outlined, tooltip: 'Theme colours', onTap: () => showThemeSheet(context)),
                    const SizedBox(width: 10),
                    PzIconButton(
                      icon: Icons.shopping_bag_outlined,
                      badge: cartCount,
                      tooltip: 'Cart',
                      onTap: () => Navigator.push(context, fadeRoute(const CartScreen())),
                    ),
                  ]),
                  const SizedBox(height: 22),
                  const AccentTitle(lead: 'Hot, fresh\n& entirely ', accent: 'yours'),
                  const SizedBox(height: 18),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search pizzas, toppings…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (active != null) ...[
                    _ActiveOrderBanner(order: active),
                    const SizedBox(height: 14),
                  ],
                  _BuildBanner(onTap: widget.onBuild),
                  const SizedBox(height: 26),
                  const SectionHeader('Signature pizzas'),
                  const SizedBox(height: 12),
                ]),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final e in Catalog.menuFilters.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Pressable(
                            onTap: () => setState(() => _filter = e.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _filter == e.key ? pz.accent : pz.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: _filter == e.key ? Colors.transparent : pz.outline),
                              ),
                              child: Text(
                                e.value,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: _filter == e.key ? pz.onAccent : pz.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                sliver: visible.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('Nothing matches — try building your own!', style: context.text.bodySmall)),
                        ),
                      )
                    : SliverLayoutBuilder(builder: (context, constraints) {
                        final columns = max(2, (constraints.crossAxisExtent / 240).floor());
                        return SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.66,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => _SignatureCard(pizza: visible[i], index: i),
                            childCount: visible.length,
                          ),
                        );
                      }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildBanner extends StatefulWidget {
  const _BuildBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_BuildBanner> createState() => _BuildBannerState();
}

class _BuildBannerState extends State<_BuildBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Pressable(
      scale: 0.98,
      onTap: widget.onTap,
      child: Container(
        height: 186,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: pz.accentGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: pz.accent.withValues(alpha: 0.3), blurRadius: 30, offset: const Offset(0, 14))],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -20,
              bottom: -20,
              child: RotationTransition(
                turns: _spin,
                child: PizzaView(config: Catalog.signatures[2].config, diameter: 210),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: pz.onAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('30+ ingredients',
                        style: TextStyle(color: pz.onAccent, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 170,
                    child: Text(
                      'Build it your way',
                      style: context.text.headlineSmall?.copyWith(color: pz.onAccent, height: 1.05),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Start building', style: TextStyle(color: pz.onAccent, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: pz.onAccent),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner({required this.order});
  final PizzaOrder order;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Pressable(
      scale: 0.98,
      onTap: () => Navigator.push(context, fadeRoute(OrderTrackingScreen(orderId: order.id))),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pz.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: pz.accent.withValues(alpha: 0.6)),
        ),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: pz.accentSoft, shape: BoxShape.circle),
            child: Icon(order.stage.icon, color: pz.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(order.stage.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${order.id} · tap to track', style: context.text.bodySmall),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: pz.textMuted),
        ]),
      ),
    );
  }
}

class _SignatureCard extends StatelessWidget {
  const _SignatureCard({required this.pizza, required this.index});
  final SignaturePizza pizza;
  final int index;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final tag = 'sig-${pizza.id}';
    return TweenAnimationBuilder<double>(
      key: ValueKey(pizza.id),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      child: Pressable(
        scale: 0.97,
        onTap: () => Navigator.push(context, fadeRoute(PizzaDetailScreen(pizza: pizza, heroTag: tag))),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: pz.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: pz.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: Hero(
                      tag: tag,
                      child: PizzaView(config: pizza.config, diameter: min(box.maxWidth, box.maxHeight)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(pizza.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
              const SizedBox(height: 2),
              Text(pizza.tagline, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(children: [
                      Text(money(Pricing.pizza(pizza.config)),
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: pz.text)),
                      const SizedBox(width: 8),
                      Icon(Icons.star_rounded, size: 15, color: pz.accent),
                      Text(' ${pizza.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Add ${pizza.name} to cart',
                  child: Pressable(
                    onTap: () {
                      context.read<CartController>().add(pizza.config);
                      showPzSnack(context, '${pizza.name} added');
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(gradient: pz.accentGradient, shape: BoxShape.circle),
                      child: Icon(Icons.add_rounded, size: 20, color: pz.onAccent),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
