import 'package:flutter/material.dart';

enum IngredientCategory {
  crust('Crust', 'crust', singleChoice: true),
  sauce('Sauce', 'sauce', singleChoice: true),
  cheese('Cheese', 'cheese'),
  meat('Meat', 'meats'),
  veggies('Veggies', 'veggies'),
  seafood('Seafood', 'seafood');

  const IngredientCategory(this.label, this.noun, {this.singleChoice = false});
  final String label;
  final String noun;
  final bool singleChoice;
}

/// How an ingredient is drawn on the pizza and in its thumbnail.
enum ToppingStyle {
  crust,
  sauce,
  cheeseMelt,
  cheeseShaved,
  cheeseBlue,
  pepperoni,
  ham,
  bacon,
  chicken,
  sausage,
  mushroom,
  olive,
  pepperStrip,
  onion,
  tomato,
  basil,
  corn,
  jalapeno,
  shrimp,
  tuna,
  anchovy,
  calamari,
}

enum Amount {
  light('Light', 0.6, 0.8),
  regular('Regular', 1, 1),
  extra('Extra', 1.55, 1.5);

  const Amount(this.label, this.countFactor, this.priceFactor);
  final String label;
  final double countFactor;
  final double priceFactor;
}

enum PizzaSize {
  small('S', 'Small · 10"', 9.0, 0.8, 0.8),
  medium('M', 'Medium · 12"', 11.5, 1.0, 0.9),
  large('L', 'Large · 14"', 14.5, 1.25, 1.0);

  const PizzaSize(this.short, this.label, this.basePrice, this.toppingFactor, this.visualScale);
  final String short;
  final String label;
  final double basePrice;
  final double toppingFactor;
  final double visualScale;
}

@immutable
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.style,
    required this.color,
    this.secondary,
    this.baseCount = 10,
    this.calories = 0,
    this.tags = const {},
    this.rimWidth = 0.13,
  });

  final String id;
  final String name;
  final IngredientCategory category;
  final double price;
  final ToppingStyle style;
  final Color color;
  final Color? secondary;
  final int baseCount;
  final int calories;
  final Set<String> tags;

  /// Only meaningful for crusts: rim thickness relative to radius.
  final double rimWidth;
}

/// A complete pizza recipe. Immutable; mutations produce copies.
@immutable
class PizzaConfig {
  const PizzaConfig({
    required this.size,
    required this.crustId,
    required this.sauceId,
    this.toppings = const {},
    this.name,
  });

  final PizzaSize size;
  final String crustId;
  final String sauceId;

  /// Cheeses, meats, veggies and seafood → chosen amount.
  final Map<String, Amount> toppings;

  /// Signature recipe name, or `null` for a custom build.
  final String? name;

  PizzaConfig copyWith({
    PizzaSize? size,
    String? crustId,
    String? sauceId,
    Map<String, Amount>? toppings,
    String? name,
    bool clearName = false,
  }) {
    return PizzaConfig(
      size: size ?? this.size,
      crustId: crustId ?? this.crustId,
      sauceId: sauceId ?? this.sauceId,
      toppings: toppings ?? this.toppings,
      name: clearName ? null : (name ?? this.name),
    );
  }

  /// Stable identity used to merge identical cart lines.
  String get signature {
    final keys = toppings.keys.toList()..sort();
    return '${size.name}|$crustId|$sauceId|${keys.map((k) => '$k:${toppings[k]!.name}').join(',')}';
  }

  @override
  bool operator ==(Object other) => other is PizzaConfig && other.signature == signature && other.name == name;

  @override
  int get hashCode => Object.hash(signature, name);
}

@immutable
class SignaturePizza {
  const SignaturePizza({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.config,
    required this.tags,
    this.rating = 4.8,
    this.prepMinutes = 18,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final PizzaConfig config;
  final Set<String> tags;
  final double rating;
  final int prepMinutes;
}

class CartLine {
  CartLine({required this.id, required this.config, this.quantity = 1});
  final String id;
  final PizzaConfig config;
  int quantity;
}

enum OrderStage {
  received('Order received', 'We have your order', Icons.receipt_long_rounded),
  preparing('Preparing', 'Stretching dough, adding toppings', Icons.restaurant_rounded),
  baking('In the oven', 'Stone-baked at 450°C', Icons.local_fire_department_rounded),
  onTheWay('On the way', 'Your rider is heading over', Icons.delivery_dining_rounded),
  delivered('Delivered', 'Buon appetito!', Icons.check_circle_rounded);

  const OrderStage(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

enum FulfilmentMode { delivery, pickup }

enum PaymentMethod {
  card('Card', Icons.credit_card_rounded),
  wallet('Mobile wallet', Icons.phone_iphone_rounded),
  cash('Cash on delivery', Icons.payments_rounded);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

class PizzaOrder {
  PizzaOrder({
    required this.id,
    required this.lines,
    required this.total,
    required this.placedAt,
    required this.mode,
    required this.payment,
    required this.address,
  });

  final String id;
  final List<CartLine> lines;
  final double total;
  final DateTime placedAt;
  final FulfilmentMode mode;
  final PaymentMethod payment;
  final String address;
  OrderStage stage = OrderStage.received;

  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);
}
