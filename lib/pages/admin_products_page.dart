import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pizza_provider.dart';
import '../models/pizza.dart';

class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PizzaProvider>();
    final pizzas = provider.pizzas;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quản lý sản phẩm',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: pizzas.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final p = pizzas[index];
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: p.image.isNotEmpty
                    ? Image.asset(
                        p.image,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 56,
                        height: 56,
                        color: Colors.grey.shade200,
                      ),
              ),
              title: Text(
                p.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text('${p.price.toStringAsFixed(2)}  |  ⭐ ${p.rating}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Sửa',
                    onPressed: () => _openForm(context, edit: p),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Xoá',
                    onPressed: () {
                      context.read<PizzaProvider>().deletePizza(p.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Đã xoá ${p.name}')),
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openForm(BuildContext context, {Pizza? edit}) {
    final isEdit = edit != null;
    final idCtrl = TextEditingController(text: edit?.id ?? '');
    final nameCtrl = TextEditingController(text: edit?.name ?? '');
    final priceCtrl = TextEditingController(text: edit?.price.toString() ?? '');
    final descCtrl = TextEditingController(text: edit?.description ?? '');
    final imgCtrl = TextEditingController(text: edit?.image ?? '');
    final ratingCtrl = TextEditingController(
      text: edit?.rating.toString() ?? '4.5',
    );

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(isEdit ? 'Sửa sản phẩm' : 'Thêm sản phẩm'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                if (!isEdit)
                  TextField(
                    controller: idCtrl,
                    decoration: const InputDecoration(labelText: 'ID (vd: P4)'),
                  ),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Tên'),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giá (vd: 9.5)'),
                ),
                TextField(
                  controller: ratingCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Rating (vd: 4.6)',
                  ),
                ),
                TextField(
                  controller: imgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Ảnh asset (vd: assets/images/pizza1.png)',
                  ),
                ),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Mô tả'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Huỷ'),
            ),
            ElevatedButton(
              onPressed: () {
                final id = (isEdit ? edit.id : idCtrl.text.trim());
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                final rating = double.tryParse(ratingCtrl.text.trim()) ?? 4.5;
                final image = imgCtrl.text.trim();
                final desc = descCtrl.text.trim();

                if (id.isEmpty || name.isEmpty || price <= 0) return;

                final newPizza = Pizza(
                  id: id,
                  name: name,
                  description: desc,
                  price: price,
                  image: image,
                  rating: rating <= 0 ? 4.5 : rating,
                );

                final provider = context.read<PizzaProvider>();
                if (isEdit) {
                  provider.updatePizza(id, newPizza);
                } else {
                  provider.addPizza(newPizza);
                }

                Navigator.pop(context);
              },
              child: Text(isEdit ? 'Lưu' : 'Thêm'),
            ),
          ],
        );
      },
    );
  }
}
