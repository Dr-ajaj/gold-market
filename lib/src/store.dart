import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'demo_data.dart';
import 'models.dart';
import 'prefs.dart';
import 'l10n.dart';

/// حالة التطبيق بوضع التجربة (بالذاكرة بس). لما ينربط السيرفر، هاد الملف
/// بس بيتبدّل بموصل، والشاشات بتضل متل ما هي.
class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  final shops = demoShops;
  final items = demoItems;

  AppUser? user;
  final Set<String> favItems = {};
  final Set<String> followShops = {};
  final Set<String> likedItems = {};
  final Set<String> blockedShops = {};

  /// لا يرسل العميل رسالة قبل الموافقة على شروط الاستخدام (شرط المتجرين).
  bool termsAccepted = false;

  void acceptTerms() {
    termsAccepted = true;
    notifyListeners();
  }

  void toggleBlock(String shopId) {
    blockedShops.contains(shopId) ? blockedShops.remove(shopId) : blockedShops.add(shopId);
    notifyListeners();
  }

  /// محادثات العميل مع المتاجر (تجربة، بالذاكرة فقط).
  final Map<String, List<ChatMsg>> chats = {};
  final List<Booking> bookings = [];
  final List<Review> reviews = [];
  bool notifyNewItems = true;
  bool notifyBookings = true;
  Currency currency = currencies[1];
  bool light = true;

  /// المدينة المختارة ومدى البحث عن المتاجر بالكيلومتر (بلا مدى = الكل).
  String? _city;
  double? range;
  String get city => _city ?? user?.city ?? 'الرياض';
  List<String> get cities => {if (country.cities.contains(city)) city, ...country.cities}.toList();

  /// الدولة تحدد المدن والعملة المقترحة. يبقى تغيير العملة ممكنًا بعدها.
  Country country = countries.first;
  void setCountry(Country c) {
    if (c == country) return;
    country = c;
    _city = c.cities.first;
    currency = currencies.firstWhere((x) => x.code == c.currency);
    _savePrefs();
    notifyListeners();
  }

  void setCity(String v) {
    _city = v;
    _savePrefs();
    notifyListeners();
  }

  void setRange(double? v) {
    range = v;
    notifyListeners();
  }

  /// متاجر المدينة ضمن المدى، الأقرب أولًا.
  List<Shop> get nearShops => shops.where((s) => s.city == city && (range == null || s.distanceKm <= range!)).toList()
    ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

  /// ميزانية الرئيسية (بأساس الليرة السورية)، تبقى عند تبديل المظهر.
  double? budget;

  void setCurrency(Currency c) {
    currency = c;
    _savePrefs();
    notifyListeners();
  }

  /// لغة الواجهة المختارة (ar أو en).
  String lang = 'ar';

  /// تظهر شاشة البداية حتى يضغط العميل «التالي» أول مرة.
  bool firstRun = false;

  Future<void> loadPrefs() async {
    try {
      final raw = await readPrefs();
      if (raw == null) {
        firstRun = true;
        return;
      }
      final m = jsonDecode(raw) as Map;
      lang = m['lang'] == 'en' ? 'en' : 'ar';
      currency = currencies.firstWhere((c) => c.code == m['currency'], orElse: () => currency);
      country = countries.firstWhere((c) => c.code == m['country'], orElse: () => country);
      _city = m['city'] as String?;
    } on Object {
      firstRun = true;
    }
  }

  void _savePrefs() {
    if (firstRun) return;
    unawaited(writePrefs(jsonEncode({'lang': lang, 'currency': currency.code, 'country': country.code, 'city': city})));
  }

  void setLang(String v) {
    lang = v;
    _savePrefs();
    notifyListeners();
  }

  void finishFirstRun() {
    firstRun = false;
    _savePrefs();
    notifyListeners();
  }

  void setLight(bool v) {
    light = v;
    notifyListeners();
  }

  Shop shop(String id) => shops.firstWhere((s) => s.id == id);
  List<Item> itemsOf(String shopId) => items.where((x) => x.shopId == shopId).toList();

  /// سعر القطعة الآن = الوزن × (سعر غرام عيارها بالمحل + المصنعية للغرام).
  double priceOf(Item x) {
    final g = shop(x.shopId).gram[x.karat] ?? 0;
    return (x.weight * (g + x.makingPerGram)).roundToDouble();
  }

  /// متوسط سعر الغرام بين المحلات (للرئيسية والحاسبات).
  double avgGram(int karat) {
    final v = shops.map((s) => s.gram[karat] ?? 0).where((p) => p > 0).toList();
    return v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;
  }

  Booking? activeBookingFor(String itemId) {
    for (final b in bookings) {
      if (b.item.id == itemId && b.status.active) return b;
    }
    return null;
  }

  void login(String name, String phone, String city) {
    user = AppUser(name: name, phone: phone, city: city);
    _city = null;
    notifyListeners();
  }

  void logout() {
    user = null;
    notifyListeners();
  }

  void deleteAccount() {
    user = null;
    favItems.clear();
    followShops.clear();
    likedItems.clear();
    blockedShops.clear();
    termsAccepted = false;
    chats.clear();
    bookings.clear();
    reviews.clear();
    notifyListeners();
  }

  void toggleFav(String id) {
    favItems.contains(id) ? favItems.remove(id) : favItems.add(id);
    notifyListeners();
  }

  /// عدد الإعجابات (رقم وهمي ثابت + إعجاب العميل). لاحقًا من السيرفر.
  int likes(String id) => 12 + int.parse(id.substring(1)) * 7 + (likedItems.contains(id) ? 1 : 0);

  void toggleLike(String id) {
    likedItems.contains(id) ? likedItems.remove(id) : likedItems.add(id);
    notifyListeners();
  }

  void sendMessage(String shopId, {String? text, Item? item}) {
    (chats[shopId] ??= []).add(ChatMsg(text: text, item: item));
    notifyListeners();
  }

  void toggleFollow(String id) {
    followShops.contains(id) ? followShops.remove(id) : followShops.add(id);
    notifyListeners();
  }

  void setNotify({bool? items, bool? book}) {
    if (items != null) notifyNewItems = items;
    if (book != null) notifyBookings = book;
    notifyListeners();
  }

  Booking book(Item x) {
    final s = shop(x.shopId);
    final now = DateTime.now();
    final b = Booking(
      id: 'B${1000 + bookings.length + 1}',
      item: x,
      shop: s,
      deposit: s.deposit,
      created: now,
      expires: now.add(Duration(hours: s.bookingHours)),
    );
    bookings.insert(0, b);
    notifyListeners();
    // وضع تجربة: المحل «بيقبل» الحجز لحالو بعد 4 ثواني.
    Timer(const Duration(seconds: 4), () {
      if (b.status == BookingStatus.pending) {
        b.status = BookingStatus.accepted;
        notifyListeners();
      }
    });
    return b;
  }

  void cancel(Booking b) {
    b.status = BookingStatus.cancelled;
    notifyListeners();
  }

  /// إتمام الشراء (لاحقًا يحدث عندما يمسح المتجر رمز الحجز).
  void complete(Booking b) {
    b.status = BookingStatus.done;
    notifyListeners();
  }

  Review? reviewFor(Booking b) {
    for (final r in reviews) {
      if (r.bookingId == b.id) return r;
    }
    return null;
  }

  /// أول حجز مكتمل لدى المتجر لم يُقيَّم بعد.
  Booking? reviewable(String shopId) {
    for (final b in bookings) {
      if (b.shop.id == shopId && b.status == BookingStatus.done && reviewFor(b) == null) return b;
    }
    return null;
  }

  void addReview(Booking b, int stars, String comment) {
    if (b.status != BookingStatus.done || reviewFor(b) != null) return;
    reviews.insert(0, Review(shopId: b.shop.id, bookingId: b.id, stars: stars, comment: comment));
    notifyListeners();
  }

  int ratingCount(Shop s) => s.ratingCount + reviews.where((r) => r.shopId == s.id).length;

  double rating(Shop s) {
    final mine = reviews.where((r) => r.shopId == s.id).fold<int>(0, (a, r) => a + r.stars);
    return (s.rating * s.ratingCount + mine) / ratingCount(s);
  }

  /// بيعلّم الحجوزات يلي خلص وقتها (القطعة بترجع للعرض).
  void sweepExpired() {
    final now = DateTime.now();
    var changed = false;
    for (final b in bookings) {
      if (b.status.active && now.isAfter(b.expires)) {
        b.status = BookingStatus.expired;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }
}

/// العملات المتاحة بالإعدادات. الأسعار بالأساس بالليرة السورية (بيانات التجربة)
/// وبتتحوّل عبر الدولار. أسعار الصرف هون ثابتة للتجربة بس؛ لما ينربط السيرفر
/// بتجي من القاعدة.
class Currency {
  const Currency(this.code, this._name, this._symbol, this.perUsd, this.decimals);
  final String _name, _symbol;
  String get name => tr(_name);
  String get symbol => tr(_symbol);
  final String code;
  final double perUsd;
  final int decimals;
}

/// دولة العميل: مدنها وعملتها.
class Country {
  final String code, _name, currency;
  final List<String> cities;
  String get name => tr(_name);
  const Country(this.code, this._name, this.currency, this.cities);
}

const countries = <Country>[
  Country('SA', 'السعودية', 'SAR', ['الرياض', 'جدة']),
  Country('AE', 'الإمارات', 'AED', ['دبي', 'أبوظبي', 'الشارقة']),
  Country('KW', 'الكويت', 'KWD', ['مدينة الكويت', 'حولي']),
  Country('QA', 'قطر', 'QAR', ['الدوحة', 'الريان']),
  Country('JO', 'الأردن', 'JOD', ['عمّان', 'إربد', 'الزرقاء']),
];

const currencies = <Currency>[
  Currency('SYP', 'الليرة السورية', 'ل.س', 13000, 0),
  Currency('SAR', 'الريال السعودي', 'ر.س', 3.75, 2),
  Currency('KWD', 'الدينار الكويتي', 'د.ك', 0.307, 3),
  Currency('QAR', 'الريال القطري', 'ر.ق', 3.64, 2),
  Currency('AED', 'الدرهم الإماراتي', 'د.إ', 3.6725, 2),
  Currency('JOD', 'الدينار الأردني', 'د.أ', 0.709, 3),
];

/// رمز العملة المختارة.
String get kCurrency => Store.i.currency.symbol;

/// بيحوّل مبلغ من الليرة السورية (أساس بيانات التجربة) للعملة المختارة.
double cur(num syp) {
  final c = Store.i.currency;
  return c.code == 'SYP' ? syp.toDouble() : syp / currencies.first.perUsd * c.perUsd;
}

/// رقم بدون فواصل (لتعبئة خانات الإدخال).
String moneyRaw(num v) => Store.i.currency.decimals == 0 ? v.round().toString() : v.toStringAsFixed(2);

String money(num v, {int? decimals}) {
  final d = decimals ?? Store.i.currency.decimals;
  if (d > 0 && v.abs() < 100000) {
    final f = v.abs().toStringAsFixed(d).split('.');
    return '${v < 0 ? '-' : ''}${_group(f[0])}.${f[1]}';
  }
  return (v < 0 ? '-' : '') + _group(v.round().abs().toString());
}

String _group(String s) {
  final b = StringBuffer();
  for (var k = 0; k < s.length; k++) {
    if (k > 0 && (s.length - k) % 3 == 0) b.write(',');
    b.write(s[k]);
  }
  return b.toString();
}

String grams(double g) => g == g.roundToDouble() ? g.toStringAsFixed(0) : g.toStringAsFixed(1);

/// التبويب المفتوح بالشريط السفلي (بيتغير من أي شاشة، مثلاً بعد الحجز).
final tabIndex = ValueNotifier<int>(0);
