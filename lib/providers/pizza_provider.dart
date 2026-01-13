import 'package:flutter/material.dart';
import '../models/pizza.dart';
import '../data/pizza_data.dart' as pizza_data;

class PizzaProvider extends ChangeNotifier {
  final List<Pizza> _pizzas = List<Pizza>.from(pizza_data.samplePizzas);

  List<Pizza> get pizzas => List.unmodifiable(_pizzas);

  void addPizza(Pizza pizza) {
    _pizzas.insert(0, pizza);
    notifyListeners();
  }

  void updatePizza(String id, Pizza newPizza) {
    final idx = _pizzas.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    _pizzas[idx] = newPizza;
    notifyListeners();
  }

  void deletePizza(String id) {
    _pizzas.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
