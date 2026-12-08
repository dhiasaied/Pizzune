import 'catalog.dart';
import 'models.dart';

/// Pure pricing / nutrition rules, kept separate so they are easy to test.
abstract final class Pricing {
  static const double deliveryFee = 2.49;
  static const double freeDeliveryThreshold = 35;

  static double pizza(PizzaConfig c) {
    var total = c.size.basePrice;
    total += Catalog.byId(c.crustId).price;
    total += Catalog.byId(c.sauceId).price;
    for (final e in c.toppings.entries) {
      total += Catalog.byId(e.key).price * e.value.priceFactor * c.size.toppingFactor;
    }
    return _round(total);
  }

  static int calories(PizzaConfig c) {
    var kcal = (Catalog.byId(c.crustId).calories + Catalog.byId(c.sauceId).calories).toDouble();
    for (final e in c.toppings.entries) {
      kcal += Catalog.byId(e.key).calories * e.value.countFactor;
    }
    return (kcal * c.size.toppingFactor).round();
  }

  static double delivery(double subtotal, FulfilmentMode mode) =>
      mode == FulfilmentMode.pickup || subtotal >= freeDeliveryThreshold || subtotal == 0 ? 0 : deliveryFee;

  static double _round(double v) => (v * 100).roundToDouble() / 100;
}

String money(double v) => '\$${v.toStringAsFixed(2)}';

/// Human readable ingredient summary, e.g. "Thin · Pesto · Mushroom, Olive".
String describe(PizzaConfig c, {int maxToppings = 4}) {
  final crust = Catalog.byId(c.crustId).name;
  final sauce = Catalog.byId(c.sauceId).name;
  final names = c.toppings.keys.map((id) => Catalog.byId(id).name).toList();
  final shown = names.take(maxToppings).join(', ');
  final more = names.length > maxToppings ? ' +${names.length - maxToppings}' : '';
  return [crust, sauce, if (names.isNotEmpty) '$shown$more'].join(' · ');
}
