import 'package:flutter/material.dart';
import 'colors.dart';

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: AppColors.color1,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.color4,
    primary: AppColors.color2,
    secondary: AppColors.color3,
    background: AppColors.color1,
    surface: AppColors.color1,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onBackground: AppColors.color4,
    onSurface: AppColors.color4,
    brightness: Brightness.dark,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.color2,
    elevation: 4,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),
  cardTheme: CardTheme(
    color: AppColors.color2,
    elevation: 10,
    shadowColor: AppColors.color5.withOpacity(0.4),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: EdgeInsets.zero,
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 50),
      textStyle: const TextStyle(fontSize: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
    ),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      color: AppColors.color4,
    ),
    bodyMedium: TextStyle(fontSize: 18, color: AppColors.color3),
  ),
  iconTheme: const IconThemeData(color: AppColors.color5, size: 28),
  switchTheme: SwitchThemeData(
    thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.selected)) {
        return AppColors.color4; // color del "botón" activo
      }
      return Colors.grey.shade400; // inactivo
    }),
    trackColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.selected)) {
        return AppColors.color4.withOpacity(0.5); // rastro activo
      }
      return Colors.grey.shade600; // rastro inactivo
    }),
  ),

  useMaterial3: true,
);
