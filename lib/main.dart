import 'package:material_ui/material_ui.dart';

import 'src/account_screen.dart';
import 'src/models.dart';
import 'src/bookings_screen.dart';
import 'src/favorites_screen.dart';
import 'src/first_run_screen.dart';
import 'src/home_screen.dart';
import 'src/lock/lock_ui.dart';
import 'src/shine_logo.dart';
import 'src/shops_screen.dart';
import 'src/store.dart';
import 'src/theme.dart';
import 'src/top_bar.dart';
import 'src/widgets.dart';
import 'src/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.loadPrefs();
  runApp(const AurelianApp());
}

class AurelianApp extends StatelessWidget {
  const AurelianApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) {
          C.light = Store.i.light;
          return MaterialApp(
            key: ValueKey('${C.light}${Store.i.lang}'),
            title: 'Aurelian',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: Locale(Store.i.lang),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Lock sits above the navigator so pushed screens are covered too.
        builder: (context, child) => LockGate(child: child ?? const SizedBox()),
        home: SplashGate(child: Store.i.firstRun ? const FirstRunScreen() : const Shell()),
          );
        },
      );
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  static List<(IconData, IconData, String)> get _tabs => [
    (Icons.home_outlined, Icons.home_rounded, tr('الرئيسية')),
    (Icons.storefront_outlined, Icons.storefront, tr('المتاجر')),
    (Icons.favorite_border, Icons.favorite, tr('المفضلة')),
    (Icons.lock_clock_outlined, Icons.lock_clock, tr('حجوزاتي')),
    (Icons.person_outline, Icons.person, tr('حسابي')),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Store.i, tabIndex]),
        builder: (context, _) {
          final i = tabIndex.value;
          final body = switch (i) {
            0 => const HomeScreen(),
            1 => const ShopsScreen(),
            2 => const FavoritesScreen(),
            3 => const BookingsScreen(),
            _ => const AccountScreen(),
          };
          final active = Store.i.bookings.where((b) => b.status.active).length;
          final wide = MediaQuery.sizeOf(context).width >= kWide;
          return Scaffold(
            body: SafeArea(
                child: Column(children: [
              const DemoBanner(),
              if (wide) TopNav(tabs: [for (final t in _tabs) t.$3], current: i, bookings: active),
              Expanded(child: body),
            ])),
            bottomNavigationBar: wide ? null : Container(
              color: C.brand,
              child: SafeArea(
                child: SizedBox(
                  height: 52,
                  child: Row(children: [
                    for (var k = 0; k < _tabs.length; k++)
                      Expanded(
                        child: InkWell(
                          onTap: () => tabIndex.value = k,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Badge(
                              isLabelVisible: k == 3 && active > 0,
                              label: Text('$active'),
                              backgroundColor: C.thumbRing,
                              textColor: C.brand,
                              child: Icon(i == k ? _tabs[k].$2 : _tabs[k].$1, size: 21, color: i == k ? C.onBrand : C.onBrandSoft),
                            ),
                            const SizedBox(height: 2),
                            Text(_tabs[k].$3,
                                style: TextStyle(
                                    fontSize: 10.5,
                                    color: i == k ? C.onBrand : C.onBrandSoft,
                                    fontWeight: i == k ? FontWeight.w700 : FontWeight.w400)),
                          ]),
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
