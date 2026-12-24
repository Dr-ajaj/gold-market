import 'package:material_ui/material_ui.dart';

import 'item_screen.dart';
import 'models.dart';
import 'shop_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'l10n.dart';

void go(BuildContext c, Widget w) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(m)));

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? border;
  final VoidCallback? onTap;
  const CardBox({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.border, this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: C.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18), side: BorderSide(color: border ?? C.edge)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final bool on;
  final IconData? icon;
  final VoidCallback? onTap;
  const Pill(this.text, {super.key, this.on = false, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: on ? C.gold : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: on ? C.gold : C.outline)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 16, color: on ? C.onGold : C.text), const SizedBox(width: 6)],
              Text(text,
                  style: TextStyle(
                      fontSize: 13, color: on ? C.onGold : C.text, fontWeight: on ? FontWeight.w500 : FontWeight.w400)),
            ]),
          ),
        ),
      );
}

class Tag extends StatelessWidget {
  final String text;
  final Color? _bg, _fg;
  final int _k;
  const Tag(this.text, {super.key, Color? bg, Color? fg}) : _bg = bg, _fg = fg, _k = 0;
  const Tag.warn(this.text, {super.key}) : _bg = null, _fg = null, _k = 1;
  const Tag.grey(this.text, {super.key}) : _bg = null, _fg = null, _k = 2;
  Color get bg => _bg ?? [C.okBg, C.warnBg, C.edge][_k];
  Color get fg => _fg ?? [C.ok, C.warn, C.label][_k];

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: TextStyle(fontSize: 11, color: fg)),
      );
}

class GoldButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  const GoldButton(this.text, {super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 50,
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
          style: FilledButton.styleFrom(
            backgroundColor: C.gold,
            foregroundColor: C.onGold,
            disabledBackgroundColor: C.edge,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontFamily: kFont, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          label: Text(text),
        ),
      );
}

class LineButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? _color;
  const LineButton(this.text, {super.key, this.onPressed, this.icon, Color? color}) : _color = color;
  Color get color => _color ?? C.gold;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 17),
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            side: BorderSide(color: color),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontFamily: kFont, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          label: Text(text),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 10),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          if (action != null)
            GestureDetector(onTap: onAction, child: Text(action!, style: TextStyle(color: C.gold, fontSize: 13))),
        ]),
      );
}

class KV extends StatelessWidget {
  final String k, v;
  final bool bold, last;
  final Color? vColor;
  const KV(this.k, this.v, {super.key, this.bold = false, this.last = false, this.vColor});

  @override
  Widget build(BuildContext context) {
    final st = TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: C.edge))),
      child: Row(children: [
        Expanded(child: Text(k, style: st)),
        Text(v, style: st.copyWith(color: vColor ?? (bold ? C.gold : C.text))),
      ]),
    );
  }
}

class ShopLogo extends StatelessWidget {
  final Shop shop;
  final double size;
  const ShopLogo(this.shop, {super.key, this.size = 46});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: shop.logoBg, shape: BoxShape.circle),
        child: Text(shop.initial,
            style: TextStyle(color: const Color(0xFFD4C4A8), fontWeight: FontWeight.w700, fontSize: size * .36)),
      );
}

class ShopTile extends StatelessWidget {
  final Shop shop;
  const ShopTile(this.shop, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: CardBox(
          onTap: () => go(context, ShopScreen(shop)),
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            ShopLogo(shop),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                  if (shop.verified) ...[const SizedBox(width: 6), Tag(tr('موثّق ✓'))],
                ]),
                const SizedBox(height: 2),
                Text(tr('{0} · {1} كم · ★ {2}', [shop.area, shop.distanceKm, Store.i.rating(shop).toStringAsFixed(1)]),
                    style: TextStyle(color: C.label, fontSize: 12)),
              ]),
            ),
            Icon(Store.i.lang == 'en' ? Icons.chevron_right : Icons.chevron_left, color: C.label),
          ]),
        ),
      );
}

class ItemCard extends StatelessWidget {
  final Item item;
  final bool showShop;
  const ItemCard(this.item, {super.key, this.showShop = false});

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final booked = st.activeBookingFor(item.id) != null;
    final fav = st.favItems.contains(item.id);
    return CardBox(
      padding: EdgeInsets.zero,
      onTap: () => go(context, ItemScreen(item)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Stack(children: [
          Container(
            height: 104,
            color: C.card2,
            alignment: Alignment.center,
            child: Image.asset(item.photo, fit: BoxFit.cover, width: double.infinity, height: 104),
          ),
          Positioned(
            top: 6,
            left: 6,
            child: GestureDetector(
              onTap: () => st.toggleFav(item.id),
              child: CircleAvatar(
                radius: 14,
                backgroundColor: C.card,
                child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 18, color: fav ? C.danger : C.label),
              ),
            ),
          ),
          if (item.isNew || booked)
            Positioned(top: 8, right: 8, child: booked ? Tag.warn(tr('محجوزة')) : Tag(tr('جديد'))),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${item.name} ${item.karat}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            Text(showShop ? tr('{0}غ · {1}', [grams(item.weight), st.shop(item.shopId).name]) : tr('{0}غ', [grams(item.weight)]),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: C.label, fontSize: 11)),
            const SizedBox(height: 3),
            Text(money(cur(st.priceOf(item))),
                style: TextStyle(color: C.gold, fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
      ]),
    );
  }
}

class ItemGrid extends StatelessWidget {
  final List<Item> items;
  final bool showShop;
  const ItemGrid(this.items, {super.key, this.showShop = false});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text(tr('لا توجد قطع هنا بعد'), style: TextStyle(color: C.label))),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220, mainAxisSpacing: 10, crossAxisSpacing: 10, mainAxisExtent: 186),
      itemBuilder: (_, k) => ItemCard(items[k], showShop: showShop),
    );
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4),
        color: C.warnBg,
        child: Text(tr('وضع تجربة · كل البيانات وهمية'),
            textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: C.warn)),
      );
}
