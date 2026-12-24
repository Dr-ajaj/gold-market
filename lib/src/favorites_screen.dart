import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'glass_nav.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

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
    return ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + navSpace(context)), children: [
      Text(tr('المفضلة'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Row(children: [
        Pill(tr('القطع ({0})', [items.length]), on: !shops, onTap: () => setState(() => shops = false)),
        const SizedBox(width: 6),
        Pill(tr('متاجر أتابعها ({0})', [followed.length]), on: shops, onTap: () => setState(() => shops = true)),
      ]),
      const SizedBox(height: 14),
      if (!shops) ItemGrid(items, showShop: true),
      if (shops) ...[
        for (final s in followed) ShopTile(s),
        if (followed.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
                child: Text(tr('تابع متجرًا ليصلك إشعار بقطعه الجديدة'), style: TextStyle(color: C.label))),
          ),
      ],
    ]);
  }
}
