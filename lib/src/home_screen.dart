import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'models.dart';
import 'search_screen.dart';
import 'shine_logo.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onAllShops;
  const HomeScreen({super.key, required this.onAllShops});

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final near = [...st.shops]..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    final featured = st.items.where((x) => x.featured).toList();
    final fresh = st.items.where((x) => x.isNew).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      Row(children: [
        const ShineLogo(size: 44),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('مرحبًا${st.user == null ? '' : ' ${st.user!.name}'} 👋 · ${st.user?.city ?? 'دمشق'}',
                style: TextStyle(color: C.label, fontSize: 12)),
            const Text('Gold Market', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ]),
        ),
        IconButton(
          onPressed: () => toast(context, 'لا توجد إشعارات جديدة'),
          icon: const Icon(Icons.notifications_none_rounded),
          style: IconButton.styleFrom(side: BorderSide(color: C.outline)),
        ),
      ]),
      const SizedBox(height: 12),
      GestureDetector(
        onTap: () => go(context, const SearchScreen()),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
              color: C.card2, borderRadius: BorderRadius.circular(99), border: Border.all(color: C.edge)),
          child: Row(children: [
            Icon(Icons.search, color: C.label, size: 20),
            SizedBox(width: 8),
            Text('ابحث عن خاتم أو متجر أو عيار…', style: TextStyle(color: C.label, fontSize: 13)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      CardBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Expanded(child: Text('سعر الذهب الآن', style: TextStyle(fontWeight: FontWeight.w700))),
            Tag('● مباشر'),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _price(money(cur(st.avgGram(21))), 'عيار 21'),
            const SizedBox(width: 8),
            _price(money(cur(st.avgGram(18))), 'عيار 18'),
            const SizedBox(width: 8),
            _price('\$${money(kOunceUsd, decimals: 0)}', 'الأونصة'),
          ]),
          const SizedBox(height: 6),
          Text('متوسط سعر الغرام لدى المتاجر ($kCurrency)', style: TextStyle(color: C.label, fontSize: 11)),
        ]),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final c in Category.values)
          Pill(c.label, icon: c.icon, onTap: () => go(context, SearchScreen(category: c))),
      ]),
      SectionTitle('متاجر قريبة منك', action: 'الكل', onAction: onAllShops),
      for (final s in near.take(3)) ShopTile(s),
      const SectionTitle('قطع مميزة', action: 'إعلان'),
      ItemGrid(featured, showShop: true),
      const SectionTitle('وصل حديثًا'),
      ItemGrid(fresh, showShop: true),
    ]);
  }

  Widget _price(String v, String k) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(color: C.card2, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            FittedBox(child: Text(v, style: TextStyle(color: C.gold, fontWeight: FontWeight.w700, fontSize: 15))),
            Text(k, style: TextStyle(color: C.label, fontSize: 11)),
          ]),
        ),
      );
}
