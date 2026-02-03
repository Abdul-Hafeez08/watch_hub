import 'package:flutter/material.dart';

class AppLightTheme {
  AppLightTheme._();

  static const Color primaryPurple = Color(0xFF6A11CB);
  static const Color primaryBlue = Color(0xFF2575FC);
  static const Color primaryTeal = Color(0xFF1CB5E0);

  static const Color pureWhite = Colors.white;
  static const Color softBg = Color(0xFFF8FAFC);
  static const Color softBlack = Color(0xFF1E1E1E);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPurple, primaryBlue, primaryTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,

      primaryColor: primaryBlue,
      scaffoldBackgroundColor: softBg,

      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: primaryTeal,
        background: softBg,
        surface: pureWhite,
        error: Color(0xFFE53935),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: softBlack,
      ),

      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: softBlack,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: softBlack,
        ),
        bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF555555)),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: primaryBlue, // highlight color
        ),
        labelMedium: TextStyle(fontSize: 12, color: Color(0xFF777777)),
      ),

      cardTheme: CardThemeData(
        color: pureWhite,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: const EdgeInsets.all(8),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0.6,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          backgroundColor: Color(0xFFEAF1FF),
          shape: const CircleBorder(),
        ),
      ),

      iconTheme: const IconThemeData(color: primaryBlue, size: 22),

      dividerTheme: DividerThemeData(
        color: Colors.grey.shade300,
        thickness: 0.6,
      ),

      dropdownMenuTheme: const DropdownMenuThemeData(
        textStyle: TextStyle(fontSize: 14, color: softBlack),
      ),
    );
  }
}
