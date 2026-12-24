import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'item_screen.dart';
import 'location_sheet.dart';
import 'models.dart';
import 'search_screen.dart';
import 'shop_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'top_bar.dart';
import 'widgets.dart';
import 'l10n.dart';

/// عدد القطع بصيغته العربية.
String piecesLabel(int n) => switch (n) {
      0 => tr('لا توجد قطع بهذا المبلغ'),
      1 => tr('قطعة واحدة'),
      2 => tr('قطعتان'),
      _ when n % 100 >= 3 && n % 100 <= 10 => tr('{0} قطع', [n]),
      _ => tr('{0} قطعة', [n]),
    };

String _price(num syp) => '${money(cur(syp), decimals: 0)} $kCurrency';

/// الرئيسية: «كم ميزانيتك؟» ثم القطع التي تناسب المبلغ.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final wide = MediaQuery.sizeOf(context).width >= kWide;
    final prices = st.items.map(st.priceOf);
    final low = prices.reduce(min), high = prices.reduce(max);
    final budget = (st.budget ?? low + (high - low) * .25).clamp(low, high).toDouble();
    final fit = st.items.where((x) => st.priceOf(x) <= budget).toList()
      ..sort((a, b) => st.priceOf(b).compareTo(st.priceOf(a)));
    final fresh = st.items.where((x) => x.isNew).toList();
    final side = wide ? 48.0 : 20.0;

    final title = Text(tr('كم ميزانيتك؟'),
        style: TextStyle(
            color: wide ? C.onBrand : C.onBrandSoft,
            fontSize: wide ? 44 : 17,
            fontWeight: wide ? FontWeight.w800 : FontWeight.w400,
            height: 1.1));
    final amount = Text.rich(
      TextSpan(text: money(cur(budget), decimals: 0), children: [
        TextSpan(text: ' $kCurrency', style: TextStyle(fontSize: wide ? 26 : 16, fontWeight: FontWeight.w700)),
      ]),
      style: TextStyle(color: C.onBrand, fontSize: wide ? 64 : 34, fontWeight: FontWeight.w800, height: 1.15),
    );
    final slider = Column(children: [
      SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 4,
          padding: const EdgeInsets.symmetric(vertical: 6),
          activeTrackColor: C.thumbRing,
          inactiveTrackColor: C.track,
          thumbColor: Colors.white,
          overlayColor: C.thumbRing.withValues(alpha: .25),
          thumbShape: const _RingThumb(),
        ),
        child: Slider(
          value: budget,
          min: low,
          max: high,
          semanticFormatterCallback: _price,
          onChanged: (v) => setState(() => st.budget = v),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: C.onBrandSoft, fontSize: 13),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(money(cur(low), decimals: 0)),
            Text(piecesLabel(fit.length)),
            Text(money(cur(high), decimals: 0)),
          ]),
        ),
      ),
    ]);

    return ListView(padding: EdgeInsets.zero, children: [
      _Header(
        padding: EdgeInsets.fromLTRB(side, 4, side, 26),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                title,
                const SizedBox(width: 40),
                FittedBox(child: amount),
                const SizedBox(width: 40),
                Expanded(child: slider),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [HeaderBrand(size: 34), HeaderActions()]),
                const SizedBox(height: 2),
                title,
                FittedBox(child: amount),
                slider,
              ]),
      ),
      if (fit.isNotEmpty) _Mosaic(fit, wide: wide),
      _Rates(side: side),
      _heading(tr('لأي مناسبة؟'), side),
      _Occasions(wide: wide),
      _heading(tr('قطع وصلت اليوم'), side),
      Padding(
        padding: EdgeInsets.fromLTRB(side, 0, side, 28),
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: wide ? 4 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: wide ? .86 : .68,
          children: [for (final x in fresh) _FreshPiece(x)],
        ),
      ),
      _NearShops(wide: wide),
    ]);
  }

  Widget _heading(String t, double side) => Padding(
        padding: EdgeInsets.fromLTRB(side, 26, side, 12),
        child: Text(t, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      );
}

/// صورة تملأ مكانها وتقبل اللمس.
class _Photo extends StatelessWidget {
  final String asset;
  final VoidCallback onTap;
  final Widget? child;
  final AlignmentGeometry at;
  const _Photo(this.asset, {required this.onTap, this.child, this.at = AlignmentDirectional.bottomStart});

