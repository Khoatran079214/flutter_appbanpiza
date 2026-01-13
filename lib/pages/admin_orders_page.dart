import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/order_provider.dart';
import '../models/order.dart';
import 'admin_order_detail_page.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  DateTime _day = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final orders = provider.orders; // Hiển thị tất cả đơn hàng thay vì lọc theo ngày
    final revenue = provider.revenueOfDay(_day);
    final pending = provider.pendingCountOfDay(_day);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quản lý đơn hàng',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Chọn ngày',
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDate: _day,
              );
              if (picked != null) setState(() => _day = picked);
            },
            icon: const Icon(Icons.calendar_month),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Tất cả đơn hàng'),
                ),
                Text('Pending hôm nay: $pending'),
                const SizedBox(width: 12),
                Text('Revenue hôm nay: ${revenue.toStringAsFixed(2)}'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final o = orders[i];
                return Card(
                  child: ListTile(
                    title: Text(
                      o.id,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      '${o.customerName} • ${_statusText(o.status)} • ${o.finalAmount.toStringAsFixed(2)}\n${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year} ${o.createdAt.hour}:${o.createdAt.minute}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminOrderDetailPage(order: o),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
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
