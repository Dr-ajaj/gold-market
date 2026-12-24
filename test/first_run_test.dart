import 'package:flutter_test/flutter_test.dart';
import 'package:gold_market/src/first_run_screen.dart';
import 'package:gold_market/src/store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('شاشة البداية: الافتراضي ريال والرياض، و«التالي» ينهيها', (t) async {
    final st = Store.i..firstRun = true;
    t.view.physicalSize = const Size(390, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: FirstRunScreen()));
    expect(st.currency.code, 'SAR');
    expect(st.city, 'الرياض');
    await t.tap(find.text('السعودية'));
    await t.pumpAndSettle();
    await t.tap(find.text('الإمارات'));
    await t.pumpAndSettle();
    expect(st.city, 'دبي');
    expect(st.currency.code, 'AED');
    st.setCountry(countries.first);
    expect(st.currency.code, 'SAR');
    await t.tap(find.text('English'));
    await t.pump();
    expect(find.text('Riyadh'), findsOneWidget);
    await t.ensureVisible(find.text('Next'));
    await t.tap(find.text('Next'));
    expect(st.firstRun, false);
  });
}
