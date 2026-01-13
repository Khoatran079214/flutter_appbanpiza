import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/promo_provider.dart';
import '../models/promo.dart';

class AdminPromosPage extends StatelessWidget {
  const AdminPromosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PromoProvider>();
    final list = provider.promos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý khuyến mãi', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openPromoForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final p = list[i];
          return Card(
            child: ListTile(
              title: Text(
                '${p.code}  (-${p.percent.toStringAsFixed(0)}%)',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text('Min order: ${p.minOrder.toStringAsFixed(0)}  •  ${p.isActive ? "Đang bật" : "Đang tắt"}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Sửa',
                    onPressed: () => _openPromoForm(context, edit: p),
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    tooltip: 'Xoá',
                    onPressed: () => context.read<PromoProvider>().deletePromo(p.code),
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

  void _openPromoForm(BuildContext context, {Promo? edit}) {
    final isEdit = edit != null;

    final codeCtrl = TextEditingController(text: edit?.code ?? '');
    final percentCtrl = TextEditingController(text: edit?.percent.toString() ?? '10');
    final minCtrl = TextEditingController(text: edit?.minOrder.toString() ?? '0');
    bool active = edit?.isActive ?? true;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(isEdit ? 'Sửa khuyến mãi' : 'Thêm khuyến mãi'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  enabled: !isEdit,
                  decoration: const InputDecoration(labelText: 'Mã (vd: PIZZA10)'),
                ),
                TextField(
                  controller: percentCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Giảm % (vd: 15)'),
                ),
                TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Đơn tối thiểu (vd: 20)'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: active,
                  onChanged: (v) => setState(() => active = v),
                  title: const Text('Kích hoạt'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
              ElevatedButton(
                onPressed: () {
                  final code = codeCtrl.text.trim().toUpperCase();
                  final percent = double.tryParse(percentCtrl.text.trim()) ?? 0;
                  final minOrder = double.tryParse(minCtrl.text.trim()) ?? 0;

                  if (code.isEmpty || percent <= 0) return;

                  final promo = Promo(
                    code: code,
                    percent: percent,
                    minOrder: minOrder < 0 ? 0 : minOrder,
                    isActive: active,
                  );

                  final provider = context.read<PromoProvider>();
                  if (isEdit) {
                    provider.updatePromo(edit.code, promo);
                  } else {
                    provider.addPromo(promo);
                  }

                  Navigator.pop(context);
                },
                child: Text(isEdit ? 'Lưu' : 'Thêm'),
              ),
            ],
          );
        },
      ),
    );
  }
}
