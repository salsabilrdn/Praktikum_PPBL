import 'package:flutter/material.dart';

class AppTheme {
  static const brandGradient = LinearGradient(
    colors: [Color(0xFF9D174D), Color(0xFFDB2777)],
  );
  static const onBrand = Color(0xFFFCE7F3);

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFFDB2777),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFFF9A8D4) : const Color(0xFFBE185D),
          onPrimary: dark ? const Color(0xFF500724) : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF701A45)
              : const Color(0xFFFCE7F3),
          onPrimaryContainer: dark
              ? const Color(0xFFFCE7F3)
              : const Color(0xFF831843),
          secondary: dark ? const Color(0xFFF4A4C7) : const Color(0xFFAD326D),
          secondaryContainer: dark
              ? const Color(0xFF54213D)
              : const Color(0xFFFAD8E8),
          onSecondaryContainer: dark
              ? const Color(0xFFFCE7F3)
              : const Color(0xFF701A45),
          tertiary: dark ? const Color(0xFFFDA4AF) : const Color(0xFFBE185D),
          tertiaryContainer: dark
              ? const Color(0xFF65203D)
              : const Color(0xFFFFE4EC),
          onTertiaryContainer: dark
              ? const Color(0xFFFFE4EC)
              : const Color(0xFF831843),
          error: dark ? const Color(0xFFFFA8C6) : const Color(0xFFB42355),
          onError: dark ? const Color(0xFF500724) : Colors.white,
          errorContainer: dark
              ? const Color(0xFF651B3B)
              : const Color(0xFFFFE4EE),
          onErrorContainer: dark
              ? const Color(0xFFFFD6E7)
              : const Color(0xFF831843),
          surface: dark ? const Color(0xFF291321) : const Color(0xFFFFF8FB),
          outline: dark ? const Color(0xFFAC7B94) : const Color(0xFFAA6988),
          outlineVariant: dark
              ? const Color(0xFF63344F)
              : const Color(0xFFF1BDD5),
        );
    final borderRadius = BorderRadius.circular(14);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF1F101A)
          : const Color(0xFFFFF1F7),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xFF4A1534)
            : const Color(0xFFBE185D),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      iconTheme: IconThemeData(color: scheme.primary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF3A1C30) : const Color(0xFFFFF8FB),
        prefixIconColor: scheme.primary,
        suffixIconColor: scheme.primary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withAlpha(65),
        selectionHandleColor: scheme.primary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark
            ? const Color(0xFF311526)
            : const Color(0xFFFFF8FB),
        indicatorColor: scheme.primaryContainer,
        height: 72,
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF311A29) : const Color(0xFFFFF8FB),
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
        ),
      ),
    );
  }

  static final light = _theme(Brightness.light);
  static final dark = _theme(Brightness.dark);
}
