import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../data/pricing.dart';

/// Cart, promo codes and order lifecycle.
class CartController extends ChangeNotifier {
  CartController({this.stageInterval = const Duration(seconds: 6)});

  /// How long each simulated kitchen stage lasts.
  final Duration stageInterval;

  final List<CartLine> _lines = [];
  final List<PizzaOrder> _orders = [];
  final Map<String, Timer> _timers = {};
  final _rng = Random();
  String? _promo;

  List<CartLine> get lines => List.unmodifiable(_lines);
  List<PizzaOrder> get orders => List.unmodifiable(_orders.reversed);
  String? get promoCode => _promo;
  int get itemCount => _lines.fold(0, (s, l) => s + l.quantity);
  bool get isEmpty => _lines.isEmpty;

  PizzaOrder? get activeOrder {
    for (final o in _orders.reversed) {
      if (o.stage != OrderStage.delivered) return o;
    }
    return null;
  }

  double get subtotal => _lines.fold(0.0, (s, l) => s + Pricing.pizza(l.config) * l.quantity);
  double get discount => _promo == null ? 0 : subtotal * Catalog.promoCodes[_promo]! / 100;
  double deliveryFor(FulfilmentMode m) => Pricing.delivery(subtotal - discount, m);
  double totalFor(FulfilmentMode m) => subtotal - discount + deliveryFor(m);

  void add(PizzaConfig config, {int quantity = 1}) {
    final existing = _lines.where((l) => l.config == config).firstOrNull;
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _lines.add(CartLine(id: _id(), config: config, quantity: quantity));
    }
    notifyListeners();
  }

  void setQuantity(String lineId, int quantity) {
    final line = _lines.firstWhere((l) => l.id == lineId);
    if (quantity <= 0) {
      _lines.remove(line);
    } else {
      line.quantity = quantity.clamp(1, 20);
    }
    notifyListeners();
  }

  /// Removes a line and returns it (and its index) so the UI can offer undo.
  (int, CartLine) remove(String lineId) {
    final index = _lines.indexWhere((l) => l.id == lineId);
    final line = _lines.removeAt(index);
    notifyListeners();
    return (index, line);
  }

  void restore(int index, CartLine line) {
    _lines.insert(index.clamp(0, _lines.length), line);
    notifyListeners();
  }

  /// Returns true when the code was accepted.
  bool applyPromo(String code) {
    final normalized = code.trim().toUpperCase();
    if (!Catalog.promoCodes.containsKey(normalized)) return false;
    _promo = normalized;
    notifyListeners();
    return true;
  }

  void clearPromo() {
    _promo = null;
    notifyListeners();
  }

  PizzaOrder placeOrder({
    required FulfilmentMode mode,
    required PaymentMethod payment,
    required String address,
  }) {
    final order = PizzaOrder(
      id: 'PZ-${1000 + _rng.nextInt(9000)}',
      lines: _lines.map((l) => CartLine(id: l.id, config: l.config, quantity: l.quantity)).toList(),
      total: totalFor(mode),
      placedAt: DateTime.now(),
      mode: mode,
      payment: payment,
      address: address,
    );
    _orders.add(order);
    _lines.clear();
    _promo = null;
    _startTracking(order);
    notifyListeners();
    return order;
  }

  void reorder(PizzaOrder order) {
    for (final l in order.lines) {
      add(l.config, quantity: l.quantity);
    }
  }

  void _startTracking(PizzaOrder order) {
    _timers[order.id] = Timer.periodic(stageInterval, (t) {
      var next = OrderStage.values[order.stage.index + 1];
      // Pickup orders skip the "on the way" step.
      if (order.mode == FulfilmentMode.pickup && next == OrderStage.onTheWay) next = OrderStage.delivered;
      order.stage = next;
      if (next == OrderStage.delivered) t.cancel();
      notifyListeners();
    });
  }

  String _id() => '${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(999)}';

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    super.dispose();
  }
}
