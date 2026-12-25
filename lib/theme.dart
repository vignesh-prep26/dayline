import 'package:flutter/material.dart';

class C {
  static const bgTop = Color(0xFF070B14);
  static const bgMid = Color(0xFF0E1830);
  static const bgBottom = Color(0xFF1B1330);
  static const sheet = Color(0xFF111A2B);
  static const surface = Color(0xFF131A23);
  static const surface2 = Color(0x1AFFFFFF);
  static const line = Color(0x24FFFFFF);
  static const text = Color(0xFFF2F5FA);
  static const muted = Color(0xFF9AA7BC);
  static const fmge = Color(0xFF6C9BFF);
  static const trading = Color(0xFF37D6B8);
  static const career = Color(0xFFFFB259);
  static const family = Color(0xFFFF7FA8);
  static const health = Color(0xFF66D98A);
  static const social = Color(0xFFA98BFF);
  static const up = Color(0xFF4CC38A);
  static const down = Color(0xFFE5674F);

  static Color glass(double a) => Colors.white.withValues(alpha: a);
}

class T {
  static const String font = 'Roboto';
  static const h1 = TextStyle(
      fontFamily: font,
      fontSize: 27,
      height: 1.12,
      fontWeight: FontWeight.w800,
      color: C.text,
      letterSpacing: -0.6);
  static const h2 = TextStyle(
      fontFamily: font,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: C.text,
      letterSpacing: -0.3);
  static const h3 =
      TextStyle(fontFamily: font, fontSize: 15, fontWeight: FontWeight.w700, color: C.text);
  static const body =
      TextStyle(fontFamily: font, fontSize: 14, height: 1.35, color: C.text);
  static const small =
      TextStyle(fontFamily: font, fontSize: 12.5, height: 1.35, color: C.muted);
  static const label = TextStyle(
      fontFamily: font,
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      color: C.muted);
  static const big = TextStyle(
      fontFamily: font,
      fontSize: 34,
      fontWeight: FontWeight.w800,
      color: C.text,
      letterSpacing: -1.4,
      height: 1.0);
  static const number = TextStyle(
      fontFamily: font,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      color: C.text,
      letterSpacing: -0.6,
      height: 1.0);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  const radius = BorderRadius.all(Radius.circular(16));
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: Colors.transparent,
    colorScheme: base.colorScheme.copyWith(
      primary: C.fmge,
      secondary: C.trading,
      surface: C.sheet,
      onSurface: C.text,
    ),
    textTheme: base.textTheme.apply(bodyColor: C.text, displayColor: C.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: T.h2,
      iconTheme: IconThemeData(color: C.text),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.08),
      isDense: true,
      hintStyle: const TextStyle(fontFamily: T.font, color: C.muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: C.fmge.withValues(alpha: 0.8), width: 1.2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.fmge,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(
            fontFamily: T.font, fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
          foregroundColor: C.muted,
          textStyle: const TextStyle(fontFamily: T.font, fontSize: 13)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.sheet,
      contentTextStyle: TextStyle(fontFamily: T.font, color: C.text),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.sheet,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerColor: Colors.white.withValues(alpha: 0.10),
    iconTheme: const IconThemeData(color: C.muted),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}
