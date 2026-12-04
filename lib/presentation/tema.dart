import 'package:flutter/material.dart';

const Color azulNoche = Color(0xFF26335C);
const Color rosaChanchito = Color(0xFFE0668F);

final ThemeData tema = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: azulNoche,
    primary: azulNoche,
    secondary: rosaChanchito,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: azulNoche,
    foregroundColor: Colors.white,
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: rosaChanchito,
    foregroundColor: Colors.white,
  ),
  navigationBarTheme: const NavigationBarThemeData(
    indicatorColor: Color(0xFFFCE4EC),
  ),
);
