import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../builder/builder_screen.dart';
import '../builder/widgets/pizza_view.dart';
import 'checkout_sheet.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final pz = context.pz;
    final canPop = !embedded && Navigator.canPop(context);

    return Scaffold(
      body: SafeArea(
        bottom: !embedded,
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(children: [
                  if (canPop) PzIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                  const Spacer(),
                  Text('${cart.itemCount} item${cart.itemCount == 1 ? '' : 's'}', style: context.text.bodySmall),
                ]),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: AccentTitle(lead: 'Your ', accent: 'order'),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: cart.isEmpty ? const _EmptyCart() : const _CartList(),
                ),
              ),
              if (!cart.isEmpty)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  decoration: BoxDecoration(
                    color: pz.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(top: BorderSide(color: pz.outline)),
                  ),
                  child: Column(
                    children: [
                      const _PromoField(),
                      const SizedBox(height: 14),
                      _SummaryRow('Subtotal', cart.subtotal),
                      if (cart.discount > 0) _SummaryRow('Promo ${cart.promoCode}', -cart.discount, accent: true),
                      _SummaryRow(
                        'Delivery',
                        cart.deliveryFor(FulfilmentMode.delivery),
                        note: cart.deliveryFor(FulfilmentMode.delivery) == 0
                            ? 'Free'
                            : 'Free over ${money(Pricing.freeDeliveryThreshold)}',
                      ),
                      const SizedBox(height: 14),
                      AccentButton(
                        label: 'Checkout',
                        icon: Icons.lock_outline_rounded,
                        trailing: AnimatedPrice(
                          cart.totalFor(FulfilmentMode.delivery),
                          style: TextStyle(color: pz.onAccent, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        onTap: () => showCheckoutSheet(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartList extends StatelessWidget {
  const _CartList();

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final lines = cart.lines;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: lines.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final line = lines[i];
        return TweenAnimationBuilder<double>(
          key: ValueKey(line.id),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 380 + i * 60),
          curve: Curves.easeOutCubic,
          builder: (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
          ),
          child: Dismissible(
            key: ValueKey('d${line.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            ),
            onDismissed: (_) {
              final (index, removed) = cart.remove(line.id);
              showPzSnack(
                context,
                'Removed from cart',
                icon: Icons.delete_outline_rounded,
                action: SnackBarAction(label: 'UNDO', onPressed: () => cart.restore(index, removed)),
              );
            },
            child: _CartTile(line: line),
          ),
        );
      },
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line});
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final cart = context.read<CartController>();
    return Pressable(
      scale: 0.98,
      onTap: () => Navigator.push(context, fadeRoute(BuilderScreen(initial: line.config))),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: pz.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: pz.outline),
        ),
        child: Row(
          children: [
            PizzaView(config: line.config, diameter: 78),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.config.name ?? 'Custom pizza', style: context.text.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    '${line.config.size.label} · ${describe(line.config, maxToppings: 2)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(money(Pricing.pizza(line.config) * line.quantity),
                          style: TextStyle(fontWeight: FontWeight.w800, color: pz.accent)),
                      const Spacer(),
                      QuantityStepper(
                        value: line.quantity,
                        onChanged: (q) => cart.setQuantity(line.id, q),
                      ),
                    ],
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

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    Widget btn(IconData icon, int delta, String label) => Semantics(
          button: true,
          label: label,
          child: Pressable(
            onTap: () => onChanged(value + delta),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: pz.surfaceHigh, shape: BoxShape.circle),
              child: Icon(icon, size: 16),
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(value == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded, -1, 'Decrease quantity'),
        SizedBox(
          width: 32,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Text('$value',
                key: ValueKey(value),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
        btn(Icons.add_rounded, 1, 'Increase quantity'),
      ],
    );
  }
}

class _PromoField extends StatefulWidget {
  const _PromoField();

  @override
  State<_PromoField> createState() => _PromoFieldState();
}

class _PromoFieldState extends State<_PromoField> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final ok = context.read<CartController>().applyPromo(_controller.text);
    setState(() => _error = ok ? null : 'That code isn\'t valid — try PIZZUNE10');
    if (ok) {
      FocusScope.of(context).unfocus();
      showPzSnack(context, 'Promo applied', icon: Icons.local_offer_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final pz = context.pz;
    if (cart.promoCode != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: pz.accentSoft, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          Icon(Icons.local_offer_rounded, color: pz.accent, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text('${cart.promoCode} applied', style: const TextStyle(fontWeight: FontWeight.w700))),
          GestureDetector(
            onTap: cart.clearPromo,
            child: Icon(Icons.close_rounded, size: 18, color: pz.textMuted),
          ),
        ]),
      );
    }
    return TextField(
      controller: _controller,
      textCapitalization: TextCapitalization.characters,
      onSubmitted: (_) => _apply(),
      decoration: InputDecoration(
        hintText: 'Promo code',
        errorText: _error,
        fillColor: pz.background,
        prefixIcon: const Icon(Icons.local_offer_outlined, size: 20),
        suffixIcon: TextButton(onPressed: _apply, child: const Text('Apply')),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.note, this.accent = false});
  final String label;
  final double value;
  final String? note;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label, style: TextStyle(color: accent ? pz.accent : pz.textMuted)),
        const SizedBox(width: 6),
        Expanded(
          child: note == null
              ? const SizedBox.shrink()
              : Text('· $note',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: pz.textMuted, fontSize: 11.5)),
        ),
        AnimatedPrice(
          value,
          style: TextStyle(fontWeight: FontWeight.w700, color: accent ? pz.accent : pz.text),
        ),
      ]),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(color: pz.accentSoft, shape: BoxShape.circle),
              child: Icon(Icons.local_pizza_outlined, size: 56, color: pz.accent),
            ),
            const SizedBox(height: 20),
            Text('Your cart is hungry', style: context.text.headlineSmall),
            const SizedBox(height: 8),
            Text('Build a pizza from scratch or pick a signature.',
                textAlign: TextAlign.center, style: context.text.bodySmall),
            const SizedBox(height: 24),
            AccentButton(
              label: 'Build a pizza',
              icon: Icons.add_rounded,
              expand: false,
              height: 52,
              onTap: () => Navigator.push(context, fadeRoute(const BuilderScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
