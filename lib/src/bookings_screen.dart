import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'models.dart';
import 'reviews_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      Store.i.sweepExpired();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final active = st.bookings.where((b) => b.status.active).toList();
    final old = st.bookings.where((b) => !b.status.active).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      const Text('حجوزاتي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      if (st.bookings.isEmpty)
        Padding(
          padding: EdgeInsets.symmetric(vertical: 60),
          child: Column(children: [
            Icon(Icons.lock_clock_outlined, size: 48, color: C.label),
            SizedBox(height: 10),
            Text('لا توجد حجوزات بعد', style: TextStyle(color: C.label)),
            SizedBox(height: 4),
            Text('افتح أي قطعة واضغط «احجز القطعة»', style: TextStyle(color: C.label, fontSize: 12)),
          ]),
        ),
      for (final b in active) _active(context, b),
      if (old.isNotEmpty) const SectionTitle('السجل'),
      for (final b in old)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CardBox(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Icon(b.item.category.icon, color: C.label),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${b.item.name} ${b.item.karat} · ${b.shop.name}',
                    style: const TextStyle(fontSize: 13)),
              ),
              if (b.status == BookingStatus.done && st.reviewFor(b) == null)
                Pill('قيّم المتجر', icon: Icons.star_outline, on: true, onTap: () => showReviewSheet(context, b))
              else if (st.reviewFor(b) case final r?)
                Text('تقييمك: ${r.stars} من 5', style: TextStyle(color: C.gold, fontSize: 12))
              else
                Tag.grey(b.status.label),
            ]),
          ),
        ),
    ]);
  }

  Widget _active(BuildContext context, Booking b) {
    final left = b.expires.difference(DateTime.now());
    final hh = left.inHours.toString().padLeft(2, '0');
    final mm = (left.inMinutes % 60).toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    final ok = b.status == BookingStatus.accepted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        CardBox(
          child: Column(children: [
            ok ? Tag(b.status.label) : Tag.warn(b.status.label),
            const SizedBox(height: 10),
            Text('${b.item.name} ${b.item.karat} · ${grams(b.item.weight)}غ · ${b.shop.name}',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Text('$hh:$mm:$ss',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: C.gold, letterSpacing: 1)),
            Text('الوقت المتبقي على انتهاء الحجز', style: TextStyle(color: C.label, fontSize: 12)),
            const SizedBox(height: 12),
            if (ok) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: QrImageView(data: 'GM-BOOKING:${b.id}', size: 150, padding: EdgeInsets.zero),
              ),
              const SizedBox(height: 6),
              Text('أبرز هذا الرمز في المتجر · ${b.id}', style: TextStyle(color: C.label, fontSize: 12)),
            ] else
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('عند موافقة المتجر سيظهر رمز QR هنا ويصلك إشعار.',
                    textAlign: TextAlign.center, style: TextStyle(color: C.label, fontSize: 12)),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        CardBox(
          child: Column(children: [
            KV('السعر الحالي (غير مثبّت)', '${money(cur(Store.i.priceOf(b.item)))} $kCurrency', vColor: C.gold),
            KV('العربون', '${money(cur(b.deposit))} $kCurrency (يُخصم)', last: true),
            const SizedBox(height: 4),
            Text('الحجز للقطعة وليس للسعر. يُحسب السعر النهائي حسب سعر الذهب وقت الاستلام.',
                style: TextStyle(color: C.label, fontSize: 12, height: 1.6)),
          ]),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: LineButton('الموقع',
                  icon: Icons.place_outlined, onPressed: () => toast(context, 'سيُفتح الموقع على الخريطة: ${b.shop.area} (تجربة)'))),
          const SizedBox(width: 8),
          Expanded(
            child: LineButton('إلغاء', icon: Icons.close, color: C.danger, onPressed: () async {
              final y = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('هل تريد إلغاء الحجز؟'),
                  content: Text(b.shop.depositPolicy),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
                    TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: Text('إلغاء الحجز', style: TextStyle(color: C.danger))),
                  ],
                ),
              );
              if (y == true) Store.i.cancel(b);
            }),
          ),
        ]),
        if (ok)
          TextButton(
            onPressed: () {
              Store.i.complete(b);
              showReviewSheet(context, b);
            },
            child: Text('تجربة: محاكاة إتمام الشراء في المتجر', style: TextStyle(color: C.warn, fontSize: 12)),
          ),
      ]),
    );
  }
}
