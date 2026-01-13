import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/order_provider.dart';

class AdminOrderDetailPage extends StatelessWidget {
  final OrderModel order;

  const AdminOrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          order.id,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              title: Text(
                order.customerName,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text('${order.phone}\n${order.address}'),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ...order.items.map(
                  (it) => ListTile(
                    title: Text('${it.pizzaName} x${it.qty}'),
                    trailing: Text(it.lineTotal.toStringAsFixed(2)),
                  ),
                ),
                const Divider(height: 1),
                if (order.discountAmount > 0) ...[
                  ListTile(
                    title: const Text('Giảm giá'),
                    trailing: Text('-${order.discountAmount.toStringAsFixed(2)}'),
                  ),
                  const Divider(height: 1),
                ],
                ListTile(
                  title: const Text(
                    'Tổng thanh toán',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  trailing: Text(
                    order.finalAmount.toStringAsFixed(2),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trạng thái: ${_statusText(order.status)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      _btn(context, 'Duyệt', OrderStatus.approved),
                      _btn(context, 'Hoàn tất', OrderStatus.completed),
                      _btn(context, 'Huỷ', OrderStatus.cancelled),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(BuildContext context, String text, OrderStatus s) {
    return ElevatedButton(
      onPressed: () {
        context.read<OrderProvider>().updateStatus(order.id, s);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Cập nhật: $text')));
        Navigator.pop(context);
      },
      child: Text(text),
    );
  }

  String _statusText(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'Chờ xử lý';
      case OrderStatus.approved:
        return 'Đã duyệt';
      case OrderStatus.completed:
        return 'Hoàn tất';
      case OrderStatus.cancelled:
        return 'Đã huỷ';
    }
  }
}
