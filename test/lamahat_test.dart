import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gold_market/main.dart';
import 'package:gold_market/src/chat_screen.dart';
import 'package:gold_market/src/item_screen.dart';
import 'package:gold_market/src/shop_screen.dart';
import 'package:gold_market/src/store.dart';
import 'package:gold_market/src/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Zain');
    for (final w in ['Regular', 'Bold', 'ExtraBold']) {
      font.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Zain-$w.ttf').readAsBytesSync())));
    }
    await font.load();
  });
  testWidgets('ريلز: إيقاف، إعجاب، حفظ، اسأل، وفتح المتجر والقطعة', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final st = Store.i;
    final item = st.items.first;
    tabIndex.value = 2;
    await t.pumpWidget(MaterialApp(theme: buildTheme(), home: const Shell()));
    await t.pump();

    await t.tapAt(const Offset(195, 250));
    await t.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await t.tapAt(const Offset(195, 250));
    await t.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);

    final before = st.likes(item.id);
    await t.tap(find.byTooltip('إعجاب'));
    await t.tap(find.byTooltip('حفظ'));
    await t.pump();
    expect(st.likes(item.id), before + 1);
    expect(st.favItems, contains(item.id));

    Future<void> opens(Finder f, Type screen) async {
      await t.tap(f);
      await t.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      t.state<NavigatorState>(find.byType(Navigator)).pop();
      await t.pumpAndSettle();
    }

    await opens(find.byTooltip('اسأل المتجر'), ChatScreen);
    await opens(find.text(item.name), ItemScreen);
    await opens(find.textContaining(st.shop(item.shopId).name), ShopScreen);

    // لا رسالة قبل قبول الشروط.
    await t.tap(find.byTooltip('اسأل المتجر'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('إرسال'));
    await t.pumpAndSettle();
    expect(st.chats, isEmpty);
    await t.tap(find.text('أوافق'));
    await t.pumpAndSettle();
    expect(st.chats[item.shopId], hasLength(1));
    t.state<NavigatorState>(find.byType(Navigator)).pop();
    await t.pumpAndSettle();

    // التبليغ ثم الحظر يخفي قطع المتجر.
    await t.tap(find.byTooltip('المزيد'));
    await t.pumpAndSettle();
    await t.tap(find.text('حظر المتجر'));
    await t.pumpAndSettle();
    expect(st.blockedShops, contains(item.shopId));
    expect(find.text(item.name), findsNothing);
  });
}
