import 'package:material_ui/material_ui.dart';

import 'src/account_screen.dart';
import 'src/models.dart';
import 'src/glass_nav.dart';
import 'src/favorites_screen.dart';
import 'src/first_run_screen.dart';
import 'src/lamahat_screen.dart';
import 'src/home_screen.dart';
import 'src/lock/lock_ui.dart';
import 'src/shine_logo.dart';
import 'src/shops_screen.dart';
import 'src/store.dart';
import 'src/theme.dart';
import 'src/theme_curtain.dart';
import 'src/top_bar.dart';
import 'src/widgets.dart';
import 'src/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.loadPrefs();
  runApp(const ThemeCurtain(child: AurelianApp()));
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
    (Icons.smart_display_outlined, Icons.smart_display, tr('ريلز')),
    (Icons.favorite_border, Icons.favorite, tr('المفضلة')),
    (Icons.person_outline, Icons.person, tr('حسابي')),
  ];

  Widget _nav(int i, int active) =>
      GlassNav(names: [for (final t in _tabs) t.$3], i: i, badge: active, onTap: (k) => tabIndex.value = k);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Store.i, tabIndex]),
        builder: (context, _) {
          final i = tabIndex.value;
          final body = switch (i) {
            0 => const HomeScreen(),
            1 => const ShopsScreen(),
            2 => const LamahatScreen(),
            3 => const FavoritesScreen(),
            _ => const AccountScreen(),
          };
          final active = Store.i.bookings.where((b) => b.status.active).length;
          final wide = MediaQuery.sizeOf(context).width >= kWide;
          return Scaffold(
            body: SafeArea(
                bottom: false,
                child: Column(children: [
              const DemoBanner(),
              if (wide) TopNav(tabs: [for (final t in _tabs) t.$3], current: i, bookings: active),
              Expanded(child: MediaQuery.removePadding(context: context, removeBottom: true, child: body)),
            ])),
            extendBody: true,
            bottomNavigationBar: wide ? null : _nav(i, active),
          );
        },
      );
}
