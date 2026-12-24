import 'package:material_ui/material_ui.dart';

/// ألوان تطبيق الناس: خمري فاتح (الأصل) وغامق. الاختيار بزر القمر أو من الإعدادات.
class _P {
  const _P(
    this.bg,
    this.card,
    this.card2,
    this.edge,
    this.outline,
    this.gold,
    this.onGold,
    this.text,
    this.label,
    this.ok,
    this.okBg,
    this.warn,
    this.warnBg,
    this.danger,
  );
  final Color bg, card, card2, edge, outline, gold, onGold, text, label, ok, okBg, warn, warnBg, danger;
}

/// الغامق: خلفية شبه سوداء، والإبراز وردي لأن الخمري لا يظهر على الغامق.
const _dark = _P(
  Color(0xFF121012),
  Color(0xFF1F1B1D),
  Color(0xFF2A2427),
  Color(0xFF342C30),
  Color(0xFF4A3F44),
  Color(0xFFE2A7B5),
  Color(0xFF25060F),
  Color(0xFFF3EDEE),
  Color(0xFFB3A4A8),
  Color(0xFF7FB38A),
  Color(0xFF2F4A36),
  Color(0xFFD6AE6B),
  Color(0xFF4D3F24),
  Color(0xFFE07A5F),
);

/// الفاتح (الأصل): خمري على رمادي فاتح سادة.
const _light = _P(
  Color(0xFFE7E6E8),
  Color(0xFFFFFFFF),
  Color(0xFFF1F0F2),
  Color(0xFFD9D6D8),
  Color(0xFFBFB8BB),
  Color(0xFF4B0C1D),
  Color(0xFFFFFFFF),
  Color(0xFF25060F),
  Color(0xFF6D565D),
  Color(0xFF2E7D4F),
  Color(0xFFDCEFE2),
  Color(0xFF9A6A12),
  Color(0xFFF6E7C8),
  Color(0xFFB3261E),
);

class C {
  static bool light = true;

  /// خمري الترويسة والشريط (نفسه بالمظهرين).
  static const brand = Color(0xFF4B0C1D);
  /// الترويسة: خمرية بالفاتح، وبالداكن ينسحب اللون وتبقى قريبة من الخلفية.
  static Color get header => light ? brand : const Color(0xFF1B1417);
  /// خلفية الافتتاحية: خمري غامق.
  static const intro = Color(0xFF2C0611);
  static const onBrand = Colors.white;
  static const onBrandSoft = Color(0xFFDCBCC5);
  static const track = Color(0xFF8A3A50);
  static const thumbRing = Color(0xFFE2A7B5);
  static _P get _p => light ? _light : _dark;
  static Color get bg => _p.bg;
  static Color get card => _p.card;
  static Color get card2 => _p.card2;
  static Color get edge => _p.edge;
  static Color get outline => _p.outline;
  static Color get gold => _p.gold;
  static Color get onGold => _p.onGold;
  static Color get text => _p.text;
  static Color get label => _p.label;
  static Color get ok => _p.ok;
  static Color get okBg => _p.okBg;
  static Color get warn => _p.warn;
  static Color get warnBg => _p.warnBg;
  static Color get danger => _p.danger;
}

const kFont = 'Zain';

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: C.light ? Brightness.light : Brightness.dark,
    fontFamily: kFont,
    scaffoldBackgroundColor: C.bg,
    colorScheme: (C.light ? ColorScheme.light : ColorScheme.dark)(
      primary: C.gold,
      onPrimary: C.onGold,
      surface: C.card,
      onSurface: C.text,
      error: C.danger,
    ),
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: C.bg,
      foregroundColor: C.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          fontFamily: kFont, fontSize: 18, fontWeight: FontWeight.w700, color: C.text),
    ),
    dividerColor: C.edge,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.card2,
      contentTextStyle: TextStyle(fontFamily: kFont, color: C.text),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.card2,
      hintStyle: TextStyle(color: C.label),
      labelStyle: TextStyle(color: C.label),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: BorderSide(color: C.edge)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: BorderSide(color: C.edge)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(99), borderSide: BorderSide(color: C.gold)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.bg : C.label),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? C.ok : C.outline),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: C.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}
