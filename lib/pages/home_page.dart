import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/pizza_provider.dart';

import '../widgets/pizza_card.dart';
import 'pizza_detail_page.dart';
import 'cart_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final pizzaProvider = context.watch<PizzaProvider>();
    final pizzas = pizzaProvider.pizzas;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cửa hàng Pizza',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (!auth.isLoggedIn)
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Đăng nhập'),
            )
          else ...[
            if (auth.isAdmin)
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/admin'),
                child: const Text('Admin'),
              ),
            TextButton(
              onPressed: () {
                auth.logout();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Đã đăng xuất')));
              },
              child: const Text('Đăng xuất'),
            ),
          ],

          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartPage()),
                  ),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  tooltip: 'Giỏ hàng',
                ),
                if (cart.totalItems > 0)
                  Positioned(
                    right: 6,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        cart.totalItems.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
        itemCount: pizzas.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final p = pizzas[index];
          return PizzaCard(
            pizza: p,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PizzaDetailPage(pizza: p)),
            ),
            onAdd: () {
              context.read<CartProvider>().add(p);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã thêm ${p.name} vào giỏ hàng'),
                  duration: const Duration(milliseconds: 800),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
