import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const primaryColor = Color(0xFF7289DA);
  static const backgroundColor = Color(0xFF36393F);
  static const secondaryColor = Color(0xFF2F3136);
  static const textColor = Color(0xFFFFFFFF);
  static const errorColor = Color(0xFFED4245);

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      background: backgroundColor,
      secondary: secondaryColor,
      error: errorColor,
      onPrimary: textColor,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: secondaryColor,
      foregroundColor: textColor,
      elevation: 0,
    ),
    textTheme: GoogleFonts.interTextTheme(
      ThemeData.dark().textTheme,
    ),
    cardTheme: CardTheme(
      color: secondaryColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}