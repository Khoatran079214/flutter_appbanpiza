import 'package:flutter/material.dart';
import '../models/order.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  List<OrderModel> get orders => List.unmodifiable(_orders);

  void addOrder(OrderModel order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  void updateStatus(String orderId, OrderStatus status) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orders[idx] = _orders[idx].copyWith(status: status);
    notifyListeners();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<OrderModel> ordersOfDay(DateTime day) {
    return _orders.where((o) => _isSameDay(o.createdAt, day)).toList();
  }

  double revenueOfDay(DateTime day) {
    return ordersOfDay(day)
        .where((o) => o.status == OrderStatus.completed)
        .fold<double>(0, (s, o) => s + o.finalAmount);
  }

  int pendingCountOfDay(DateTime day) {
    return ordersOfDay(day).where((o) => o.status == OrderStatus.pending).length;
  }

  int get totalOrders => _orders.length;

  int get pendingOrders => _orders.where((o) => o.status == OrderStatus.pending).length;

  int get completedOrders => _orders.where((o) => o.status == OrderStatus.completed).length;

  double get revenueToday {
    final today = DateTime.now();
    return revenueOfDay(today);
  }
}
