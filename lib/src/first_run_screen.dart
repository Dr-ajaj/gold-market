import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';

const _beige = Color(0xFFEADFCD);
const _ink = Color(0xFF25060F);
const _soft = Color(0xFF6D565D);
const _photo = AssetImage('assets/brand/first_run.jpg');

/// نصوص هذه الشاشة بالإنجليزية. باقي التطبيق لم يُترجم بعد.
const _en = {
  'أهلًا بك': 'Welcome',
  'العملة': 'Currency',
  'المدينة': 'City',
  'التالي': 'Next',
  'الريال السعودي': 'Saudi riyal',
  'الليرة السورية': 'Syrian pound',
  'الدينار الكويتي': 'Kuwaiti dinar',
  'الريال القطري': 'Qatari riyal',
  'الدرهم الإماراتي': 'UAE dirham',
  'الدينار الأردني': 'Jordanian dinar',
  'الرياض': 'Riyadh',
  'جدة': 'Jeddah',
};

/// تظهر أول مرة فقط: اللغة والعملة والمدينة.
class FirstRunScreen extends StatelessWidget {
  const FirstRunScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) {
          final st = Store.i;
          final en = st.lang == 'en';
          String t(String ar) => en ? _en[ar] ?? ar : ar;
          String money(c) => '${t(c.name)} (${en ? c.code : c.symbol})';
          return Scaffold(
            backgroundColor: _beige,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Directionality(
                  textDirection: en ? TextDirection.ltr : TextDirection.rtl,
                  child: Stack(fit: StackFit.expand, children: [
                    const _Backdrop(),
                    SafeArea(
                      child: LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: box.maxHeight),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(34, 120, 34, 24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(t('أهلًا بك'),
                                      style: const TextStyle(
                                          fontSize: 24, fontWeight: FontWeight.w700, color: _ink)),
                                  const _Label('اللغة  ·  Language'),
                                  Row(textDirection: TextDirection.rtl, children: [
                                    Expanded(child: _Lang('العربية', !en, () => st.setLang('ar'))),
                                    const SizedBox(width: 10),
                                    Expanded(child: _Lang('English', en, () => st.setLang('en'))),
                                  ]),
                                  _Label(t('العملة')),
                                  _Field(
                                    money(st.currency),
                                    en ? '›' : '‹',
                                    () => _pick(context, [
                                      for (final c in currencies)
                                        (money(c), c == st.currency, () => st.setCurrency(c)),
                                    ]),
                                  ),
                                  _Label(t('المدينة')),
                                  _Field(
                                    t(st.city),
                                    en ? '›' : '‹',
                                    () => _pick(context, [
                                      for (final c in st.cities) (t(c), c == st.city, () => st.setCity(c)),
                                    ]),
                                  ),
                                  const SizedBox(height: 26),
                                  FilledButton(
                                    onPressed: st.finishFirstRun,
                                    style: FilledButton.styleFrom(
                                        backgroundColor: C.brand,
                                        foregroundColor: C.onBrand,
                                        minimumSize: const Size.fromHeight(44),
                                        shape: const StadiumBorder()),
                                    child: Text(t('التالي'),
                                        style: const TextStyle(
                                            fontFamily: kFont, fontSize: 17, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          );
        },
      );
}

void _pick(BuildContext context, List<(String, bool, VoidCallback)> options) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final (label, on, tap) in options)
            ListTile(
              title: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19)),
              selected: on,
              onTap: () {
                tap();
                Navigator.pop(sheet);
              },
            ),
        ]),
      ),
    );

/// صورة واحدة تتغبّش بالتدريج ثم تذوب في البيج.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final top = -box.maxWidth * 80 / 390;
        Widget photo() => Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned(
                  top: top,
                  left: 0,
                  width: box.maxWidth,
                  height: box.maxWidth * 1.5,
                  child: const Image(image: _photo, fit: BoxFit.cover)),
            ]);
        Widget blurred(double sigma, double from, double to) => ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [Colors.transparent, Colors.black],
                stops: [from, to],
              ).createShader(r),
              child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp),
                  child: photo()),
            );
        return Stack(fit: StackFit.expand, children: [
          photo(),
          blurred(4, .36, .46),
          blurred(14, .42, .56),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00EADFCD), Color(0xD1EADFCD), _beige],
                stops: [.34, .46, .56],
              ),
            ),
          ),
        ]);
      });
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: Text(text, style: const TextStyle(fontSize: 14, color: _soft)),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child, required this.onTap, this.on = false});
  final Widget child;
  final VoidCallback onTap;
  final bool on;
  @override
  Widget build(BuildContext context) => Material(
        color: on ? C.brand : const Color(0x8CFFFFFF),
        shape: StadiumBorder(side: BorderSide(color: on ? C.brand : const Color(0x384B0C1D), width: 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(height: 40, child: child),
        ),
      );
}

class _Lang extends StatelessWidget {
  const _Lang(this.text, this.on, this.onTap);
  final String text;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Pill(
        on: on,
        onTap: onTap,
        child: Center(
          child: Text(text,
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: on ? C.onBrand : _ink)),
        ),
      );
}

class _Field extends StatelessWidget {
  const _Field(this.value, this.action, this.onTap);
  final String value, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _Pill(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: _ink)),
            ),
            Text(action, style: const TextStyle(fontSize: 17, color: Color(0xFF8A3A50))),
          ]),
        ),
      );
}
