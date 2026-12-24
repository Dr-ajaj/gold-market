import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'moderation.dart';
import 'bookings_screen.dart';
import 'chat_screen.dart';
import 'store.dart';
import 'glass_nav.dart';
import 'theme.dart';
import 'theme_curtain.dart';
import 'lock/lock_ui.dart';
import 'tools_screen.dart';
import 'widgets.dart';
import 'location_sheet.dart';
import 'l10n.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final u = st.user;
    return ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + navSpace(context)), children: [
      if (u == null)
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr('أنت تتصفح كضيف'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text(tr('سجّل الدخول لحجز القطع وحفظ المفضلة واستلام الإشعارات.'),
                style: TextStyle(color: C.label, fontSize: 13)),
            const SizedBox(height: 12),
            GoldButton(tr('تسجيل الدخول'), icon: Icons.login,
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
            child: Text(u.name.isEmpty ? tr('؟') : u.name.characters.first,
                style: TextStyle(color: C.gold, fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(u.name), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              Text(tr('{0} · مؤكَّد ✓ · {1}', [u.phone, tr(u.city)]), style: TextStyle(color: C.label, fontSize: 12)),
            ]),
          ),
          IconButton(onPressed: () => _edit(context), icon: const Icon(Icons.edit_outlined)),
        ]),
      const SizedBox(height: 14),
      CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(children: [
          _nav(Icons.lock_clock_outlined, tr('حجوزاتي'), st.bookings.where((b) => b.status.active).length,
              () => openBookings(Navigator.of(context))),
          Divider(height: 1, color: C.edge),
          _nav(Icons.chat_bubble_outline, tr('رسائلي'), st.chats.length, () => go(context, const ChatsScreen())),
        ]),
      ),
      const SizedBox(height: 8),
      Row(children: [
        _stat('${st.favItems.length}', tr('المفضلة'), () => tabIndex.value = 3),
        const SizedBox(width: 8),
        _stat('${st.followShops.length}', tr('متاجر أتابعها'), () => tabIndex.value = 3),
      ]),
      SectionTitle(tr('أدوات')),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.9,
        children: [
          _tool(context, Icons.calculate_outlined, tr('حاسبة الزكاة'), const ZakatScreen()),
          _tool(context, Icons.scale_outlined, tr('حاسبة القطعة'), const PieceCalcScreen()),
          _tool(context, Icons.swap_horiz_rounded, tr('تحويل العيارات'), const KaratScreen()),
          _tool(context, Icons.notifications_active_outlined, tr('تنبيه سعر'), null),
          _tool(context, Icons.qr_code_scanner, tr('التحقق من فاتورة'), null),
          _tool(context, Icons.show_chart, tr('مخطط السعر'), null),
        ],
      ),
      SectionTitle(tr('الإعدادات')),
      CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(children: [
          _sw(tr('إشعارات القطع الجديدة'), st.notifyNewItems, (v) => st.setNotify(items: v)),
          _sw(tr('إشعارات الحجوزات'), st.notifyBookings, (v) => st.setNotify(book: v)),
          _sw(tr('المظهر الفاتح'), st.light, ThemeCurtain.set),
          _row(tr('الدولة'), st.country.name, () => pickLocation(context)),
          _row(tr('المدينة والمدى'), '${tr(st.city)} · ${rangeLabel(st.range)}', () => pickLocation(context)),
          _row(tr('العملة'), st.currency.name, () => _pickCurrency(context)),
          _row(tr('الأمان'), '›', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SecurityScreen()))),
          _row(tr('اللغة'), st.lang == 'en' ? 'English' : 'العربية', () => st.setLang(st.lang == 'en' ? 'ar' : 'en')),
          if (st.blockedShops.isNotEmpty)
            _row(tr('المتاجر المحظورة'), '${st.blockedShops.length}', () => go(context, const BlockedScreen())),
          _row(tr('الدعم'), '›', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportScreen()))),
          _row(tr('الشروط والخصوصية'), '›', () => toast(context, tr('ستُضاف قبل الإطلاق'))),
          if (u != null) _row(tr('تسجيل الخروج'), '›', st.logout),
          if (u != null)
            _row(tr('حذف الحساب'), '›', () => _delete(context), color: C.danger, last: true),
        ]),
      ),
      const SizedBox(height: 14),
      Text(tr('الإصدار 0.0.5 · وضع التجربة'), textAlign: TextAlign.center, style: TextStyle(color: C.label, fontSize: 11)),
    ]);
  }

  Widget _nav(IconData ic, String t, int n, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(children: [
            Icon(ic, size: 21, color: C.gold),
            const SizedBox(width: 10),
            Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            if (n > 0) ...[const SizedBox(width: 8), Badge(label: Text('$n'), backgroundColor: C.gold, textColor: C.onGold)],
            const Spacer(),
            Icon(Store.i.lang == 'en' ? Icons.chevron_right : Icons.chevron_left, color: C.label),
          ]),
        ),
      );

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
            ? toast(context, tr('{0}: ستتوفر هذه الميزة لاحقًا', [t]))
            : Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
        child: Row(children: [
          Icon(ic, size: 20, color: screen == null ? C.label : C.gold),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: TextStyle(fontSize: 13, color: screen == null ? C.label : C.text))),
          if (screen == null) Text(tr('قريبًا'), style: TextStyle(color: C.label, fontSize: 11)),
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
          Text(tr('العملة'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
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
            child: Text(tr('أسعار التحويل تقريبية في وضع التجربة.'),
                style: TextStyle(color: C.label, fontSize: 11)),
          ),
        ]),
      ),
    );
  }

  void _edit(BuildContext context) {
    final u = Store.i.user!;
    final name = TextEditingController(text: u.name);
    final city = TextEditingController(text: tr(u.city));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: InputDecoration(labelText: tr('الاسم'))),
          const SizedBox(height: 10),
          TextField(controller: city, decoration: InputDecoration(labelText: tr('المدينة'))),
          const SizedBox(height: 14),
          GoldButton(tr('حفظ'), onPressed: () {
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
        title: Text(tr('هل تريد حذف الحساب؟')),
        content: Text(tr('ستُحذف المفضلة والحجوزات والتقييمات وجميع بياناتك نهائيًا.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('رجوع'))),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: Text(tr('حذف'), style: TextStyle(color: C.danger))),
        ],
      ),
    );
    if (y == true) {
      Store.i.deleteAccount();
      if (context.mounted) toast(context, tr('حُذف الحساب'));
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
        appBar: AppBar(title: Text(tr('تسجيل الدخول'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Icon(Icons.diamond_outlined, size: 54, color: C.gold),
          const SizedBox(height: 10),
          Text(tr('أهلًا بك'), textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(tr('سنرسل رمز تحقق إلى جوالك'), textAlign: TextAlign.center, style: TextStyle(color: C.label)),
          const SizedBox(height: 20),
          TextField(
            controller: phone,
            enabled: !sent,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: tr('رقم الجوال'), prefixIcon: Icon(Icons.phone_iphone)),
          ),
          if (sent) ...[
            const SizedBox(height: 10),
            TextField(controller: name, decoration: InputDecoration(labelText: tr('الاسم'), prefixIcon: Icon(Icons.person_outline))),
            const SizedBox(height: 10),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              maxLength: 4,
              decoration: InputDecoration(labelText: tr('الرمز'), counterText: '', prefixIcon: Icon(Icons.pin_outlined)),
            ),
            Text(tr('وضع التجربة: أدخل أي 4 أرقام.'), style: TextStyle(color: C.warn, fontSize: 12)),
          ],
          const SizedBox(height: 18),
          GoldButton(sent ? tr('دخول') : tr('إرسال الرمز'), onPressed: _go),
          const SizedBox(height: 10),
          Text(tr('أو'), textAlign: TextAlign.center, style: TextStyle(color: C.label)),
          const SizedBox(height: 10),
          LineButton(tr('الدخول بالبريد الإلكتروني'), icon: Icons.mail_outline, onPressed: () => toast(context, tr('سيتوفر الدخول بالبريد الإلكتروني لاحقًا'))),
          const SizedBox(height: 8),
          LineButton('Apple / Google', icon: Icons.account_circle_outlined, onPressed: () => toast(context, tr('سيتوفر لاحقًا'))),
        ]),
      );

  void _go() {
    if (!sent) {
      if (phone.text.trim().length < 9) return toast(context, tr('أدخل رقم جوال صحيحًا'));
      setState(() => sent = true);
      return;
    }
    if (code.text.trim().length != 4) return toast(context, tr('الرمز مكوّن من 4 أرقام'));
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
  String kind = tr('مشكلة في التطبيق');
  final msg = TextEditingController();

  @override
  void dispose() {
    msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('الدعم'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final k in [tr('مشكلة في التطبيق'), tr('مشكلة مع متجر'), tr('حجز'), tr('اقتراح')])
              Pill(k, on: kind == k, onTap: () => setState(() => kind = k)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: msg,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: tr('صف لنا المشكلة أو الاقتراح…'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: C.edge)),
            ),
          ),
          const SizedBox(height: 14),
          GoldButton(tr('إرسال'), onPressed: () {
            if (msg.text.trim().isEmpty) return toast(context, tr('يُرجى كتابة الرسالة'));
            Navigator.pop(context);
            toast(context, tr('وصلت رسالتك إلى الدعم ✓ (تجربة)'));
          }),
          const SizedBox(height: 16),
          SectionTitle(tr('أسئلة شائعة')),
          for (final f in [
            [tr('كيف يعمل الحجز؟'), tr('تُحجز القطعة باسمك لمدة يحددها المتجر مقابل عربون يُخصم من السعر. الحجز للقطعة وليس للسعر، ويُحسب السعر النهائي حسب سعر الذهب وقت الاستلام.')],
            [tr('لماذا يتغير السعر؟'), tr('السعر = الوزن × (سعر الغرام لدى المتجر + المصنعية للغرام)، ويتغير سعر الغرام مع سعر الذهب.')],
            [tr('كيف أقيّم متجرًا؟'), tr('بعد إتمام الشراء عبر حجز في التطبيق، يظهر زر «قيّم المتجر» في صفحة حجوزاتي وفي صفحة تقييمات المتجر.')],
            [tr('ما معنى «موثّق»؟'), tr('تحققت الإدارة من معلومات المتجر.')],
          ])
            ExpansionTile(
              title: Text(f[0], style: const TextStyle(fontSize: 14)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [Text(f[1], style: TextStyle(color: C.label, fontSize: 13, height: 1.6))],
            ),
        ]),
      );
}
