import 'package:material_ui/material_ui.dart';

enum Category { rings, bracelets, chains, earrings, sets, coins, kids }

extension CategoryX on Category {
  String get label => const {
        Category.rings: 'خواتم',
        Category.bracelets: 'أساور',
        Category.chains: 'سلاسل',
        Category.earrings: 'حلق',
        Category.sets: 'أطقم',
        Category.coins: 'ليرات وسبائك',
        Category.kids: 'أطفال',
      }[this]!;

  IconData get icon => const {
        Category.rings: Icons.diamond_outlined,
        Category.bracelets: Icons.circle_outlined,
        Category.chains: Icons.link_rounded,
        Category.earrings: Icons.auto_awesome_outlined,
        Category.sets: Icons.workspace_premium_outlined,
        Category.coins: Icons.monetization_on_outlined,
        Category.kids: Icons.child_care_outlined,
      }[this]!;
}

class Shop {
  final String id, name, initial, city, area, hours, phone;
  final double distanceKm, rating;
  final int ratingCount;
  final bool verified;
  final Color logoBg;

  /// سعر غرام المحل لكل عيار (بيجي من تطبيق المحل نفسه لما ينربط).
  final Map<int, double> gram;
  final int bookingHours;
  final double deposit;
  final String depositPolicy;
  final bool acceptsBooking;

  const Shop({
    required this.id,
    required this.name,
    required this.initial,
    required this.city,
    required this.area,
    required this.hours,
    required this.phone,
    required this.distanceKm,
    required this.rating,
    required this.ratingCount,
    required this.verified,
    required this.logoBg,
    required this.gram,
    required this.bookingHours,
    required this.deposit,
    required this.depositPolicy,
    this.acceptsBooking = true,
  });
}

class Item {
  final String id, shopId, name, code;
  final Category category;
  final int karat;
  final double weight, makingPerGram;
  final bool isNew, featured;

  const Item({
    required this.id,
    required this.shopId,
    required this.name,
    required this.code,
    required this.category,
    required this.karat,
    required this.weight,
    required this.makingPerGram,
    this.isNew = false,
    this.featured = false,
  });
}

enum BookingStatus { pending, accepted, rejected, expired, cancelled, done }

extension BookingStatusX on BookingStatus {
  String get label => const {
        BookingStatus.pending: 'بانتظار المحل',
        BookingStatus.accepted: 'مقبول من المحل ✓',
        BookingStatus.rejected: 'رفضو المحل',
        BookingStatus.expired: 'انتهى الوقت',
        BookingStatus.cancelled: 'ملغى',
        BookingStatus.done: 'تم الشراء',
      }[this]!;

  bool get active => this == BookingStatus.pending || this == BookingStatus.accepted;
}

class Booking {
  final String id;
  final Item item;
  final Shop shop;
  final double lockedPrice, deposit;
  final DateTime created, expires;
  BookingStatus status;

  Booking({
    required this.id,
    required this.item,
    required this.shop,
    required this.lockedPrice,
    required this.deposit,
    required this.created,
    required this.expires,
    this.status = BookingStatus.pending,
  });
}

class AppUser {
  String name, phone, city;
  AppUser({required this.name, required this.phone, required this.city});
}
