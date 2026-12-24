import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

/// «126 تقييمًا» مع مطابقة العدد للمعدود.
String ratingCountLabel(int n) {
  final r = n % 100;
  if (n == 1) return tr('تقييم واحد');
  if (n == 2) return tr('تقييمان');
  if (r >= 3 && r <= 10) return tr('{0} تقييمات', [n]);
  if (r >= 11) return tr('{0} تقييمًا', [n]);
  return tr('{0} تقييم', [n]);
}

/// تقييمات المتجر وكيفية التقييم. التقييم متاح لمن أتمّ الشراء فقط.
class ReviewsScreen extends StatelessWidget {
  final Shop shop;
  const ReviewsScreen(this.shop, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) {
          final st = Store.i;
          final open = st.reviewable(shop.id);
          final mine = st.reviews.where((r) => r.shopId == shop.id).toList();
          return Scaffold(
            appBar: AppBar(title: Text(tr('التقييمات'))),
            body: ListView(padding: const EdgeInsets.all(16), children: [
              CardBox(
                child: Column(children: [
                  Text(shop.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(st.rating(shop).toStringAsFixed(1),
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: C.gold)),
                  Text(tr('{0} · أرقام تجريبية', [ratingCountLabel(st.ratingCount(shop))]),
                      style: TextStyle(color: C.label, fontSize: 12)),
                ]),
              ),
              const SizedBox(height: 10),
              CardBox(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(tr('كيف أقيّم المتجر؟'), style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                    open == null
                        ? tr('التقييم متاح لمن اشترى من المتجر فقط. احجز قطعة، ثم استلمها من المتجر، وسيظهر لك زر التقييم هنا وفي صفحة حجوزاتي.')
                        : tr('أتممت شراء {0} من هذا المتجر، ويمكنك الآن تقييمه.', [open.item.name]),
                    style: TextStyle(color: C.label, fontSize: 13, height: 1.6),
                  ),
                  if (open != null) ...[
                    const SizedBox(height: 12),
                    GoldButton(tr('قيّم المتجر'), icon: Icons.star_outline, onPressed: () => showReviewSheet(context, open)),
                  ],
                ]),
              ),
              if (mine.isNotEmpty) SectionTitle(tr('تقييماتك')),
              for (final r in mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CardBox(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _Stars(r.stars, size: 20),
                      if (r.comment.isNotEmpty) ...[const SizedBox(height: 6), Text(r.comment)],
                    ]),
                  ),
                ),
            ]),
          );
        },
      );
}

class _Stars extends StatelessWidget {
  final int value;
  final double size;
  final ValueChanged<int>? onTap;
  const _Stars(this.value, {this.size = 40, this.onTap});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var k = 1; k <= 5; k++)
          if (onTap == null)
            Icon(k <= value ? Icons.star_rounded : Icons.star_border_rounded, size: size, color: C.gold)
          else
            IconButton(
              key: ValueKey('star$k'),
              tooltip: tr('{0} من 5', [k]),
              onPressed: () => onTap!(k),
              icon: Icon(k <= value ? Icons.star_rounded : Icons.star_border_rounded, size: size, color: C.gold),
            ),
      ]);
}

Future<void> showReviewSheet(BuildContext context, Booking b) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReviewSheet(b),
  );
  if (sent == true && context.mounted) toast(context, tr('شكرًا لك، أُضيف تقييمك ✓'));
}

class _ReviewSheet extends StatefulWidget {
  final Booking booking;
  const _ReviewSheet(this.booking);
  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int stars = 0;
  final comment = TextEditingController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: Text(tr('تقييم المتجر'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              IconButton(tooltip: tr('إغلاق'), onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ]),
            Text(tr('كيف كانت تجربتك مع {0}؟', [widget.booking.shop.name]), style: TextStyle(color: C.label, fontSize: 13)),
            const SizedBox(height: 8),
            _Stars(stars, onTap: (v) => setState(() => stars = v)),
            const SizedBox(height: 10),
            TextField(
              controller: comment,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: tr('اكتب تعليقًا (اختياري)'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: C.edge)),
              ),
            ),
            const SizedBox(height: 10),
            GoldButton(tr('إرسال التقييم'),
                onPressed: stars == 0
                    ? null
                    : () {
                        Store.i.addReview(widget.booking, stars, comment.text.trim());
                        Navigator.pop(context, true);
                      }),
          ]),
        ),
      );
}
