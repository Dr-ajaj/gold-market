import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'glass_nav.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});
  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  String city = 'الكل';
  bool verifiedOnly = false;
  String sort = 'near';

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final cities = ['الكل', ...{for (final s in st.shops) s.city}];
    var list = st.shops
        .where((s) => (city == 'الكل' || s.city == city) && (!verifiedOnly || s.verified))
        .toList();
    list.sort((a, b) => sort == 'near' ? a.distanceKm.compareTo(b.distanceKm) : st.rating(b).compareTo(st.rating(a)));
    return ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + navSpace(context)), children: [
      Text(tr('المتاجر'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final c in cities) Pill(tr(c), on: c == city, onTap: () => setState(() => city = c)),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        Pill(tr('الأقرب'), icon: Icons.near_me_outlined, on: sort == 'near', onTap: () => setState(() => sort = 'near')),
        Pill(tr('الأعلى تقييمًا'), icon: Icons.star_outline, on: sort == 'rate', onTap: () => setState(() => sort = 'rate')),
        Pill(tr('الموثّقة فقط'), icon: Icons.verified_outlined, on: verifiedOnly, onTap: () => setState(() => verifiedOnly = !verifiedOnly)),
      ]),
      const SizedBox(height: 12),
      for (final s in list) ShopTile(s),
      if (list.isEmpty)
        Padding(padding: EdgeInsets.all(30), child: Center(child: Text(tr('لا توجد متاجر'), style: TextStyle(color: C.label)))),
      const SizedBox(height: 6),
      Text(tr('ستتوفر الخريطة لاحقًا.'), textAlign: TextAlign.center, style: TextStyle(color: C.label, fontSize: 12)),
    ]);
  }
}
