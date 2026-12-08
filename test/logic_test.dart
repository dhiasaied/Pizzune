import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pizzune/core/theme/palette.dart';
import 'package:pizzune/data/catalog.dart';
import 'package:pizzune/data/models.dart';
import 'package:pizzune/data/pricing.dart';
import 'package:pizzune/state/builder_controller.dart';
import 'package:pizzune/state/cart_controller.dart';
import 'package:pizzune/state/favorites_controller.dart';
import 'package:pizzune/state/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Pricing', () {
    test('base medium classic tomato is the size base price', () {
      expect(Pricing.pizza(Catalog.defaultBuild), PizzaSize.medium.basePrice);
    });

    test('toppings scale with amount and size', () {
      const regular = PizzaConfig(size: PizzaSize.medium, crustId: 'classic', sauceId: 'tomato', toppings: {'pepperoni': Amount.regular});
      const extraLarge = PizzaConfig(size: PizzaSize.large, crustId: 'classic', sauceId: 'tomato', toppings: {'pepperoni': Amount.extra});
      expect(Pricing.pizza(regular), 11.5 + 2);
      expect(Pricing.pizza(extraLarge), closeTo(14.5 + 2 * 1.5 * 1.25, 0.001));
    });

    test('free delivery above threshold and for pickup', () {
      expect(Pricing.delivery(10, FulfilmentMode.delivery), Pricing.deliveryFee);
      expect(Pricing.delivery(40, FulfilmentMode.delivery), 0);
      expect(Pricing.delivery(10, FulfilmentMode.pickup), 0);
    });
  });

  group('BuilderController', () {
    test('toggling a topping adds it, focuses it, and removing clears it', () {
      final b = BuilderController();
      final cheese = Catalog.byId('mozzarella');
      b.setCategory(IngredientCategory.cheese);
      b.toggle(cheese);
      expect(b.config.toppings[cheese.id], Amount.regular);
      expect(b.focused?.id, cheese.id);
      b.setAmount(cheese.id, Amount.extra);
      expect(b.amountOf(cheese.id), Amount.extra);
      b.toggle(cheese);
      expect(b.config.toppings.containsKey(cheese.id), isFalse);
      expect(b.focused, isNull);
    });

    test('crust and sauce are single choice and edits clear the signature name', () {
      final b = BuilderController(initial: Catalog.signatures.first.config);
      expect(b.config.name, isNotNull);
      b.toggle(Catalog.byId('thin'));
      expect(b.config.crustId, 'thin');
      expect(b.config.name, isNull);
    });

    test('surprise always produces a valid pizza', () {
      final b = BuilderController();
      for (var seed = 0; seed < 200; seed++) {
        b.surprise(seed * 7919);
        expect(Pricing.pizza(b.config), greaterThan(0));
        for (final id in b.config.toppings.keys) {
          expect(Catalog.byId(id).category.singleChoice, isFalse);
        }
      }
    });
  });

  group('CartController', () {
    test('identical pizzas merge, promo applies, undo restores', () {
      final cart = CartController();
      final c = Catalog.signatures.first.config;
      cart.add(c);
      cart.add(c);
      expect(cart.lines.length, 1);
      expect(cart.itemCount, 2);
      expect(cart.applyPromo('nope'), isFalse);
      expect(cart.applyPromo('pizzune10'), isTrue);
      expect(cart.discount, closeTo(cart.subtotal * 0.1, 0.001));
      final (i, line) = cart.remove(cart.lines.first.id);
      expect(cart.isEmpty, isTrue);
      cart.restore(i, line);
      expect(cart.itemCount, 2);
      cart.dispose();
    });

    test('placing an order clears the cart and advances stages', () async {
      final cart = CartController(stageInterval: const Duration(milliseconds: 10));
      cart.add(Catalog.signatures[1].config);
      final order = cart.placeOrder(mode: FulfilmentMode.pickup, payment: PaymentMethod.cash, address: 'x');
      expect(cart.isEmpty, isTrue);
      expect(cart.activeOrder, order);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(order.stage, OrderStage.delivered);
      expect(cart.activeOrder, isNull);
      cart.dispose();
    });
  });

  test('favourites toggle', () {
    final f = FavoritesController();
    final c = Catalog.signatures[2].config;
    expect(f.toggle(c), isTrue);
    expect(f.contains(c), isTrue);
    expect(f.toggle(c), isFalse);
    expect(f.items, isEmpty);
  });

  test('theme controller persists accent and appearance', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final t = ThemeController(prefs);
    const fig = Color(0xFFA463F2);
    t.setAccent(fig);
    t.setDark(false);
    t.setTone(SurfaceTone.espresso);
    final restored = ThemeController(prefs);
    expect(restored.accent.argb32, fig.argb32);
    expect(restored.isDark, isFalse);
    expect(restored.tone, SurfaceTone.espresso);
    expect(restored.theme.colorScheme.primary.argb32, fig.argb32);
  });
}
