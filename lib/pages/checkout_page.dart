import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/promo_provider.dart';
import '../models/order.dart';
import '../models/promo.dart';

enum PaymentMethodUi { qr, cod }

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final _promoCtrl = TextEditingController();
  Promo? _appliedPromo;

  PaymentMethodUi _payment = PaymentMethodUi.qr;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  double _calcDiscount(double total) {
    final promo = _appliedPromo;
    if (promo == null) return 0;
    if (!promo.isActive) return 0;
    return total * (promo.percent / 100.0);
  }

  String _buildQrData({
    required String orderId,
    required String customerName,
    required double amount,
  }) {
    // Bạn có thể đổi sang format VietQR sau.
    // Tạm demo: QR chứa nội dung chuyển khoản + số tiền
    return [
      'CHUYEN_KHOAN_PIZZA',
      'DonHang: $orderId',
      'Khach: $customerName',
      'SoTien: ${amount.toStringAsFixed(2)} USD',
      'NoiDung: Thanh toan Pizza',
    ].join('\n');
  }

  void _applyPromo(BuildContext context) {
    final input = _promoCtrl.text.trim().toUpperCase();
    if (input.isEmpty) {
      setState(() => _appliedPromo = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xoá mã khuyến mãi')),
      );
      return;
    }

    final promoProvider = context.read<PromoProvider>();
    Promo? found;
    for (final p in promoProvider.promos) {
      if (p.code.toUpperCase() == input) {
        found = p;
        break;
      }
    }

    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mã khuyến mãi không tồn tại')),
      );
      return;
    }

    if (!found.isActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mã khuyến mãi đang tắt')),
      );
      return;
    }

    setState(() => _appliedPromo = found);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Áp dụng mã ${found.code} (-${found.percent.toStringAsFixed(0)}%)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final total = cart.totalPrice;

    final discount = _calcDiscount(total);
    final finalTotal = (total - discount).clamp(0.0, double.infinity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
      ),
      body: cart.totalItems == 0
          ? const Center(child: Text('Giỏ hàng trống'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ===== TÓM TẮT ĐƠN =====
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ...cart.cartList.map((e) {
                            final pizza = e.key;
                            final qty = e.value;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${pizza.name} x$qty',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Text('\$${(pizza.price * qty).toStringAsFixed(2)}'),
                                ],
                              ),
                            );
                          }),

                          const Divider(),

                          Row(
                            children: [
                              const Expanded(
                                child: Text('Tạm tính', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              Text('\$${total.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Expanded(
                                child: Text('Giảm giá', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                              Text(
                                '-\$${discount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: discount > 0 ? Colors.green : null,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Tổng thanh toán',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                ),
                              ),
                              Text(
                                '\$${finalTotal.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ===== MÃ KHUYẾN MÃI =====
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mã khuyến mãi',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoCtrl,
                                  textCapitalization: TextCapitalization.characters,
                                  decoration: InputDecoration(
                                    hintText: 'Nhập mã (VD: GIAM10)',
                                    border: const OutlineInputBorder(),
                                    suffixIcon: _promoCtrl.text.isEmpty
                                        ? null
                                        : IconButton(
                                            icon: const Icon(Icons.clear),
                                            onPressed: () {
                                              _promoCtrl.clear();
                                              setState(() => _appliedPromo = null);
                                            },
                                          ),
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () => _applyPromo(context),
                                  child: const Text('Áp dụng'),
                                ),
                              ),
                            ],
                          ),
                          if (_appliedPromo != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Đang áp dụng: ${_appliedPromo!.code} (-${_appliedPromo!.percent.toStringAsFixed(0)}%)',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Thông tin khách hàng',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Họ và tên',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 8) ? 'Vui lòng nhập số điện thoại hợp lệ' : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Địa chỉ giao hàng',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Vui lòng nhập địa chỉ' : null,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Hình thức thanh toán',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),

                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        RadioListTile<PaymentMethodUi>(
                          value: PaymentMethodUi.qr,
                          groupValue: _payment,
                          title: const Text('Chuyển khoản QR'),
                          subtitle: const Text('Quét QR để chuyển khoản'),
                          onChanged: (v) => setState(() => _payment = v!),
                        ),
                        const Divider(height: 1),
                        RadioListTile<PaymentMethodUi>(
                          value: PaymentMethodUi.cod,
                          groupValue: _payment,
                          title: const Text('Thanh toán khi nhận hàng (COD)'),
                          subtitle: const Text('Nhận hàng rồi trả tiền'),
                          onChanged: (v) => setState(() => _payment = v!),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===== QR HIỂN THỊ (nếu chọn QR) =====
                  if (_payment == PaymentMethodUi.qr) ...[
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'QR chuyển khoản',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: QrImageView(
                                data: _buildQrData(
                                  orderId: 'DH-TAM',
                                  customerName: _nameCtrl.text.trim().isEmpty
                                      ? 'Khach'
                                      : _nameCtrl.text.trim(),
                                  amount: (total as num).toDouble(),
                                ),
                                version: QrVersions.auto,
                                size: 220,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Số tiền: \$${finalTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Nội dung chuyển khoản sẽ nằm trong QR (demo).',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ===== NÚT ĐẶT HÀNG =====
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: cart.totalItems == 0
                          ? null
                          : () {
                              if (!_formKey.currentState!.validate()) return;

                              final name = _nameCtrl.text.trim();
                              final phone = _phoneCtrl.text.trim();
                              final address = _addressCtrl.text.trim();

                              // Build items from cart
                              final items = cart.cartList.map((e) {
                                final pizza = e.key;
                                final qty = e.value;
                                return OrderItem(
                                  pizzaId: pizza.id,
                                  pizzaName: pizza.name,
                                  price: pizza.price,
                                  qty: qty,
                                );
                              }).toList();

                              final payment = _payment == PaymentMethodUi.qr
                                  ? PaymentMethod.qr
                                  : PaymentMethod.cod;

                              final orderId = 'DH-${DateTime.now().millisecondsSinceEpoch}';

                              final order = OrderModel(
                                id: orderId,
                                createdAt: DateTime.now(),
                                customerName: name,
                                phone: phone,
                                address: address,
                                paymentMethod: payment,
                                status: OrderStatus.pending,
                                items: items,
                                promoCode: _appliedPromo?.code,
                                discountAmount: discount,
                                finalAmount: finalTotal,
                              );

                              context.read<OrderProvider>().addOrder(order);

                              cart.clear();

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Đặt hàng thành công! Cảm ơn $name')),
                              );

                              Navigator.pop(context); // về Giỏ
                              Navigator.pop(context); // về Trang chủ
                            },
                      child: const Text(
                        'Đặt hàng',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
