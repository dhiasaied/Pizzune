import 'package:flutter/foundation.dart';

import '../data/models.dart';

class SavedPizza {
  SavedPizza({required this.id, required this.title, required this.config});
  final String id;
  final String title;
  final PizzaConfig config;
}

/// Pizzas the guest saved from the builder or the menu.
class FavoritesController extends ChangeNotifier {
  final List<SavedPizza> _items = [];
  int _customCount = 0;

  List<SavedPizza> get items => List.unmodifiable(_items.reversed);

  bool contains(PizzaConfig config) => _items.any((s) => s.config == config);

  /// Adds or removes [config]. Returns `true` when it is now saved.
  bool toggle(PizzaConfig config) {
    final existing = _items.where((s) => s.config == config).firstOrNull;
    if (existing != null) {
      _items.remove(existing);
      notifyListeners();
      return false;
    }
    final title = config.name ?? 'My pizza #${++_customCount}';
    _items.add(SavedPizza(id: config.signature + title, title: title, config: config));
    notifyListeners();
    return true;
  }

  void remove(String id) {
    _items.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
