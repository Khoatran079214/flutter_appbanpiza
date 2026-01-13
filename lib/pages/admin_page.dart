import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';

import 'admin_orders_page.dart';
import 'admin_products_page.dart';
import 'admin_promos_page.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isLoggedIn || !auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Không có quyền truy cập')),
        body: const Center(child: Text('Bạn không có quyền truy cập trang này.')),
      );
    }

    final orders = context.watch<OrderProvider>();
    final today = DateTime.now();
    final revenueToday = orders.revenueOfDay(today);
    final pendingToday = orders.pendingCountOfDay(today);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang quản trị', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                title: 'Tổng đơn',
                value: orders.totalOrders.toString(),
                icon: Icons.receipt_long,
              ),
              _StatCard(
                title: 'Chờ xử lý (hôm nay)',
                value: pendingToday.toString(),
                icon: Icons.pending_actions,
              ),
              _StatCard(
                title: 'Doanh thu hôm nay',
                value: _formatVnd(revenueToday),
                icon: Icons.attach_money,
              ),
              _StatCard(
                title: 'Admin',
                value: 'OK',
                icon: Icons.verified,
              ),
            ],
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminOrdersPage()),
              ),
              icon: const Icon(Icons.list_alt),
              label: const Text('Quản lý đơn hàng', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminProductsPage()),
              ),
              icon: const Icon(Icons.local_pizza),
              label: const Text('Quản lý sản phẩm', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminPromosPage()),
              ),
              icon: const Icon(Icons.local_offer),
              label: const Text('Quản lý khuyến mãi', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = (MediaQuery.of(context).size.width - 16 * 2 - 12) / 2;

    return SizedBox(
      width: w,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatVnd(double v) {
  final n = v.round();
  final s = n.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final idx = s.length - i;
    buf.write(s[i]);
    if (idx > 1 && idx % 3 == 1) buf.write('.');
  }
  return '${buf.toString()} đ';
}
