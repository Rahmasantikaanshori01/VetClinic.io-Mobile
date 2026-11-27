import 'package:flutter/material.dart';

class VetThemePalette {
  final String id;
  final String name;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color primary;
  final Color primary2;
  final Color sage;
  final Color peach;
  final Color pink;
  final Color lavender;
  final Color yellow;

  const VetThemePalette({
    required this.id,
    required this.name,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.primary2,
    required this.sage,
    required this.peach,
    required this.pink,
    required this.lavender,
    required this.yellow,
  });

  List<Color> get previewColors => [bg, primary, sage];
}

class AppThemes {
  static const VetThemePalette light = VetThemePalette(
    id: 'light',
    name: 'Terang',
    bg: Color(0xFFFFF9F5),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF7F2EC),
    ink: Color(0xFF173C3A),
    muted: Color(0xFF6D7D7B),
    primary: Color(0xFF236B63),
    primary2: Color(0xFF2D8176),
    sage: Color(0xFFDCEBE4),
    peach: Color(0xFFF2C6B8),
    pink: Color(0xFFF0CDEA),
    lavender: Color(0xFFDCD9F2),
    yellow: Color(0xFFFFC810),
  );

  static const VetThemePalette dark = VetThemePalette(
    id: 'dark',
    name: 'Gelap',
    bg: Color(0xFF152F2E),
    surface: Color(0xFF21403E),
    surface2: Color(0xFF294A47),
    ink: Color(0xFFF8F2E9),
    muted: Color(0xFFB8CBC6),
    primary: Color(0xFFEAB6A7),
    primary2: Color(0xFFF2C6B8),
    sage: Color(0xFF315A54),
    peach: Color(0xFF6D4C48),
    pink: Color(0xFF604D5F),
    lavender: Color(0xFF4D4B65),
    yellow: Color(0xFFD9AE35),
  );

  static const VetThemePalette green = VetThemePalette(
    id: 'green',
    name: 'Hijau',
    bg: Color(0xFFEDF6EF),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFE4F1E8),
    ink: Color(0xFF1D4339),
    muted: Color(0xFF678276),
    primary: Color(0xFF347B62),
    primary2: Color(0xFF438F72),
    sage: Color(0xFFBCDCC8),
    peach: Color(0xFFF2C6B8),
    pink: Color(0xFFF0CDEA),
    lavender: Color(0xFFDCD9F2),
    yellow: Color(0xFFFFC810),
  );

  static const VetThemePalette purple = VetThemePalette(
    id: 'purple',
    name: 'Ungu',
    bg: Color(0xFFF5F1FC),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEBE5F5),
    ink: Color(0xFF453D5F),
    muted: Color(0xFF777086),
    primary: Color(0xFF74659A),
    primary2: Color(0xFF8A78B2),
    sage: Color(0xFFE0EADF),
    peach: Color(0xFFF2C6B8),
    pink: Color(0xFFF0CDEA),
    lavender: Color(0xFFDCD9F2),
    yellow: Color(0xFFFFC810),
  );

  static const VetThemePalette yellowTheme = VetThemePalette(
    id: 'yellow',
    name: 'Kuning',
    bg: Color(0xFFFFF9DD),
    surface: Color(0xFFFFFDF5),
    surface2: Color(0xFFFFF3B9),
    ink: Color(0xFF23433D),
    muted: Color(0xFF73755F),
    primary: Color(0xFF236B63),
    primary2: Color(0xFF2F8077),
    sage: Color(0xFFDCEBE4),
    peach: Color(0xFFF2C6B8),
    pink: Color(0xFFF0CDEA),
    lavender: Color(0xFFDCD9F2),
    yellow: Color(0xFFFFC810),
  );

  static const VetThemePalette pinkTheme = VetThemePalette(
    id: 'pink',
    name: 'Pink',
    bg: Color(0xFFFFF2F6),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFFBE5EC),
    ink: Color(0xFF543C47),
    muted: Color(0xFF806D75),
    primary: Color(0xFF8B5D72),
    primary2: Color(0xFFA36D84),
    sage: Color(0xFFDCEBE4),
    peach: Color(0xFFF2C6B8),
    pink: Color(0xFFF0CDEA),
    lavender: Color(0xFFDCD9F2),
    yellow: Color(0xFFFFC810),
  );

  static const List<VetThemePalette> allThemes = [
    light,
    dark,
    green,
    purple,
    yellowTheme,
    pinkTheme,
  ];

  static VetThemePalette getById(String id) {
    return allThemes.firstWhere(
      (t) => t.id == id,
      orElse: () => light,
    );
  }

  static ThemeData buildThemeData(VetThemePalette palette) {
    final isDark = palette.id == 'dark';
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: palette.bg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: palette.primary,
        onPrimary: isDark ? const Color(0xFF152F2E) : Colors.white,
        secondary: palette.primary2,
        onSecondary: Colors.white,
        error: const Color(0xFFD32F2F),
        onError: Colors.white,
        surface: palette.surface,
        onSurface: palette.ink,
      ),
      cardColor: palette.surface,
      dividerColor: palette.muted.withValues(alpha: 0.15),
      fontFamily: 'Nunito',
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: palette.ink,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: palette.ink,
          letterSpacing: -0.3,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: palette.ink,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: palette.muted,
        ),
      ),
    );
  }
}
