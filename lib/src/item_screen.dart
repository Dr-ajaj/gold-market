import 'package:material_ui/material_ui.dart';

import 'account_screen.dart';
import 'demo_data.dart';
import 'models.dart';
import 'shop_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class ItemScreen extends StatelessWidget {
  final Item item;
  const ItemScreen(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        final s = st.shop(item.shopId);
        final gram = s.gram[item.karat]!;
        final price = st.priceOf(item);
        final fav = st.favItems.contains(item.id);
        final mine = st.activeBookingFor(item.id);
        return Scaffold(
          appBar: AppBar(),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Container(
              height: 230,
              decoration: BoxDecoration(color: C.card2, borderRadius: BorderRadius.circular(22)),
              child: Stack(alignment: Alignment.center, children: [
                Icon(item.category.icon, size: 96, color: C.gold),
                const Positioned(top: 10, left: 10, child: Pill('فيديو', icon: Icons.play_arrow_rounded)),
                Positioned(
                  bottom: 12,
                  child: Row(children: [
                    for (var k = 0; k < 4; k++)
                      Container(
                        width: 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: k == 0 ? C.gold : C.outline),
                      ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Text('${item.name} عيار ${item.karat}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            GestureDetector(
              onTap: () => go(context, ShopScreen(s)),
              child: Text('${s.name} › · كود القطعة ${item.code}', style: const TextStyle(color: C.label, fontSize: 12)),
            ),
            const SizedBox(height: 12),
            CardBox(
              child: Column(children: [
                KV('الوزن', '${item.weight.toStringAsFixed(2)} غ'),
                KV('العيار', '${item.karat}'),
                KV('سعر الغرام (حسب المحل، لحظي)', money(gram)),
                KV('المصنعية', '${money(item.makingPerGram)} / غ'),
                KV('السعر الآن', '${money(price)} $kCurrency', bold: true, last: true),
              ]),
            ),
            const SizedBox(height: 10),
            if (s.acceptsBooking)
              CardBox(
                border: C.warnBg,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Icon(Icons.lock_clock_outlined, size: 18, color: C.gold),
                    SizedBox(width: 6),
                    Text('احجزها بسعر ثابت', style: TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    'عربون ${money(s.deposit)} · السعر بيتثبّت ${s.bookingHours} ساعة. إذا ما إجيت بالوقت، القطعة بترجع للعرض.\n${s.depositPolicy}',
                    style: const TextStyle(color: C.label, fontSize: 12, height: 1.6),
                  ),
                ]),
              )
            else
              const CardBox(
                child: Text('هالمحل ما بيستقبل حجوزات بالتطبيق. تواصل معو مباشرة.',
                    style: TextStyle(color: C.label, fontSize: 13)),
              ),
            const SizedBox(height: 12),
            if (mine != null)
              GoldButton('محجوزة إلك · فرجيني الحجز', icon: Icons.qr_code_2, onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                tabIndex.value = 3;
              })
            else if (s.acceptsBooking)
              GoldButton('احجز القطعة', icon: Icons.lock_outline, onPressed: () => _book(context, s, price)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: LineButton(fav ? 'بالمفضلة' : 'مفضلة',
                      icon: fav ? Icons.favorite : Icons.favorite_border, onPressed: () => st.toggleFav(item.id))),
              const SizedBox(width: 8),
              Expanded(
                  child: LineButton('مشاركة',
                      icon: Icons.ios_share_rounded, onPressed: () => toast(context, 'انتسخ رابط القطعة (تجربة)'))),
            ]),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => toast(context, 'وصل البلاغ للإدارة، شكراً'),
                child: const Text('بلاغ: الصورة أو المعلومات مو مطابقة', style: TextStyle(color: C.label, fontSize: 12)),
              ),
            ),
          ]),
        );
      },
    );
  }

  Future<void> _book(BuildContext context, Shop s, double price) async {
    final st = Store.i;
    if (st.user == null) {
      final ok = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const LoginScreen()));
      if (ok != true || !context.mounted) return;
    }
    final yes = await showModalBottomSheet<bool>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('تأكيد الحجز', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            KV('القطعة', '${item.name} ${item.karat} · ${grams(item.weight)}غ'),
            KV('السعر المثبّت', '${money(price)} $kCurrency', vColor: C.gold),
            KV('العربون', money(s.deposit)),
            KV('مدة الحجز', '${s.bookingHours} ساعة', last: true),
            const SizedBox(height: 6),
            Text('المرحلة ١: العربون بيندفع بالمحل. الدفع أونلاين (Apple Pay، مدى) بالمرحلة ٣.',
                style: const TextStyle(color: C.label, fontSize: 12)),
            const SizedBox(height: 14),
            GoldButton('أكّد الحجز', onPressed: () => Navigator.pop(c, true)),
          ]),
        ),
      ),
    );
    if (yes != true || !context.mounted) return;
    st.book(item);
    toast(context, 'انبعت طلب الحجز للمحل ✓');
    Navigator.of(context).popUntil((r) => r.isFirst);
    tabIndex.value = 3;
  }
}
