import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

/// التبليغ والحظر، المطلوبان من آبل وغوغل لأي محتوى يرفعه المستخدمون.
void showModeration(BuildContext context, Shop shop) {
  Widget row(BuildContext c, IconData ic, String t, VoidCallback onTap, {Color? color}) => ListTile(
        leading: Icon(ic, color: color ?? C.label),
        title: Text(t, style: TextStyle(color: color ?? C.text, fontSize: 15)),
        onTap: () {
          Navigator.pop(c);
          onTap();
        },
      );
  showModalBottomSheet(
    context: context,
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 8),
        Text(tr('إبلاغ'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        for (final k in ['محتوى غير لائق', 'احتيال أو معلومات كاذبة', 'الصورة لا تطابق القطعة', 'إساءة أو مضايقة'])
          row(c, Icons.flag_outlined, tr(k), () => toast(context, tr('وصل بلاغك، وسنراجعه خلال 24 ساعة (تجربة)'))),
        Divider(height: 1, color: C.edge),
        row(c, Icons.block, Store.i.blockedShops.contains(shop.id) ? tr('إلغاء الحظر') : tr('حظر المتجر'), () {
          Store.i.toggleBlock(shop.id);
          if (Store.i.blockedShops.contains(shop.id)) toast(context, tr('تم حظر المتجر'));
        }, color: C.danger),
      ]),
    ),
  );
}

/// المتاجر المحظورة (من «حسابي»).
class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('المتاجر المحظورة'))),
        body: ListenableBuilder(
          listenable: Store.i,
          builder: (context, _) => ListView(padding: const EdgeInsets.all(16), children: [
            for (final id in Store.i.blockedShops)
              Row(children: [
                ShopLogo(Store.i.shop(id), size: 36),
                const SizedBox(width: 10),
                Expanded(child: Text(Store.i.shop(id).name)),
                TextButton(onPressed: () => Store.i.toggleBlock(id), child: Text(tr('إلغاء الحظر'))),
              ]),
          ]),
        ),
      );
}

/// يعرض الشروط مرة واحدة قبل أول رسالة.
Future<bool> ensureTerms(BuildContext context) async {
  if (Store.i.termsAccepted) return true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr('شروط الاستخدام')),
      content: Text(tr('يُمنع المحتوى المسيء أو غير اللائق والاحتيال والمضايقة. يمكنك الإبلاغ والحظر في أي وقت، ونحذف المخالف ونوقف صاحبه.')),
      actions: [TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('أوافق')))],
    ),
  );
  if (ok == true) Store.i.acceptTerms();
  return ok == true;
}
