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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.loadPrefs();
  runApp(const GoldMarketApp());
}

class GoldMarketApp extends StatelessWidget {
  const GoldMarketApp({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.i,
        builder: (context, _) {
          C.light = Store.i.light;
          return MaterialApp(
            key: ValueKey(C.light),
            title: 'Gold Market',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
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

  static const _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'الرئيسية'),
    (Icons.storefront_outlined, Icons.storefront, 'المتاجر'),
    (Icons.favorite_border, Icons.favorite, 'المفضلة'),
    (Icons.lock_clock_outlined, Icons.lock_clock, 'حجوزاتي'),
    (Icons.person_outline, Icons.person, 'حسابي'),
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
                  height: 62,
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
                              child: Icon(i == k ? _tabs[k].$2 : _tabs[k].$1, color: i == k ? C.onBrand : C.onBrandSoft),
                            ),
                            const SizedBox(height: 2),
                            Text(_tabs[k].$3,
                                style: TextStyle(
                                    fontSize: 11,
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
