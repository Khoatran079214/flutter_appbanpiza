import 'package:flutter/material.dart';
import '../models/promo.dart';

class PromoProvider extends ChangeNotifier {
  final List<Promo> _promos = [
    const Promo(code: 'PIZZA10', percent: 10, isActive: true, minOrder: 0),
    const Promo(code: 'SALE20', percent: 20, isActive: true, minOrder: 20),
  ];

  List<Promo> get promos => List.unmodifiable(_promos);

  Promo? findByCode(String code) {
    final c = code.trim().toUpperCase();
    try {
      return _promos.firstWhere((p) => p.code.toUpperCase() == c);
    } catch (_) {
      return null;
    }
  }

  void addPromo(Promo promo) {
    _promos.insert(0, promo);
    notifyListeners();
  }

  void updatePromo(String code, Promo updated) {
    final idx = _promos.indexWhere((p) => p.code.toUpperCase() == code.toUpperCase());
    if (idx == -1) return;
    _promos[idx] = updated;
    notifyListeners();
  }

  void deletePromo(String code) {
    _promos.removeWhere((p) => p.code.toUpperCase() == code.toUpperCase());
    notifyListeners();
  }
}
