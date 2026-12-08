import 'package:flutter/material.dart';

import '../../../core/theme/pz_colors.dart';
import '../../../core/widgets/common.dart';
import '../../../data/models.dart';
import '../../../data/pricing.dart';
import 'pizza_painters.dart';

class IngredientThumb extends StatelessWidget {
  const IngredientThumb({super.key, required this.ingredient, this.size = 64});
  final Ingredient ingredient;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: IngredientThumbPainter(ingredient)),
    );
  }
}

class IngredientTile extends StatelessWidget {
  const IngredientTile({
    super.key,
    required this.ingredient,
    required this.selected,
    required this.onTap,
    this.amount,
    this.sizeFactor = 1,
  });

  final Ingredient ingredient;
  final bool selected;
  final Amount? amount;
  final double sizeFactor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pz = context.pz;
    final price = ingredient.price * sizeFactor * (amount?.priceFactor ?? 1);
    return Semantics(
      button: true,
      selected: selected,
      label: '${ingredient.name}, ${price == 0 ? 'included' : money(price)}',
      child: Pressable(
        onTap: onTap,
        scale: 0.92,
        child: SizedBox(
          width: 78,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? pz.accentSoft : pz.surface,
                      border: Border.all(color: selected ? pz.accent : pz.outline, width: selected ? 2 : 1),
                      boxShadow: selected
                          ? [BoxShadow(color: pz.accent.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))]
                          : null,
                    ),
                    child: AnimatedScale(
                      scale: selected ? 1.06 : 1,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: IngredientThumb(ingredient: ingredient),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: pz.accent,
                          shape: BoxShape.circle,
                          border: Border.all(color: pz.background, width: 2),
                        ),
                        child: Icon(Icons.check_rounded, size: 13, color: pz.onAccent),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                ingredient.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? pz.text : pz.text.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                price == 0 ? 'Included' : '+${money(price)}',
                style: TextStyle(fontSize: 11, color: selected ? pz.accent : pz.textMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
