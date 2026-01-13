import 'package:flutter/material.dart';
import '../models/pizza.dart';

class CartProvider extends ChangeNotifier {
  final Map<Pizza, int> _cart = {};

  Map<Pizza, int> get cart => Map.unmodifiable(_cart);

  Iterable<MapEntry<Pizza, int>> get cartList => _cart.entries;

  int get totalItems => _cart.values.fold<int>(0, (s, v) => s + v);

  double get totalPrice =>
      _cart.entries.fold<double>(0, (s, e) => s + e.key.price * e.value);

  void add(Pizza p) {
    _cart[p] = (_cart[p] ?? 0) + 1;
    notifyListeners();
  }

  void removeOne(Pizza p) {
    if (!_cart.containsKey(p)) return;
    final v = _cart[p]!;
    if (v <= 1) {
      _cart.remove(p);
    } else {
      _cart[p] = v - 1;
    }
    notifyListeners();
  }

  void clear() {
    _cart.clear();
    notifyListeners();
  }
}
