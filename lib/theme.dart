import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF0A0E14);
  static const surface = Color(0xFF131A23);
  static const surface2 = Color(0xFF1B2430);
  static const line = Color(0xFF243040);
  static const text = Color(0xFFE9EEF6);
  static const muted = Color(0xFF8D9BAE);
  static const fmge = Color(0xFF5B8DEF);
  static const trading = Color(0xFF2FCFB4);
  static const career = Color(0xFFF2A33C);
  static const family = Color(0xFFF0719B);
  static const health = Color(0xFF5FC97A);
  static const social = Color(0xFF9B8CFF);
  static const up = Color(0xFF4CC38A);
  static const down = Color(0xFFE5674F);
}

class T {
  static const String font = 'Roboto';
  static const h1 = TextStyle(
      fontFamily: font,
      fontSize: 25, height: 1.15, fontWeight: FontWeight.w800, color: C.text, letterSpacing: -0.5);
  static const h2 =
      TextStyle(fontFamily: font, fontSize: 17, fontWeight: FontWeight.w700, color: C.text, letterSpacing: -0.2);
  static const h3 = TextStyle(fontFamily: font, fontSize: 15, fontWeight: FontWeight.w700, color: C.text);
  static const body = TextStyle(fontFamily: font, fontSize: 14, height: 1.35, color: C.text);
  static const small = TextStyle(fontFamily: font, fontSize: 12.5, height: 1.35, color: C.muted);
  static const label = TextStyle(
      fontFamily: font,
      fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: C.muted);
  static const big = TextStyle(
      fontFamily: font,
      fontSize: 30, fontWeight: FontWeight.w800, color: C.text, letterSpacing: -1.0, height: 1.0);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  const radius = BorderRadius.all(Radius.circular(12));
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    canvasColor: C.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: C.fmge,
      secondary: C.trading,
      surface: C.surface,
      onSurface: C.text,
    ),
    textTheme: base.textTheme.apply(bodyColor: C.text, displayColor: C.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: T.h2,
      iconTheme: IconThemeData(color: C.text),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: C.fmge.withValues(alpha: 0.18),
      height: 64,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontFamily: T.font, fontSize: 10, fontWeight: FontWeight.w600, color: C.muted)),
      iconTheme: const WidgetStatePropertyAll(IconThemeData(size: 22, color: C.muted)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.surface2,
      isDense: true,
      hintStyle: const TextStyle(fontFamily: T.font, color: C.muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      enabledBorder: const OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      focusedBorder: const OutlineInputBorder(
          borderRadius: radius, borderSide: BorderSide(color: C.fmge, width: 1.2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.fmge,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontFamily: T.font, fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: C.muted, textStyle: const TextStyle(fontFamily: T.font, fontSize: 13)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: C.surface2,
      contentTextStyle: TextStyle(fontFamily: T.font, color: C.text),
      behavior: SnackBarBehavior.floating,
    ),
    dividerColor: C.line,
    iconTheme: const IconThemeData(color: C.muted),
  );
}
