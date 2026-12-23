import 'package:flutter/material.dart';

const background = Color(0xff0a0a0d);
const surface = Color(0xff1c1c22);
const muted = Color(0xffb1b1bb);
const red = Color(0xffff3346);

double gutter(BuildContext context) =>
    (MediaQuery.sizeOf(context).width * .048).clamp(16, 56);

ThemeData cinemaTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: red,
    brightness: Brightness.dark,
    surface: background,
    primary: red,
    onPrimary: Colors.white,
  );
  final base = ThemeData(
    colorScheme: colors,
    fontFamily: 'Manrope',
    visualDensity: VisualDensity.standard,
  );
  return base.copyWith(
    scaffoldBackgroundColor: background,
    textTheme: base.textTheme.copyWith(
      titleLarge: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 20,
        color: Colors.white,
        fontWeight: FontWeight.w800,
        letterSpacing: -.65,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 30,
        color: Colors.white,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -1,
      ),
      bodyLarge: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.65,
        color: Color(0xffd2d2da),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: background,
      indicatorColor: Colors.transparent,
      height: 66,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? red : muted,
          size: 25,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected) ? Colors.white : muted,
        ),
      ),
    ),
  );
}
