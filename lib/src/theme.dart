import 'package:material_ui/material_ui.dart';

/// ألوان تطبيق الناس (اقتراح، نفس معاينة 2026-12-19): غامق سادة + رملي ذهبي.
class C {
  static const bg = Color(0xFF121417);
  static const card = Color(0xFF191C20);
  static const card2 = Color(0xFF1F2328);
  static const edge = Color(0xFF2A2F36);
  static const outline = Color(0xFF3A4048);
  static const gold = Color(0xFFD4C4A8);
  static const onGold = Color(0xFF0D1B2A);
  static const text = Color(0xFFE9ECEF);
  static const label = Color(0xFF8C939C);
  static const ok = Color(0xFF7FB38A);
  static const okBg = Color(0xFF2F4A36);
  static const warn = Color(0xFFD6AE6B);
  static const warnBg = Color(0xFF4D3F24);
  static const danger = Color(0xFFE07A5F);
}

const kFont = 'IBM Plex Sans Arabic';

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: kFont,
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.gold,
      onPrimary: C.onGold,
      surface: C.card,
      onSurface: C.text,
      error: C.danger,
    ),
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      foregroundColor: C.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontFamily: kFont, fontSize: 18, fontWeight: FontWeight.w700, color: C.text),
    ),
    dividerColor: C.edge,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.card2,
      contentTextStyle: TextStyle(fontFamily: kFont, color: C.text),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.card2,
      hintStyle: const TextStyle(color: C.label),
      labelStyle: const TextStyle(color: C.label),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: const BorderSide(color: C.edge)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: const BorderSide(color: C.edge)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: const BorderSide(color: C.gold)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.bg : C.label),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.ok : C.outline),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: C.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}
