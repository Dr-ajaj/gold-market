import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'lock/lock_ui.dart';
import 'tools_screen.dart';
import 'widgets.dart';
import 'location_sheet.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final u = st.user;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      if (u == null)
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('أنت تتصفح كضيف', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text('سجّل الدخول لحجز القطع وحفظ المفضلة واستلام الإشعارات.',
                style: TextStyle(color: C.label, fontSize: 13)),
            const SizedBox(height: 12),
            GoldButton('تسجيل الدخول', icon: Icons.login,
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()))),
          ]),
        )
      else
        Row(children: [
          Container(
            width: 54,
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: C.card2, shape: BoxShape.circle),
            child: Text(u.name.isEmpty ? '؟' : u.name.characters.first,
                style: TextStyle(color: C.gold, fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(u.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              Text('${u.phone} · مؤكَّد ✓ · ${u.city}', style: TextStyle(color: C.label, fontSize: 12)),
            ]),
          ),
          IconButton(onPressed: () => _edit(context), icon: const Icon(Icons.edit_outlined)),
        ]),
      const SizedBox(height: 14),
      Row(children: [
        _stat('${st.favItems.length}', 'المفضلة', () => tabIndex.value = 2),
        const SizedBox(width: 8),
        _stat('${st.followShops.length}', 'متاجر أتابعها', () => tabIndex.value = 2),
        const SizedBox(width: 8),
        _stat('${st.bookings.where((b) => b.status.active).length}', 'حجوزات', () => tabIndex.value = 3),
      ]),
      const SectionTitle('أدوات'),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.9,
        children: [
          _tool(context, Icons.calculate_outlined, 'حاسبة الزكاة', const ZakatScreen()),
          _tool(context, Icons.scale_outlined, 'حاسبة القطعة', const PieceCalcScreen()),
          _tool(context, Icons.swap_horiz_rounded, 'تحويل العيارات', const KaratScreen()),
          _tool(context, Icons.notifications_active_outlined, 'تنبيه سعر', null),
          _tool(context, Icons.qr_code_scanner, 'التحقق من فاتورة', null),
          _tool(context, Icons.show_chart, 'مخطط السعر', null),
        ],
      ),
      const SectionTitle('الإعدادات'),
      CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(children: [
          _sw('إشعارات القطع الجديدة', st.notifyNewItems, (v) => st.setNotify(items: v)),
          _sw('إشعارات الحجوزات', st.notifyBookings, (v) => st.setNotify(book: v)),
          _sw('المظهر الفاتح', st.light, st.setLight),
          _row('المدينة والمدى', '${st.city} · ${rangeLabel(st.range)}', () => pickLocation(context)),
          _row('العملة', st.currency.name, () => _pickCurrency(context)),
          _row('الأمان', '›', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SecurityScreen()))),
          _row('اللغة', 'العربية', () => toast(context, 'ستتوفر الإنجليزية لاحقًا')),
          _row('الدعم', '›', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportScreen()))),
          _row('الشروط والخصوصية', '›', () => toast(context, 'ستُضاف قبل الإطلاق')),
          if (u != null) _row('تسجيل الخروج', '›', st.logout),
          if (u != null)
            _row('حذف الحساب', '›', () => _delete(context), color: C.danger, last: true),
        ]),
      ),
      const SizedBox(height: 14),
      Text('الإصدار 0.0.4 · وضع التجربة', textAlign: TextAlign.center, style: TextStyle(color: C.label, fontSize: 11)),
    ]);
  }

  Widget _stat(String v, String k, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: C.card2, borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Text(v, style: TextStyle(color: C.gold, fontWeight: FontWeight.w700, fontSize: 17)),
              Text(k, style: TextStyle(color: C.label, fontSize: 11)),
            ]),
          ),
        ),
      );

  Widget _tool(BuildContext context, IconData ic, String t, Widget? screen) => CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        onTap: () => screen == null
            ? toast(context, '$t: ستتوفر هذه الميزة لاحقًا')
            : Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
        child: Row(children: [
          Icon(ic, size: 20, color: screen == null ? C.label : C.gold),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: TextStyle(fontSize: 13, color: screen == null ? C.label : C.text))),
          if (screen == null) Text('قريبًا', style: TextStyle(color: C.label, fontSize: 11)),
        ]),
      );

  Widget _sw(String t, bool v, ValueChanged<bool> f) => Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: C.edge))),
        child: Row(children: [Expanded(child: Text(t, style: const TextStyle(fontSize: 14))), Switch(value: v, onChanged: f)]),
      );

  Widget _row(String t, String v, VoidCallback onTap, {Color? color, bool last = false}) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: C.edge))),
          child: Row(children: [
            Expanded(child: Text(t, style: TextStyle(fontSize: 14, color: color ?? C.text))),
            Text(v, style: TextStyle(color: C.label)),
          ]),
        ),
      );

  void _pickCurrency(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 14),
          const Text('العملة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          for (final c in currencies)
            ListTile(
              title: Text(c.name),
              trailing: Text(c.symbol, style: TextStyle(color: C.label)),
              leading: Icon(c == Store.i.currency ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: c == Store.i.currency ? C.gold : C.label),
              onTap: () {
                Store.i.setCurrency(c);
                Navigator.pop(context);
              },
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text('أسعار التحويل تقريبية في وضع التجربة.',
                style: TextStyle(color: C.label, fontSize: 11)),
          ),
        ]),
      ),
    );
  }

  void _edit(BuildContext context) {
    final u = Store.i.user!;
    final name = TextEditingController(text: u.name);
    final city = TextEditingController(text: u.city);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
          const SizedBox(height: 10),
          TextField(controller: city, decoration: const InputDecoration(labelText: 'المدينة')),
          const SizedBox(height: 14),
          GoldButton('حفظ', onPressed: () {
            Store.i.login(name.text.trim(), u.phone, city.text.trim());
            Navigator.pop(c);
          }),
        ]),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final y = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('هل تريد حذف الحساب؟'),
        content: const Text('ستُحذف المفضلة والحجوزات والتقييمات وجميع بياناتك نهائيًا.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: Text('حذف', style: TextStyle(color: C.danger))),
        ],
      ),
    );
    if (y == true) {
      Store.i.deleteAccount();
      if (context.mounted) toast(context, 'حُذف الحساب');
    }
  }
}