  @override
  Widget build(BuildContext context) => Material(
        child: Ink.image(
          image: AssetImage(asset),
          fit: BoxFit.cover,
          child: InkWell(onTap: onTap, child: Align(alignment: at, child: child)),
        ),
      );
}

/// قطعة أولى كبيرة ثم البقية بجانبها أو تحتها.
class _Mosaic extends StatelessWidget {
  final List<Item> items;
  final bool wide;
  const _Mosaic(this.items, {required this.wide});

  static const _gap = 3.0;

  Widget _tile(BuildContext context, Item x, {bool big = false}) => _Photo(
        x.photo,
        onTap: () => go(context, ItemScreen(x)),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 16, 4),
          decoration: BoxDecoration(
            color: C.bg,
            borderRadius: const BorderRadiusDirectional.only(topEnd: Radius.circular(14)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Store.i.activeBookingFor(x.id) == null ? x.name : tr('{0} · محجوزة', [x.name]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: big ? 22 : 17, height: 1.2)),
            Text(_price(Store.i.priceOf(x)), style: TextStyle(fontSize: big ? 20 : 16, height: 1.2)),
          ]),
        ),
      );

  Widget _pair(BuildContext context, List<Item> two) => Row(children: [
        Expanded(child: _tile(context, two.first)),
        if (two.length > 1) ...[const SizedBox(width: _gap), Expanded(child: _tile(context, two[1]))],
      ]);

  @override
  Widget build(BuildContext context) {
    final rest = items.skip(1).take(wide ? 4 : 6).toList();
    final pairs = [for (var k = 0; k < rest.length; k += 2) rest.sublist(k, min(k + 2, rest.length))];
    final first = _tile(context, items.first, big: true);
    if (!wide) {
      return Column(children: [
        SizedBox(height: 270, child: first),
        for (final p in pairs) ...[const SizedBox(height: _gap), SizedBox(height: 200, child: _pair(context, p))],
      ]);
    }
    return SizedBox(
      height: 520,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: first),
        if (pairs.isNotEmpty) ...[
          const SizedBox(width: _gap),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var k = 0; k < pairs.length; k++) ...[
                if (k > 0) const SizedBox(height: _gap),
                Expanded(child: _pair(context, pairs[k])),
              ],
            ]),
          ),
        ],
      ]),
    );
  }
}

/// المتاجر الأقرب: آخر قسم بالرئيسية.
class _NearShops extends StatelessWidget {
  final bool wide;
  const _NearShops({required this.wide});

  Widget _shop(BuildContext context, Shop s) => Material(
        color: C.card,
        child: InkWell(
          onTap: () => go(context, ShopScreen(s)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 20, vertical: 14),
            child: Row(children: [
              ShopLogo(s, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  Text('${s.area} · ★ ${Store.i.rating(s).toStringAsFixed(1)}',
                      style: TextStyle(color: C.label, fontSize: 15)),
                ]),
              ),
              Text(tr('{0} كم', [s.distanceKm]), style: TextStyle(color: C.gold, fontSize: 20, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    final near = st.nearShops.take(wide ? 4 : 3).toList();
    final side = wide ? 48.0 : 20.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(side, 30, side, 12),
        child: Row(children: [
          Expanded(
              child: Text(tr('المتاجر الأقرب إليك'), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))),
          OutlinedButton(
            style: OutlinedButton.styleFrom(shape: const StadiumBorder(), foregroundColor: C.gold),
            onPressed: () => pickLocation(context),
            child: Text(rangeLabel(st.range), style: const TextStyle(fontFamily: kFont, fontSize: 16)),
          ),
        ]),
      ),
      if (near.isEmpty)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side, vertical: 12),
          child: Text(tr('لا توجد متاجر ضمن هذا المدى. وسّع المدى أو غيّر المدينة.'),
              style: TextStyle(color: C.label, fontSize: 17)),
        )
      else
        for (var i = 0; i < near.length; i += wide ? 2 : 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: wide
                ? Row(children: [
                    Expanded(child: _shop(context, near[i])),
                    const SizedBox(width: 3),
                    Expanded(child: i + 1 < near.length ? _shop(context, near[i + 1]) : const SizedBox()),
                  ])
                : _shop(context, near[i]),
          ),
      const SizedBox(height: 24),
    ]);
  }
}

