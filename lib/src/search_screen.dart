import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';
import 'l10n.dart';

class SearchScreen extends StatefulWidget {
  final Category? category;
  const SearchScreen({super.key, this.category});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final q = TextEditingController();
  Category? cat;
  int? karat;
  String sort = 'new';

  @override
  void initState() {
    super.initState();
    cat = widget.category;
  }

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        final t = q.text.trim();
        var list = st.items.where((x) {
          final s = st.shop(x.shopId);
          final hit = t.isEmpty ||
              x.name.contains(t) ||
              s.name.contains(t) ||
              x.category.label.contains(t) ||
              '${x.karat}' == t;
          return hit && (cat == null || x.category == cat) && (karat == null || x.karat == karat);
        }).toList();
        switch (sort) {
          case 'low':
            list.sort((a, b) => st.priceOf(a).compareTo(st.priceOf(b)));
          case 'high':
            list.sort((a, b) => st.priceOf(b).compareTo(st.priceOf(a)));
          case 'weight':
            list.sort((a, b) => b.weight.compareTo(a.weight));
          default:
            list.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
        }
        return Scaffold(
          appBar: AppBar(title: Text(tr('بحث'))),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            TextField(
              controller: q,
              autofocus: widget.category == null,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: tr('ابحث عن خاتم أو متجر أو عيار…'), prefixIcon: Icon(Icons.search)),
            ),
            const SizedBox(height: 12),
            _row(tr('النوع'), [
              Pill(tr('الكل'), on: cat == null, onTap: () => setState(() => cat = null)),
              for (final c in Category.values) Pill(c.label, on: cat == c, onTap: () => setState(() => cat = c)),
            ]),
            _row(tr('العيار'), [
              Pill(tr('الكل'), on: karat == null, onTap: () => setState(() => karat = null)),
              for (final k in [24, 21, 18]) Pill('$k', on: karat == k, onTap: () => setState(() => karat = k)),
            ]),
            _row(tr('الترتيب'), [
              Pill(tr('الأحدث'), on: sort == 'new', onTap: () => setState(() => sort = 'new')),
              Pill(tr('الأقل سعرًا'), on: sort == 'low', onTap: () => setState(() => sort = 'low')),
              Pill(tr('الأعلى سعرًا'), on: sort == 'high', onTap: () => setState(() => sort = 'high')),
              Pill(tr('الأثقل وزنًا'), on: sort == 'weight', onTap: () => setState(() => sort = 'weight')),
            ]),
            const SizedBox(height: 4),
            Text(tr('عدد القطع: {0}', [list.length]), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            ItemGrid(list, showShop: true),
          ]),
        );
      },
    );
  }

  Widget _row(String title, List<Widget> pills) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [for (final p in pills) Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: p)]),
          ),
        ]),
      );
}
