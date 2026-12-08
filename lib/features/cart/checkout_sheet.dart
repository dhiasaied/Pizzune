import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/cart_controller.dart';
import '../orders/order_tracking_screen.dart';

Future<void> showCheckoutSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _CheckoutSheet(),
  );
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet();

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  FulfilmentMode _mode = FulfilmentMode.delivery;
  PaymentMethod _payment = PaymentMethod.card;
  final _address = TextEditingController(text: '12 Via Roma, Apt 4');
  bool _placing = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (_mode == FulfilmentMode.delivery && _address.text.trim().isEmpty) {
      showPzSnack(context, 'Add a delivery address', icon: Icons.error_outline_rounded);
      return;
    }
    setState(() => _placing = true);
    HapticFeedback.mediumImpact();
    // Simulated network round-trip.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final order = context.read<CartController>().placeOrder(
          mode: _mode,
          payment: _payment,
          address: _mode == FulfilmentMode.pickup ? 'Pizzune · Centro' : _address.text.trim(),
        );
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(fadeRoute(OrderTrackingScreen(orderId: order.id)));
  }

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final cart = context.watch<CartController>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Checkout', style: context.text.headlineSmall),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: pz.background, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  for (final m in FulfilmentMode.values)
                    Expanded(
                      child: Pressable(
                        onTap: () => setState(() => _mode = m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _mode == m ? pz.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(
                              m == FulfilmentMode.delivery ? Icons.delivery_dining_rounded : Icons.storefront_rounded,
                              size: 18,
                              color: _mode == m ? pz.onAccent : pz.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                m == FulfilmentMode.delivery ? 'Delivery · 25 min' : 'Pickup · 15 min',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: _mode == m ? pz.onAccent : pz.textMuted,
                                ),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: _mode == FulfilmentMode.delivery
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: TextField(
                          controller: _address,
                          decoration: InputDecoration(
                            labelText: 'Delivery address',
                            fillColor: pz.background,
                            prefixIcon: const Icon(Icons.location_on_outlined),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(children: [
                          Icon(Icons.storefront_rounded, color: pz.accent),
                          const SizedBox(width: 10),
                          const Expanded(child: Text('Pizzune Centro · 3 Piazza del Forno')),
                        ]),
                      ),
              ),
              const SizedBox(height: 22),
              Text('Payment', style: context.text.titleMedium),
              const SizedBox(height: 10),
              for (final p in PaymentMethod.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Pressable(
                    scale: 0.98,
                    onTap: () => setState(() => _payment = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: _payment == p ? pz.accentSoft : pz.background,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _payment == p ? pz.accent : pz.outline),
                      ),
                      child: Row(children: [
                        Icon(p.icon, color: _payment == p ? pz.accent : pz.textMuted),
                        const SizedBox(width: 12),
                        Expanded(child: Text(p.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            _payment == p ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            key: ValueKey(_payment == p),
                            color: _payment == p ? pz.accent : pz.textMuted,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              AccentButton(
                label: _placing ? 'Placing order…' : 'Place order',
                icon: _placing ? null : Icons.check_rounded,
                trailing: _placing
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: pz.onAccent),
                      )
                    : AnimatedPrice(cart.totalFor(_mode),
                        style: TextStyle(color: pz.onAccent, fontWeight: FontWeight.w800, fontSize: 16)),
                onTap: _placing ? null : _place,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