/// رأس الرئيسية: صورة ذهب مغبّشة تذوب في الخمري، وحافة سفلية مموّجة بطبقة أغمق.
class _Header extends StatelessWidget {
  final EdgeInsets padding;
  final Widget child;
  const _Header({required this.padding, required this.child});

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: ClipPath(clipper: const _Wave(0), child: ColoredBox(color: _deep))),
        ClipPath(
          clipper: const _Wave(9),
          child: Stack(children: [
            Positioned.fill(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14, tileMode: TileMode.clamp),
                child: Image.asset('assets/demo/i1.jpg', fit: BoxFit.cover),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [C.brand.withValues(alpha: .58), C.brand.withValues(alpha: .9), C.brand],
                    stops: const [0, .55, 1],
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ]),
        ),
      ]);

  static const _deep = Color(0xFF23040C);
}

/// حافة سفلية على شكل موجة هادئة، مرفوعة [lift] عن أسفل العنصر.
class _Wave extends CustomClipper<Path> {
  final double lift;
  const _Wave(this.lift);

  @override
  Path getClip(Size size) {
    final w = size.width, b = size.height - lift;
    return Path()
      ..lineTo(0, b - 14)
      ..cubicTo(w * .28, b + 6, w * .46, b - 2, w * .64, b - 10)
      ..cubicTo(w * .80, b - 17, w * .92, b - 14, w, b - 4)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(_Wave old) => old.lift != lift;
}

/// متوسط سعر الغرام لدى المتاجر.
class _Rates extends StatelessWidget {
  final double side;
  const _Rates({required this.side});

  @override
  Widget build(BuildContext context) => Container(
        color: C.card,
        padding: EdgeInsets.symmetric(horizontal: side, vertical: 12),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            for (final k in [21, 18, 24])
              Text.rich(TextSpan(text: tr('غرام {0}  ', [k]), children: [
                TextSpan(text: _price(Store.i.avgGram(k)), style: const TextStyle(fontWeight: FontWeight.w800)),
              ])),
          ],
        ),
      );
}

class _Occasions extends StatelessWidget {
  final bool wide;
  const _Occasions({required this.wide});

  Widget _tile(BuildContext context, String label, String asset, Category c) => _Photo(
        asset,
        at: AlignmentDirectional.bottomStart,
        onTap: () => go(context, SearchScreen(category: c)),
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(99)),
          child: Text(label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final wedding = _tile(context, tr('زواج'), 'assets/demo/i14.jpg', Category.sets);
    final gift = _tile(context, tr('هدية'), 'assets/demo/i8.jpg', Category.earrings);
    final saving = _tile(context, tr('ادخار'), 'assets/demo/i5.jpg', Category.coins);
    return SizedBox(
      height: wide ? 380 : 340,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(flex: 4, child: wedding),
        const SizedBox(width: 3),
        if (wide) ...[
          Expanded(flex: 3, child: gift),
          const SizedBox(width: 3),
          Expanded(flex: 4, child: saving),
        ] else
          Expanded(
            flex: 3,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: gift),
              const SizedBox(height: 3),
              Expanded(child: saving),
            ]),
          ),
      ]),
    );
  }
}

class _FreshPiece extends StatelessWidget {
  final Item item;
  const _FreshPiece(this.item);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.expand(child: _Photo(item.photo, onTap: () => go(context, ItemScreen(item)))),
          ),
        ),
        const SizedBox(height: 8),
        Text(item.name,
            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        Text(tr('عيار {0}، {1} غ', [item.karat, grams(item.weight)]), style: TextStyle(color: C.label, fontSize: 15)),
        Text(_price(Store.i.priceOf(item)), style: const TextStyle(fontSize: 16)),
      ]);
}

/// مقبض المنزلق كما في المعاينة: دائرة بيضاء بحلقة وردية.
class _RingThumb extends SliderComponentShape {
  const _RingThumb();
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size.square(20);
  @override
  void paint(PaintingContext context, Offset center,
      {required Animation<double> activationAnimation,
      required Animation<double> enableAnimation,
      required bool isDiscrete,
      required TextPainter labelPainter,
      required RenderBox parentBox,
      required SliderThemeData sliderTheme,
      required TextDirection textDirection,
      required double value,
      required double textScaleFactor,
      required Size sizeWithOverflow}) {
    context.canvas.drawCircle(center, 10, Paint()..color = C.thumbRing);
    context.canvas.drawCircle(center, 5, Paint()..color = Colors.white);
  }
}
