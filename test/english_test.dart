import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gold_market/src/account_screen.dart';
import 'package:gold_market/src/bookings_screen.dart';
import 'package:gold_market/src/favorites_screen.dart';
import 'package:gold_market/src/home_screen.dart';
import 'package:gold_market/src/chat_screen.dart';
import 'package:gold_market/src/item_screen.dart';
import 'package:gold_market/src/lamahat_screen.dart';
import 'package:gold_market/src/reviews_screen.dart';
import 'package:gold_market/src/search_screen.dart';
import 'package:gold_market/src/shop_screen.dart';
import 'package:gold_market/src/shops_screen.dart';
import 'package:gold_market/src/store.dart';
import 'package:gold_market/src/theme.dart';
import 'package:gold_market/src/tools_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('Zain');
    for (final w in ['Regular', 'Bold', 'ExtraBold']) {
      final bytes = File('assets/fonts/Zain-$w.ttf').readAsBytesSync();
      font.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await font.load();
  });
  testWidgets('بالإنجليزي: لا يبقى نص عربي بالشاشات', (t) async {
    final st = Store.i..lang = 'en';
    st.login('Sam', '0500000000', 'الرياض');
    final item = st.items.first;
    final b = st.book(item);
    await t.pump(const Duration(seconds: 5));
    st.toggleFav(item.id);
    st.sendMessage(b.shop.id, item: item);
    t.view.physicalSize = const Size(390, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final arabic = RegExp(r'[؀-ۿ]');
    final found = <String>{};
    for (final (name, screen) in <(String, Widget)>[
      ('home', const HomeScreen()),
      ('shops', const ShopsScreen()),
      ('fav', const FavoritesScreen()),
      ('book', const BookingsScreen()),
      ('account', const AccountScreen()),
      ('item', ItemScreen(item)),
      ('shop', ShopScreen(b.shop)),
      ('reviews', ReviewsScreen(b.shop)),
      ('search', const SearchScreen()),
      ('zakat', const ZakatScreen()),
      ('calc', const PieceCalcScreen()),
      ('karat', const KaratScreen()),
      ('support', const SupportScreen()),
      ('lamahat', const LamahatScreen()),
      ('chat', ChatScreen(b.shop, item: item)),
      ('chats', const ChatsScreen()),
    ]) {
      await t.pumpWidget(MaterialApp(theme: buildTheme(), home: Scaffold(body: screen)));
      await t.pump(const Duration(milliseconds: 100));
      for (final r in t.widgetList<RichText>(find.byType(RichText))) {
        final s = r.text.toPlainText();
        if (arabic.hasMatch(s) && s != 'العربية') found.add('$name: $s');
      }
      await t.pumpWidget(const SizedBox());
    }
    expect(found, isEmpty);
  });
}
