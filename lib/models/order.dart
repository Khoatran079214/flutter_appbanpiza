enum PaymentMethod { qr, cod }

enum OrderStatus { pending, approved, completed, cancelled }

class OrderItem {
  final String pizzaId;
  final String pizzaName;
  final double price;
  final int qty;

  const OrderItem({
    required this.pizzaId,
    required this.pizzaName,
    required this.price,
    required this.qty,
  });

  double get lineTotal => price * qty;
}

class OrderModel {
  final String id;
  final DateTime createdAt;

  final String customerName;
  final String phone;
  final String address;

  final PaymentMethod paymentMethod;
  final OrderStatus status;

  final List<OrderItem> items;

  final String? promoCode;
  final double discountAmount;
  final double finalAmount;

  const OrderModel({
    required this.id,
    required this.createdAt,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.status,
    required this.items,
    this.promoCode,
    this.discountAmount = 0,
    required this.finalAmount,
  });

  int get totalQty => items.fold<int>(0, (s, it) => s + it.qty);

  double get totalAmount => items.fold<double>(0, (s, it) => s + it.lineTotal);

  OrderModel copyWith({
    String? id,
    DateTime? createdAt,
    String? customerName,
    String? phone,
    String? address,
    PaymentMethod? paymentMethod,
    OrderStatus? status,
    List<OrderItem>? items,
    String? promoCode,
    double? discountAmount,
    double? finalAmount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      items: items ?? this.items,
      promoCode: promoCode ?? this.promoCode,
      discountAmount: discountAmount ?? this.discountAmount,
      finalAmount: finalAmount ?? this.finalAmount,
    );
  }
}
