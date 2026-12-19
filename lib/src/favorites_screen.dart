import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool shops = false;

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final items = st.items.where((x) => st.favItems.contains(x.id)).toList();
    final followed = st.shops.where((s) => st.followShops.contains(s.id)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      const Text('المفضلة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Row(children: [
        Pill('القطع (${items.length})', on: !shops, onTap: () => setState(() => shops = false)),
        const SizedBox(width: 6),
        Pill('محلات بتابعها (${followed.length})', on: shops, onTap: () => setState(() => shops = true)),
      ]),
      const SizedBox(height: 14),
      if (!shops) ItemGrid(items, showShop: true),
      if (shops) ...[
        for (final s in followed) ShopTile(s),
        if (followed.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
                child: Text('تابع محل ليوصلك إشعار بقطعو الجديدة', style: TextStyle(color: C.label))),
          ),
      ],
    ]);
  }
}