/// دخول برقم الجوال + رمز (وضع تجربة: أي 4 أرقام بتمشي).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final code = TextEditingController();
  final name = TextEditingController();
  bool sent = false;

  @override
  void dispose() {
    phone.dispose();
    code.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('تسجيل الدخول')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Icon(Icons.diamond_outlined, size: 54, color: C.gold),
          const SizedBox(height: 10),
          const Text('أهلًا بك', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('سنرسل رمز تحقق إلى جوالك', textAlign: TextAlign.center, style: TextStyle(color: C.label)),
          const SizedBox(height: 20),
          TextField(
            controller: phone,
            enabled: !sent,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'رقم الجوال', prefixIcon: Icon(Icons.phone_iphone)),
          ),
          if (sent) ...[
            const SizedBox(height: 10),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 10),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              maxLength: 4,
              decoration: const InputDecoration(labelText: 'الرمز', counterText: '', prefixIcon: Icon(Icons.pin_outlined)),
            ),
            Text('وضع التجربة: أدخل أي 4 أرقام.', style: TextStyle(color: C.warn, fontSize: 12)),
          ],
          const SizedBox(height: 18),
          GoldButton(sent ? 'دخول' : 'إرسال الرمز', onPressed: _go),
          const SizedBox(height: 10),
          Text('أو', textAlign: TextAlign.center, style: TextStyle(color: C.label)),
          const SizedBox(height: 10),
          LineButton('الدخول بالبريد الإلكتروني', icon: Icons.mail_outline, onPressed: () => toast(context, 'سيتوفر الدخول بالبريد الإلكتروني لاحقًا')),
          const SizedBox(height: 8),
          LineButton('Apple / Google', icon: Icons.account_circle_outlined, onPressed: () => toast(context, 'سيتوفر لاحقًا')),
        ]),
      );

  void _go() {
    if (!sent) {
      if (phone.text.trim().length < 9) return toast(context, 'أدخل رقم جوال صحيحًا');
      setState(() => sent = true);
      return;
    }
    if (code.text.trim().length != 4) return toast(context, 'الرمز مكوّن من 4 أرقام');
    Store.i.login(name.text.trim().isEmpty ? 'عميل' : name.text.trim(), phone.text.trim(), 'الرياض');
    Navigator.pop(context, true);
  }
}

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  String kind = 'مشكلة في التطبيق';
  final msg = TextEditingController();

  @override
  void dispose() {
    msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الدعم')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final k in ['مشكلة في التطبيق', 'مشكلة مع متجر', 'حجز', 'اقتراح'])
              Pill(k, on: kind == k, onTap: () => setState(() => kind = k)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: msg,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'صف لنا المشكلة أو الاقتراح…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: C.edge)),
            ),
          ),
          const SizedBox(height: 14),
          GoldButton('إرسال', onPressed: () {
            if (msg.text.trim().isEmpty) return toast(context, 'يُرجى كتابة الرسالة');
            Navigator.pop(context);
            toast(context, 'وصلت رسالتك إلى الدعم ✓ (تجربة)');
          }),
          const SizedBox(height: 16),
          const SectionTitle('أسئلة شائعة'),
          for (final f in const [
            ['كيف يعمل الحجز؟', 'تُحجز القطعة باسمك لمدة يحددها المتجر مقابل عربون يُخصم من السعر. الحجز للقطعة وليس للسعر، ويُحسب السعر النهائي حسب سعر الذهب وقت الاستلام.'],
            ['لماذا يتغير السعر؟', 'السعر = الوزن × (سعر الغرام لدى المتجر + المصنعية للغرام)، ويتغير سعر الغرام مع سعر الذهب.'],
            ['كيف أقيّم متجرًا؟', 'بعد إتمام الشراء عبر حجز في التطبيق، يظهر زر «قيّم المتجر» في صفحة حجوزاتي وفي صفحة تقييمات المتجر.'],
            ['ما معنى «موثّق»؟', 'تحققت الإدارة من معلومات المتجر.'],
          ])
            ExpansionTile(
              title: Text(f[0], style: const TextStyle(fontSize: 14)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [Text(f[1], style: TextStyle(color: C.label, fontSize: 13, height: 1.6))],
            ),
        ]),
      );
}
