import 'package:flutter/material.dart';

import '../../../data/catalog.dart';
import '../../../data/models.dart';
import 'pizza_painters.dart';

/// Renders a [PizzaConfig]. When [animated] is true, toppings drop onto the
/// pizza, removed ones lift away, sauce colour cross-fades, the crust reshapes
/// and the whole pie turns slightly with each [spin] tick.
class PizzaView extends StatelessWidget {
  const PizzaView({
    super.key,
    required this.config,
    required this.diameter,
    this.animated = false,
    this.spin = 0,
    this.applySizeScale = false,
    this.shadow = true,
  });

  final PizzaConfig config;
  final double diameter;
  final bool animated;
  final int spin;

  /// Shrink small / medium pizzas so the size choice is visible.
  final bool applySizeScale;
  final bool shadow;

  static const _dur = Duration(milliseconds: 520);

  @override
  Widget build(BuildContext context) {
    final crust = Catalog.byId(config.crustId);
    final sauce = Catalog.byId(config.sauceId);

    Widget base;
    if (animated) {
      base = TweenAnimationBuilder<double>(
        tween: Tween(end: crust.rimWidth),
        duration: _dur,
        curve: Curves.easeOutCubic,
        builder: (_, rim, __) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: sauce.color),
          duration: _dur,
          builder: (_, sauceColor, __) => TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: crust.color),
            duration: _dur,
            builder: (_, crustColor, __) => CustomPaint(
              size: Size.square(diameter),
              painter: PizzaBasePainter(
                crust: 'base',
                crustColor: crustColor!,
                sauceColor: sauceColor!,
                rimWidth: rim,
                stuffed: crust.id == 'stuffed',
              ),
            ),
          ),
        ),
      );
    } else {
      base = CustomPaint(
        size: Size.square(diameter),
        painter: PizzaBasePainter(
          crust: 'base',
          crustColor: crust.color,
          sauceColor: sauce.color,
          rimWidth: crust.rimWidth,
          stuffed: crust.id == 'stuffed',
        ),
      );
    }

    final spread = (1 - crust.rimWidth) * 0.84;
    final layers = <Widget>[
      RepaintBoundary(child: base),
      for (final ing in Catalog.layerOrder)
        if (animated)
          _AnimatedToppingLayer(
            key: ValueKey(ing.id),
            ingredient: ing,
            amount: config.toppings[ing.id],
            spread: spread,
          )
        else if (config.toppings[ing.id] case final amount?)
          CustomPaint(
            size: Size.square(diameter),
            painter: ToppingPainter(ingredient: ing, amount: amount, spread: spread),
          ),
    ];

    Widget pizza = SizedBox.square(dimension: diameter, child: Stack(fit: StackFit.expand, children: layers));

    if (animated) {
      pizza = AnimatedRotation(
        turns: spin * 0.035,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutBack,
        child: pizza,
      );
    }

    if (shadow) {
      pizza = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: diameter * 0.09,
              offset: Offset(0, diameter * 0.05),
            ),
          ],
        ),
        child: pizza,
      );
    }

    if (applySizeScale) {
      pizza = AnimatedScale(
        scale: config.size.visualScale,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        child: pizza,
      );
    }

    return SizedBox.square(dimension: diameter, child: Center(child: pizza));
  }
}

class _AnimatedToppingLayer extends StatefulWidget {
  const _AnimatedToppingLayer({super.key, required this.ingredient, required this.amount, required this.spread});

  final Ingredient ingredient;
  final Amount? amount;
  final double spread;

  @override
  State<_AnimatedToppingLayer> createState() => _AnimatedToppingLayerState();
}

class _AnimatedToppingLayerState extends State<_AnimatedToppingLayer> {
  /// Keeps painting the last amount while the layer fades out.
  Amount? _lastAmount;

  @override
  void initState() {
    super.initState();
    _lastAmount = widget.amount;
  }

  @override
  void didUpdateWidget(_AnimatedToppingLayer old) {
    super.didUpdateWidget(old);
    if (widget.amount != null) _lastAmount = widget.amount;
  }

  @override
  Widget build(BuildContext context) {
    final present = widget.amount != null;
    final amount = _lastAmount;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: present ? 1 : 0,
        duration: Duration(milliseconds: present ? 260 : 320),
        child: AnimatedScale(
          scale: present ? 1 : 1.22,
          duration: Duration(milliseconds: present ? 560 : 320),
          curve: present ? Curves.easeOutBack : Curves.easeIn,
          child: amount == null
              ? const SizedBox.expand()
              : RepaintBoundary(
                  child: CustomPaint(
                    painter: ToppingPainter(ingredient: widget.ingredient, amount: amount, spread: widget.spread),
                  ),
                ),
        ),
      ),
    );
  }
}
