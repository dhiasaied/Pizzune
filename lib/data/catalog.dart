import 'package:flutter/material.dart';

import 'models.dart';

/// Static menu data. In production this would come from an API; the rest of
/// the app only talks to [Catalog], so swapping the source is local.
abstract final class Catalog {
  static const List<Ingredient> ingredients = [
    // ── Crusts ────────────────────────────────────────────────────────────
    Ingredient(id: 'classic', name: 'Classic', category: IngredientCategory.crust, price: 0, style: ToppingStyle.crust, color: Color(0xFFE2AE62), rimWidth: 0.13, calories: 540),
    Ingredient(id: 'thin', name: 'Thin', category: IngredientCategory.crust, price: 0, style: ToppingStyle.crust, color: Color(0xFFD99F55), rimWidth: 0.07, calories: 420),
    Ingredient(id: 'pan', name: 'Thick pan', category: IngredientCategory.crust, price: 1.5, style: ToppingStyle.crust, color: Color(0xFFE8B66C), rimWidth: 0.18, calories: 690),
    Ingredient(id: 'stuffed', name: 'Stuffed crust', category: IngredientCategory.crust, price: 2.5, style: ToppingStyle.crust, color: Color(0xFFEDBE75), secondary: Color(0xFFFFF4D6), rimWidth: 0.19, calories: 760),
    Ingredient(id: 'glutenfree', name: 'Gluten-free', category: IngredientCategory.crust, price: 2, style: ToppingStyle.crust, color: Color(0xFFCB9A5E), rimWidth: 0.1, calories: 480, tags: {'gf'}),

    // ── Sauces ────────────────────────────────────────────────────────────
    Ingredient(id: 'tomato', name: 'San Marzano', category: IngredientCategory.sauce, price: 0, style: ToppingStyle.sauce, color: Color(0xFFD23A22), calories: 60),
    Ingredient(id: 'arrabbiata', name: 'Arrabbiata', category: IngredientCategory.sauce, price: 0.5, style: ToppingStyle.sauce, color: Color(0xFFB8261A), calories: 70, tags: {'spicy'}),
    Ingredient(id: 'pesto', name: 'Basil pesto', category: IngredientCategory.sauce, price: 1, style: ToppingStyle.sauce, color: Color(0xFF5E8F2E), calories: 120),
    Ingredient(id: 'cream', name: 'Garlic cream', category: IngredientCategory.sauce, price: 1, style: ToppingStyle.sauce, color: Color(0xFFF2E6CC), calories: 140),
    Ingredient(id: 'bbq', name: 'Smoky BBQ', category: IngredientCategory.sauce, price: 0.5, style: ToppingStyle.sauce, color: Color(0xFF6E2A14), calories: 90),

    // ── Cheese ────────────────────────────────────────────────────────────
    Ingredient(id: 'mozzarella', name: 'Mozzarella', category: IngredientCategory.cheese, price: 1.5, style: ToppingStyle.cheeseMelt, color: Color(0xFFFFF3D6), secondary: Color(0xFFF5D58E), baseCount: 16, calories: 180),
    Ingredient(id: 'burrata', name: 'Burrata', category: IngredientCategory.cheese, price: 3, style: ToppingStyle.cheeseMelt, color: Color(0xFFFFFCF4), secondary: Color(0xFFEDE3CF), baseCount: 5, calories: 210),
    Ingredient(id: 'cheddar', name: 'Cheddar', category: IngredientCategory.cheese, price: 1.5, style: ToppingStyle.cheeseMelt, color: Color(0xFFF6A93B), secondary: Color(0xFFE08A1E), baseCount: 12, calories: 200),
    Ingredient(id: 'parmesan', name: 'Parmesan', category: IngredientCategory.cheese, price: 1.5, style: ToppingStyle.cheeseShaved, color: Color(0xFFF6E7B4), secondary: Color(0xFFE2C982), baseCount: 22, calories: 110),
    Ingredient(id: 'gorgonzola', name: 'Gorgonzola', category: IngredientCategory.cheese, price: 2, style: ToppingStyle.cheeseBlue, color: Color(0xFFF4EEDC), secondary: Color(0xFF5E7F86), baseCount: 9, calories: 160),

    // ── Meat ──────────────────────────────────────────────────────────────
    Ingredient(id: 'pepperoni', name: 'Pepperoni', category: IngredientCategory.meat, price: 2, style: ToppingStyle.pepperoni, color: Color(0xFFB7271C), secondary: Color(0xFF8A1A12), baseCount: 11, calories: 140),
    Ingredient(id: 'ham', name: 'Prosciutto', category: IngredientCategory.meat, price: 2.5, style: ToppingStyle.ham, color: Color(0xFFE88B8B), secondary: Color(0xFFFBD6CF), baseCount: 7, calories: 110),
    Ingredient(id: 'bacon', name: 'Bacon', category: IngredientCategory.meat, price: 2, style: ToppingStyle.bacon, color: Color(0xFFB3412F), secondary: Color(0xFFF2C5A8), baseCount: 8, calories: 160),
    Ingredient(id: 'chicken', name: 'Grilled chicken', category: IngredientCategory.meat, price: 2.5, style: ToppingStyle.chicken, color: Color(0xFFE9C79A), secondary: Color(0xFFA9692F), baseCount: 10, calories: 130),
    Ingredient(id: 'sausage', name: 'Fennel sausage', category: IngredientCategory.meat, price: 2, style: ToppingStyle.sausage, color: Color(0xFF8E4B2C), secondary: Color(0xFFB66A43), baseCount: 12, calories: 170),

    // ── Veggies ───────────────────────────────────────────────────────────
    Ingredient(id: 'mushroom', name: 'Mushroom', category: IngredientCategory.veggies, price: 1, style: ToppingStyle.mushroom, color: Color(0xFFD9C2A3), secondary: Color(0xFF8C6A4A), baseCount: 9, calories: 20, tags: {'veg'}),
    Ingredient(id: 'olive', name: 'Black olive', category: IngredientCategory.veggies, price: 1, style: ToppingStyle.olive, color: Color(0xFF231C1E), baseCount: 12, calories: 40, tags: {'veg'}),
    Ingredient(id: 'pepper', name: 'Bell pepper', category: IngredientCategory.veggies, price: 1, style: ToppingStyle.pepperStrip, color: Color(0xFF3E9B3A), secondary: Color(0xFFE8B21E), baseCount: 10, calories: 15, tags: {'veg'}),
    Ingredient(id: 'onion', name: 'Red onion', category: IngredientCategory.veggies, price: 0.8, style: ToppingStyle.onion, color: Color(0xFFB45C9E), baseCount: 10, calories: 15, tags: {'veg'}),
    Ingredient(id: 'cherry', name: 'Cherry tomato', category: IngredientCategory.veggies, price: 1.2, style: ToppingStyle.tomato, color: Color(0xFFE8362A), secondary: Color(0xFFFFB8A0), baseCount: 8, calories: 20, tags: {'veg'}),
    Ingredient(id: 'basil', name: 'Fresh basil', category: IngredientCategory.veggies, price: 0.8, style: ToppingStyle.basil, color: Color(0xFF2F8A3B), secondary: Color(0xFF5DB963), baseCount: 7, calories: 2, tags: {'veg'}),
    Ingredient(id: 'corn', name: 'Sweet corn', category: IngredientCategory.veggies, price: 0.8, style: ToppingStyle.corn, color: Color(0xFFF7CB3B), baseCount: 14, calories: 30, tags: {'veg'}),
    Ingredient(id: 'jalapeno', name: 'Jalapeño', category: IngredientCategory.veggies, price: 1, style: ToppingStyle.jalapeno, color: Color(0xFF4E9A34), secondary: Color(0xFFDDEBB5), baseCount: 9, calories: 5, tags: {'veg', 'spicy'}),

    // ── Seafood ───────────────────────────────────────────────────────────
    Ingredient(id: 'shrimp', name: 'Tiger shrimp', category: IngredientCategory.seafood, price: 3.5, style: ToppingStyle.shrimp, color: Color(0xFFF58A5E), secondary: Color(0xFFFFD2B8), baseCount: 7, calories: 90),
    Ingredient(id: 'tuna', name: 'Tuna', category: IngredientCategory.seafood, price: 2.5, style: ToppingStyle.tuna, color: Color(0xFFD8B79C), secondary: Color(0xFFB08A6E), baseCount: 9, calories: 110),
    Ingredient(id: 'anchovy', name: 'Anchovy', category: IngredientCategory.seafood, price: 2, style: ToppingStyle.anchovy, color: Color(0xFF8D6B58), secondary: Color(0xFFC9B6A6), baseCount: 7, calories: 60),
    Ingredient(id: 'calamari', name: 'Calamari', category: IngredientCategory.seafood, price: 3, style: ToppingStyle.calamari, color: Color(0xFFF7EBDD), secondary: Color(0xFFE3C4A2), baseCount: 8, calories: 80),
  ];

