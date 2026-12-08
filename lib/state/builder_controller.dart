import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../data/pricing.dart';

/// Screen-scoped state for the "Build your pizza" experience.
class BuilderController extends ChangeNotifier {
  BuilderController({PizzaConfig? initial}) : _config = initial ?? Catalog.defaultBuild;

  PizzaConfig _config;
  IngredientCategory _category = IngredientCategory.crust;
  String? _focusedId;
  int _spin = 0;

  PizzaConfig get config => _config;
  IngredientCategory get category => _category;
  double get price => Pricing.pizza(_config);
  int get calories => Pricing.calories(_config);

  /// Increments on each edit; the canvas turns a little every time.
  int get spin => _spin;

  /// The topping whose amount (Light / Regular / Extra) is being edited.
  Ingredient? get focused {
    final id = _focusedId;
    if (id == null || !_config.toppings.containsKey(id)) return null;
    final ingredient = Catalog.byId(id);
    return ingredient.category == _category ? ingredient : null;
  }

  Amount? amountOf(String id) => _config.toppings[id];

  bool isSelected(Ingredient i) => switch (i.category) {
        IngredientCategory.crust => _config.crustId == i.id,
        IngredientCategory.sauce => _config.sauceId == i.id,
        _ => _config.toppings.containsKey(i.id),
      };

  int selectedCountIn(IngredientCategory c) => switch (c) {
        IngredientCategory.crust || IngredientCategory.sauce => 1,
        _ => _config.toppings.keys.where((id) => Catalog.byId(id).category == c).length,
      };

  void setCategory(IngredientCategory c) {
    if (c == _category) return;
    _category = c;
    notifyListeners();
  }

  void setSize(PizzaSize size) {
    if (size == _config.size) return;
    _update(_config.copyWith(size: size));
  }

  void toggle(Ingredient i) {
    switch (i.category) {
      case IngredientCategory.crust:
        _update(_config.copyWith(crustId: i.id, clearName: true));
      case IngredientCategory.sauce:
        _update(_config.copyWith(sauceId: i.id, clearName: true));
      default:
        final next = Map<String, Amount>.of(_config.toppings);
        if (next.remove(i.id) == null) {
          next[i.id] = Amount.regular;
          _focusedId = i.id;
        } else if (_focusedId == i.id) {
          _focusedId = null;
        }
        _update(_config.copyWith(toppings: next, clearName: true));
    }
  }

  void setAmount(String id, Amount amount) {
    if (!_config.toppings.containsKey(id)) return;
    final next = Map<String, Amount>.of(_config.toppings)..[id] = amount;
    _update(_config.copyWith(toppings: next, clearName: true));
  }

  void reset() {
    _focusedId = null;
    _category = IngredientCategory.crust;
    _update(Catalog.defaultBuild.copyWith(size: _config.size));
  }

  /// Fills in a random-but-sensible pizza.
  void surprise(int seed) {
    final pick = <String, Amount>{};
    final pools = [
      IngredientCategory.cheese,
      IngredientCategory.meat,
      IngredientCategory.veggies,
      IngredientCategory.seafood,
    ];
    for (var p = 0; p < pools.length; p++) {
      final items = Catalog.inCategory(pools[p]);
      final count = p == 0 ? 1 + seed % 2 : (seed >> p) % 3;
      for (var k = 0; k < count; k++) {
        pick[items[(seed * (k + 3) + p * 7) % items.length].id] = Amount.values[(seed + k) % 3];
      }
    }
    final crusts = Catalog.inCategory(IngredientCategory.crust);
    final sauces = Catalog.inCategory(IngredientCategory.sauce);
    _focusedId = null;
    _update(PizzaConfig(
      size: _config.size,
      crustId: crusts[seed % crusts.length].id,
      sauceId: sauces[(seed ~/ 3) % sauces.length].id,
      toppings: pick,
    ));
  }

  void _update(PizzaConfig next) {
    _config = next;
    _spin++;
    notifyListeners();
  }
}
