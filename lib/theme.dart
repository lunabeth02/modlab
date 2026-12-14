import 'package:flutter/material.dart';

const Color verdeModLab = Color(0xFF2E7D4F);
const Color verdeOscuro = Color(0xFF1F3A2B);
const Color ambar = Color(0xFFE0A526);
const Color fondo = Color(0xFFF3F5F2);

ThemeData temaModLab() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: verdeModLab),
    scaffoldBackgroundColor: fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: verdeOscuro,
      foregroundColor: Colors.white,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ambar,
      foregroundColor: Colors.black87,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
  );
}
