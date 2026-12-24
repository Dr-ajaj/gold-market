import 'package:material_ui/material_ui.dart';

import 'search_screen.dart';
import 'shine_logo.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';
import 'l10n.dart';

/// العرض الذي تبدأ عنده واجهة الكمبيوتر.
const kWide = 900.0;

/// المدينة وأزرار القمر والبحث والإشعارات (على خلفية خمرية).
class HeaderActions extends StatelessWidget {
  const HeaderActions({super.key});

  @override
  Widget build(BuildContext context) {
    final st = Store.i;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(
        tooltip: st.light ? tr('المظهر الغامق') : tr('المظهر الفاتح'),
        onPressed: () => st.setLight(!st.light),
        color: C.onBrand,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        icon: Icon(st.light ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
      ),
      IconButton(
        tooltip: tr('بحث'),
        onPressed: () => go(context, const SearchScreen()),
        color: C.onBrand,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.search),
      ),
      IconButton(
        tooltip: tr('الإشعارات'),
        onPressed: () => toast(context, tr('لا توجد إشعارات جديدة')),
        color: C.onBrand,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.notifications_none_rounded),
      ),
    ]);
  }
}

/// شعار التطبيق واسم المدينة.
class HeaderBrand extends StatelessWidget {
  final bool city;
  final double size;
  const HeaderBrand({super.key, this.city = true, this.size = 42});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        ShineLogo(size: size, bare: true),
        if (city) ...[const SizedBox(width: 12), const HeaderCity()],
      ]);
}

class HeaderCity extends StatelessWidget {
  const HeaderCity({super.key});

  @override
  Widget build(BuildContext context) =>
      Text(tr(Store.i.city), style: const TextStyle(color: C.onBrandSoft, fontSize: 17));
}

/// شريط التنقل العلوي على الشاشات العريضة.
class TopNav extends StatelessWidget {
  final List<String> tabs;
  final int current, bookings;
  const TopNav({super.key, required this.tabs, required this.current, required this.bookings});

  @override
  Widget build(BuildContext context) => Material(
        color: C.brand,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 12),
          child: Row(children: [
            const HeaderBrand(city: false, size: 50),
            const SizedBox(width: 32),
            Expanded(
              child: Wrap(spacing: 8, children: [
                for (var k = 0; k < tabs.length; k++)
                  TextButton(
                    onPressed: () => tabIndex.value = k,
                    child: Text(
                      k == 3 && bookings > 0 ? '${tabs[k]} ($bookings)' : tabs[k],
                      style: TextStyle(
                        fontFamily: kFont,
                        fontSize: 19,
                        color: k == current ? C.onBrand : C.onBrandSoft,
                        fontWeight: k == current ? FontWeight.w800 : FontWeight.w400,
                      ),
                    ),
                  ),
              ]),
            ),
            const HeaderCity(),
            const SizedBox(width: 20),
            const HeaderActions(),
          ]),
        ),
      );
}