  static final Map<String, Ingredient> _byId = {for (final i in ingredients) i.id: i};

  static Ingredient byId(String id) => _byId[id]!;

  static List<Ingredient> inCategory(IngredientCategory c) =>
      ingredients.where((i) => i.category == c).toList(growable: false);

  /// Toppings are drawn in this order so cheese sits under meat & veg.
  static List<Ingredient> get layerOrder => ingredients
      .where((i) => !i.category.singleChoice)
      .toList(growable: false);

  static const PizzaConfig defaultBuild = PizzaConfig(
    size: PizzaSize.medium,
    crustId: 'classic',
    sauceId: 'tomato',
  );

  static const List<SignaturePizza> signatures = [
    SignaturePizza(
      id: 'margherita',
      name: 'Margherita Reale',
      tagline: 'San Marzano · burrata · basil',
      description: 'The queen of Naples: slow-proofed dough, San Marzano tomatoes, a whole burrata and torn basil.',
      tags: {'classic', 'veg'},
      rating: 4.9,
      prepMinutes: 15,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'classic', sauceId: 'tomato', name: 'Margherita Reale', toppings: {
        'mozzarella': Amount.regular,
        'burrata': Amount.light,
        'basil': Amount.regular,
        'cherry': Amount.light,
      }),
    ),
    SignaturePizza(
      id: 'pepperoni',
      name: 'Pepperoni Ember',
      tagline: 'Double pepperoni · hot honey',
      description: 'Cupped pepperoni that crisps into little bowls of flavour, over molten mozzarella and arrabbiata.',
      tags: {'meat', 'spicy'},
      rating: 4.8,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'classic', sauceId: 'arrabbiata', name: 'Pepperoni Ember', toppings: {
        'mozzarella': Amount.extra,
        'pepperoni': Amount.extra,
        'jalapeno': Amount.light,
      }),
    ),
    SignaturePizza(
      id: 'garden',
      name: 'Giardino Verde',
      tagline: 'Pesto · peppers · mushroom',
      description: 'A garden on dough: basil pesto, roasted peppers, mushrooms, olives and red onion.',
      tags: {'veg'},
      rating: 4.7,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'thin', sauceId: 'pesto', name: 'Giardino Verde', toppings: {
        'mozzarella': Amount.regular,
        'mushroom': Amount.regular,
        'pepper': Amount.regular,
        'olive': Amount.light,
        'onion': Amount.light,
      }),
    ),
    SignaturePizza(
      id: 'ocean',
      name: 'Costa Azzurra',
      tagline: 'Shrimp · calamari · garlic cream',
      description: 'Tiger shrimp and calamari rings on garlic cream, finished with parmesan and basil.',
      tags: {'seafood'},
      rating: 4.8,
      prepMinutes: 20,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'thin', sauceId: 'cream', name: 'Costa Azzurra', toppings: {
        'mozzarella': Amount.light,
        'parmesan': Amount.regular,
        'shrimp': Amount.regular,
        'calamari': Amount.regular,
        'basil': Amount.light,
      }),
    ),
    SignaturePizza(
      id: 'bbq',
      name: 'Smokehouse',
      tagline: 'BBQ · chicken · bacon',
      description: 'Smoky BBQ base, grilled chicken, crispy bacon, sweet corn and red onion on a thick pan crust.',
      tags: {'meat'},
      rating: 4.7,
      prepMinutes: 22,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'pan', sauceId: 'bbq', name: 'Smokehouse', toppings: {
        'cheddar': Amount.regular,
        'mozzarella': Amount.light,
        'chicken': Amount.regular,
        'bacon': Amount.regular,
        'corn': Amount.light,
        'onion': Amount.light,
      }),
    ),
    SignaturePizza(
      id: 'formaggi',
      name: 'Quattro Formaggi',
      tagline: 'Four cheeses · stuffed crust',
      description: 'Mozzarella, gorgonzola, cheddar and parmesan, with a cheese-stuffed crust because why not.',
      tags: {'classic', 'veg'},
      rating: 4.9,
      config: PizzaConfig(size: PizzaSize.medium, crustId: 'stuffed', sauceId: 'cream', name: 'Quattro Formaggi', toppings: {
        'mozzarella': Amount.regular,
        'gorgonzola': Amount.regular,
        'cheddar': Amount.light,
        'parmesan': Amount.regular,
      }),
    ),
  ];

  static const Map<String, String> menuFilters = {
    'all': 'All',
    'classic': 'Classic',
    'meat': 'Meaty',
    'veg': 'Veggie',
    'seafood': 'Seafood',
    'spicy': 'Spicy',
  };

  static const Map<String, int> promoCodes = {'PIZZUNE10': 10, 'WELCOME20': 20};
}
