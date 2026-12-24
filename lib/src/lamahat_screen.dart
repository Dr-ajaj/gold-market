import 'package:material_ui/material_ui.dart';

import 'chat_screen.dart';
import 'item_screen.dart';
import 'l10n.dart';
import 'models.dart';
import 'moderation.dart';
import 'shop_screen.dart';
import 'store.dart';
import 'glass_nav.dart';
import 'theme.dart';
import 'widgets.dart';

/// «ريلز»: قطع المتاجر بملء الشاشة، والسحب للأعلى يعرض التالية.
/// وضع تجربة: صور بدل الفيديو، والإيقاف والصوت شكليّان.
class LamahatScreen extends StatefulWidget {
  const LamahatScreen({super.key});
  @override
  State<LamahatScreen> createState() => _LamahatScreenState();
}

class _LamahatScreenState extends State<LamahatScreen> {
  static const _panel = Color(0xD1121012);
  bool _paused = false;
  bool _muted = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: Store.i, builder: (context, _) => _feed(context));
  }

  Widget _feed(BuildContext context) {
    final items = [for (final x in Store.i.items) if (!Store.i.blockedShops.contains(x.shopId)) x];
    return ColoredBox(
      color: const Color(0xFF121012),
      child: Stack(children: [
        if (items.isEmpty)
          Center(child: Text(tr('لا توجد قطع لعرضها'), style: const TextStyle(color: Colors.white70))),
        PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: items.length,
          onPageChanged: (_) => setState(() => _paused = false),
          itemBuilder: (context, k) => _page(context, items[k]),
        ),
        PositionedDirectional(
          top: 12,
          start: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            decoration: const ShapeDecoration(color: C.brand, shape: StadiumBorder()),
            child: Text(tr('ريلز'), style: const TextStyle(color: C.onBrand, fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  Widget _page(BuildContext context, Item item) {
    final st = Store.i;
    final s = st.shop(item.shopId);
    final liked = st.likedItems.contains(item.id);
    final fav = st.favItems.contains(item.id);
    final mine = st.activeBookingFor(item.id);
    return Stack(fit: StackFit.expand, children: [
      GestureDetector(
        key: ValueKey('media-${item.id}'),
        onTap: () => setState(() => _paused = !_paused),
        child: Image.asset(item.photo, fit: BoxFit.cover),
      ),
      if (_paused)
        const IgnorePointer(
          child: Center(
            child: CircleAvatar(
                radius: 30, backgroundColor: _panel, child: Icon(Icons.play_arrow_rounded, size: 36, color: Colors.white)),
          ),
        ),
      Positioned(
        left: 10,
        right: 10,
        bottom: 10 + navSpace(context),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
          _round(liked ? Icons.thumb_up : Icons.thumb_up_outlined, tr('إعجاب'), () => st.toggleLike(item.id),
              count: st.likes(item.id)),
          _round(fav ? Icons.favorite : Icons.favorite_border, tr('حفظ'), () => st.toggleFav(item.id)),
          _round(Icons.send_outlined, tr('اسأل المتجر'), () => go(context, ChatScreen(s, item: item))),
          _round(Icons.ios_share_rounded, tr('مشاركة'), () => toast(context, tr('نُسخ رابط القطعة (تجربة)'))),
          _round(_muted || _paused ? Icons.volume_off_outlined : Icons.volume_up_outlined,
              _muted ? tr('تشغيل الصوت') : tr('كتم الصوت'), () => setState(() => _muted = !_muted)),
          _round(Icons.more_horiz, tr('المزيد'), () => showModeration(context, s)),
          const SizedBox(height: 4),
          Material(
            color: _panel,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                InkWell(
                  onTap: () => go(context, ShopScreen(s)),
                  child: Row(children: [
                    ShopLogo(s, size: 28),
                    const SizedBox(width: 8),
                    Flexible(
                        child: Text('${s.name} · ${tr(s.city)}', style: const TextStyle(color: Colors.white, fontSize: 14))),
                  ]),
                ),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => go(context, ItemScreen(item)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.name,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        Text(tr('عيار {0} · {1} غ', [item.karat, grams(item.weight)]),
                            style: const TextStyle(color: Color(0xFFCDBFC3), fontSize: 13)),
                        Text('${money(cur(st.priceOf(item)))} $kCurrency',
                            style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                  if (mine != null || s.acceptsBooking)
                    FilledButton(
                      onPressed: () => mine != null ? showMyBookings(context) : bookItem(context, item),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: C.brand,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        textStyle: const TextStyle(fontFamily: kFont, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      child: Text(mine != null ? tr('محجوزة') : tr('احجز القطعة')),
                    ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _round(IconData ic, String label, VoidCallback onTap, {int? count}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Tooltip(
          message: label,
          child: Material(
            color: _panel,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: SizedBox(
                width: 44,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(ic, size: 22, color: Colors.white),
                    if (count != null) Text('$count', style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}
