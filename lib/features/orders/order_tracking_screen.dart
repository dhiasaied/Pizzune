import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/pz_colors.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/pricing.dart';
import '../../state/cart_controller.dart';
import '../builder/widgets/pizza_view.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final order = cart.orders.firstWhere((o) => o.id == orderId);
    final pz = context.pz;
    final stages = OrderStage.values
        .where((s) => order.mode == FulfilmentMode.delivery || s != OrderStage.onTheWay)
        .toList();
    final current = stages.indexOf(order.stage);
    final done = order.stage == OrderStage.delivered;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Row(children: [
                PzIconButton(
                  icon: Icons.close_rounded,
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  tooltip: 'Close',
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: pz.surface, borderRadius: BorderRadius.circular(14)),
                  child: Text(order.id, style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                ),
              ]),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, if (current != null) current],
                ),
                child: AccentTitle(
                  key: ValueKey(order.stage),
                  lead: done ? 'Buon ' : '${order.stage.title.split(' ').first} ',
                  accent: done ? 'appetito!' : order.stage.title.split(' ').skip(1).join(' ').ifEmpty('now'),
                ),
              ),
              const SizedBox(height: 6),
              Text(order.stage.subtitle, style: context.text.bodySmall),
              const SizedBox(height: 26),
              Center(child: _OvenAnimation(order: order)),
              const SizedBox(height: 28),
              _ProgressBar(value: (current + 1) / stages.length),
              const SizedBox(height: 22),
              for (final (i, s) in stages.indexed)
                _StageRow(stage: s, state: i < current ? 1 : (i == current ? 0 : -1), last: i == stages.length - 1),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: pz.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: pz.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Detail(icon: order.mode == FulfilmentMode.delivery ? Icons.location_on_outlined : Icons.storefront_rounded, text: order.address),
                    _Detail(icon: order.payment.icon, text: order.payment.label),
                    _Detail(icon: Icons.receipt_long_outlined, text: '${order.itemCount} pizza${order.itemCount == 1 ? '' : 's'} · ${money(order.total)}'),
                  ],
                ),
              ),
              if (done) ...[
                const SizedBox(height: 18),
                AccentButton(
                  label: 'Order again',
                  icon: Icons.replay_rounded,
                  onTap: () {
                    cart.reorder(order);
                    showPzSnack(context, 'Added to your cart');
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// A pizza that turns while in the oven, glowing in the accent colour.
class _OvenAnimation extends StatefulWidget {
  const _OvenAnimation({required this.order});
  final PizzaOrder order;

  @override
  State<_OvenAnimation> createState() => _OvenAnimationState();
}

class _OvenAnimationState extends State<_OvenAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final config = widget.order.lines.first.config;
    final hot = widget.order.stage == OrderStage.baking;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final pulse = 0.5 + 0.5 * sin(_c.value * pi * 8);
        return Container(
          width: 230,
          height: 230,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              (hot ? const Color(0xFFFF6A1F) : pz.accent).withValues(alpha: 0.18 + (hot ? 0.18 * pulse : 0)),
              Colors.transparent,
            ]),
          ),
          alignment: Alignment.center,
          child: Transform.rotate(angle: _c.value * pi * 2, child: child),
        );
      },
      child: PizzaView(config: config, diameter: 190),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 8,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(
            value: v,
            backgroundColor: pz.surfaceHigh,
            valueColor: AlwaysStoppedAnimation(pz.accent),
          ),
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({required this.stage, required this.state, required this.last});
  final OrderStage stage;

  /// 1 = done, 0 = current, -1 = upcoming.
  final int state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final color = state >= 0 ? pz.accent : pz.textMuted.withValues(alpha: 0.4);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: state == 1 ? pz.accent : (state == 0 ? pz.accentSoft : pz.surface),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: state == 0 ? 2 : 1),
              ),
              child: Icon(state == 1 ? Icons.check_rounded : stage.icon,
                  size: 18, color: state == 1 ? pz.onAccent : color),
            ),
            if (!last)
              Expanded(
                child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: state == 1 ? pz.accent : pz.outline,
                ),
              ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 7, bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(stage.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: state >= 0 ? pz.text : pz.textMuted,
                      )),
                  if (state == 0) ...[
                    const SizedBox(height: 2),
                    Text(stage.subtitle, style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Icon(icon, size: 19, color: context.pz.accent),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ]),
    );
  }
}
