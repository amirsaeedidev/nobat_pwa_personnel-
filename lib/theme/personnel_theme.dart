import 'package:flutter/material.dart';

/// Dark purple glass visual system aligned with the main DateTime app.
class PersonnelTheme {
  const PersonnelTheme._();

  static const background = Color(0xFF171222);
  static const backgroundAlt = Color(0xFF20182F);
  static const surface = Color(0xFF261D38);
  static const surfaceAlt = Color(0xFF302442);
  static const surfaceHigh = Color(0xFF3B2C50);
  static const border = Color(0xFF453653);
  static const borderStrong = Color(0xFF665078);
  static const primary = Color(0xFF8632E6);
  static const primaryBright = Color(0xFFA45CF0);
  static const primaryDeep = Color(0xFF6824BD);
  static const glow = Color(0xFFC08BFA);
  static const success = Color(0xFF78B99A);
  static const warning = Color(0xFFE2B56D);
  static const danger = Color(0xFFE58B9A);
  static const info = Color(0xFF82AEE8);
  static const textPrimary = Color(0xFFF7F1FF);
  static const textSecondary = Color(0xFFD0C2E2);
  static const textMuted = Color(0xFFA797BA);

  static const gradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [primaryDeep, primary, primaryBright],
  );

  static ThemeData get data {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: primary,
      secondary: glow,
      surface: surface,
      error: danger,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: border,
      iconTheme: const IconThemeData(color: textSecondary, size: 22),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundAlt,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryBright, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        selectedColor: primary.withValues(alpha: .24),
        side: const BorderSide(color: border),
        labelStyle: const TextStyle(color: textSecondary),
        shape: const StadiumBorder(),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: backgroundAlt,
        indicatorColor: surfaceHigh,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: textSecondary, fontSize: 11),
        ),
      ),
    );
  }
}
