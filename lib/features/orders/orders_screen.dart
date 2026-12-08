import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../builder/widgets/pizza_view.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final orders = cart.orders;
    final pz = context.pz;
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(child: PzIconButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context))),
        ),
        title: const Text('My orders'),
      ),
      body: ResponsiveCenter(
        child: orders.isEmpty
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.receipt_long_outlined, size: 56, color: pz.textMuted),
                  const SizedBox(height: 12),
                  Text('No orders yet', style: context.text.titleMedium),
                ]),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final o = orders[i];
                  final live = o.stage != OrderStage.delivered;
                  return Pressable(
                    scale: 0.98,
                    onTap: () => Navigator.push(context, fadeRoute(OrderTrackingScreen(orderId: o.id))),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: pz.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: live ? pz.accent : pz.outline),
                      ),
                      child: Row(children: [
                        PizzaView(config: o.lines.first.config, diameter: 58),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(o.id, style: context.text.titleMedium),
                            const SizedBox(height: 3),
                            Text('${o.itemCount} item${o.itemCount == 1 ? '' : 's'} · ${money(o.total)}',
                                style: context.text.bodySmall),
                          ]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: live ? pz.accentSoft : pz.surfaceHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(o.stage.title,
                              style: TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.w700, color: live ? pz.accent : pz.textMuted)),
                        ),
                      ]),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
