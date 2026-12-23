import 'package:flutter/material.dart';

class InkColors {
  static const blue = Color(0xff1064e8),
      navy = Color(0xff102552),
      mint = Color(0xff37d6bd),
      white = Colors.white;
  static const hero = LinearGradient(
    colors: [Color(0xff112967), Color(0xff1359d5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const accents = [
    Color(0xff3178ef),
    Color(0xff12ab94),
    Color(0xffed9a37),
    Color(0xff946aea),
  ];
}

ThemeData appTheme(bool dark) {
  final scheme = ColorScheme.fromSeed(
    seedColor: InkColors.blue,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: dark ? const Color(0xff9dc3ff) : InkColors.blue,
    surface: dark ? const Color(0xff172645) : InkColors.white,
    onSurface: dark ? const Color(0xffedf4ff) : InkColors.navy,
    outlineVariant: dark ? const Color(0xff344664) : const Color(0xffdfe7f3),
  );
  final bg = dark ? const Color(0xff0b162c) : const Color(0xfff4f7fd);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'DMRoboto',
  );
  TextStyle style(double size, FontWeight weight) => TextStyle(
    fontFamily: 'DMRoboto',
    fontSize: size,
    fontWeight: weight,
    height: 1.24,
    color: scheme.onSurface,
    letterSpacing: size >= 22 ? -.7 : 0,
  );
  final type = base.textTheme.copyWith(
    headlineLarge: style(32, FontWeight.w900),
    headlineMedium: style(26, FontWeight.w900),
    titleLarge: style(20, FontWeight.w700),
    titleMedium: style(16, FontWeight.w700),
    bodyMedium: style(
      14,
      FontWeight.w400,
    ).copyWith(height: 1.48, color: scheme.onSurfaceVariant),
    labelSmall: style(
      11,
      FontWeight.w700,
    ).copyWith(letterSpacing: 1.35, color: scheme.primary),
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: BorderSide(color: scheme.outlineVariant),
  );
  return base.copyWith(
    textTheme: type,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: type.titleLarge,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primary.withValues(alpha: .13),
      labelTextStyle: WidgetStatePropertyAll(style(11, FontWeight.w500)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(40, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: style(16, FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.all(16),
    ),
  );
}
