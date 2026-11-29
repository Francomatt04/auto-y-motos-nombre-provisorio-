// Colores y tema visual de la app (basados en el prototipo de Figma).

import 'package:flutter/material.dart';

class AppColors {
  static const blue = Color(0xFF087CF5);
  static const blueDark = Color(0xFF0559C2);
  static const blueSoft = Color(0xFFE6F1FF);
  static const navy = Color(0xFF18365E);
  static const ink = Color(0xFF1D2B3F);
  static const muted = Color(0xFF718096);
  static const canvas = Color(0xFFF3F6FB);
  static const line = Color(0xFFE4EAF2);
  static const orange = Color(0xFFFF9A1F);
  static const orangeSoft = Color(0xFFFFF1DE);
  static const green = Color(0xFF20A875);
  static const greenSoft = Color(0xFFE3F6EE);
  static const red = Color(0xFFE5484D);
  static const redSoft = Color(0xFFFDECEC);
  static const purple = Color(0xFF7C5CFC);

  /// Color que identifica a cada tipo de vehículo en toda la app.
  static Color forCar(bool isCar) => isCar ? blue : orange;
  static Color softForCar(bool isCar) => isCar ? blueSoft : orangeSoft;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.blue,
    primary: AppColors.blue,
    surface: Colors.white,
  );
  final roundedInput = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.line),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.navy,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        color: AppColors.navy,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
      border: roundedInput,
      enabledBorder: roundedInput,
      focusedBorder: roundedInput.copyWith(
        borderSide: const BorderSide(color: AppColors.blue, width: 1.6),
      ),
      errorBorder: roundedInput.copyWith(
        borderSide: const BorderSide(color: AppColors.red),
      ),
      labelStyle: const TextStyle(color: AppColors.muted),
      hintStyle: const TextStyle(color: AppColors.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: AppColors.line),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.blueSoft,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'Roboto',
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.blue
              : AppColors.muted,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        selectedBackgroundColor: AppColors.blue,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
