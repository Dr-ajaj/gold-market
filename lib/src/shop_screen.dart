import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'reviews_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

class ShopScreen extends StatefulWidget {
  final Shop shop;
  const ShopScreen(this.shop, {super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  Category? cat;

  @override
  Widget build(BuildContext context) {
    final s = widget.shop;
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        final all = st.itemsOf(s.id);
        final cats = {for (final x in all) x.category}.toList();
        final shown = cat == null ? all : all.where((x) => x.category == cat).toList();
        final following = st.followShops.contains(s.id);
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                  onPressed: () => toast(context, tr('نُسخ رابط المتجر (تجربة)')),
                  icon: const Icon(Icons.ios_share_rounded)),
              IconButton(
                  onPressed: () => _report(context),
                  icon: const Icon(Icons.flag_outlined)),
            ],
          ),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Container(
              height: 110,
              decoration: BoxDecoration(color: C.card2, borderRadius: BorderRadius.circular(20)),
              alignment: Alignment.center,
              child: Icon(Icons.storefront_outlined, size: 44, color: C.label),
            ),
            const SizedBox(height: 12),
            Row(children: [
              ShopLogo(s, size: 58),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
                    Text(s.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                    if (s.verified) Tag(tr('موثّق ✓')),
                  ]),
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: () => go(context, ReviewsScreen(s)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.star_rounded, size: 17, color: C.gold),
                        const SizedBox(width: 4),
                        Text('${st.rating(s).toStringAsFixed(1)} · ${ratingCountLabel(st.ratingCount(s))} ›',
                            style: TextStyle(color: C.gold, fontSize: 13)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: SizedBox(
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: () => toast(context, tr('سيُفتح واتساب المتجر (تجربة)')),
                        icon: const Icon(Icons.chat_outlined, size: 17),
                        label: Text(tr('واتساب')),
                        style: FilledButton.styleFrom(
                            backgroundColor: C.gold,
                            foregroundColor: C.onGold,
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700)),
                      ))),
              const SizedBox(width: 8),
              Expanded(
                  child: LineButton(tr('اتصال'),
                      icon: Icons.call_outlined, onPressed: () => toast(context, tr('اتصال بـ {0} (تجربة)', [s.phone])))),
              const SizedBox(width: 8),
              Expanded(
                  child: LineButton(following ? tr('تتابعه') : tr('متابعة'),
                      icon: following ? Icons.check : Icons.add, onPressed: () => st.toggleFollow(s.id))),
            ]),
            const SizedBox(height: 12),
            CardBox(
              child: Column(children: [
                KV(tr('العنوان'), tr('{0}، {1}', [s.area, tr(s.city)])),
                KV(tr('ساعات العمل'), s.hours),
                KV(tr('سعر غرام عيار 21'), '${money(cur(s.gram[21]!))} $kCurrency', vColor: C.gold),
                KV(tr('سعر غرام عيار 18'), '${money(cur(s.gram[18]!))} $kCurrency', vColor: C.gold),
                KV(tr('الحجز'), s.acceptsBooking ? tr('متاح · {0} ساعة · عربون {1}', [s.bookingHours, money(cur(s.deposit))]) : tr('غير متاح'),
                    last: true),
              ]),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [
              Pill(tr('الكل ({0})', [all.length]), on: cat == null, onTap: () => setState(() => cat = null)),
              for (final c in cats) Pill(c.label, on: cat == c, onTap: () => setState(() => cat = c)),
            ]),
            const SizedBox(height: 12),
            ItemGrid(shown),
          ]),
        );
      },
    );
  }

  void _report(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: EdgeInsets.all(16), child: Text(tr('الإبلاغ عن المتجر'), style: TextStyle(fontWeight: FontWeight.w700))),
          for (final r in [tr('معلومات غير صحيحة'), tr('أسعار غير مطابقة'), tr('سوء تعامل'), tr('سبب آخر')])
            ListTile(
              title: Text(r),
              onTap: () {
                Navigator.pop(c);
                toast(context, tr('وصل بلاغك إلى الإدارة، شكرًا لك'));
              },
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
