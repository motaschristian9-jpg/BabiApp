import 'package:flutter/material.dart';

class AppTheme {
  // Brand Harmonious Light Bento Colors (Marshmallow & Pastels)
  static const Color background = Color(0xFFFFFDFB); // Soft warm base white
  static const Color scaffoldBackground = Color(0xFFFDF7F2); // Delightful marshmallow cream
  static const Color surface = Color(0xFFFFFFFF); // Pure white for bento card surfaces
  
  static const Color primary = Color(0xFFFF5D73); // Strawberry pink
  static const Color primaryLight = Color(0xFFFFF0F2); // Creamy baby pink accent
  static const Color secondary = Color(0xFFFFAC62); // Juicy peach orange
  static const Color secondaryLight = Color(0xFFFFF5EC); // Soft peach accent
  
  static const Color accentLavender = Color(0xFF9687FF); // Playful sweet lavender
  static const Color accentLavenderLight = Color(0xFFF3EFFF); // Lavender cream pastels
  
  static const Color textPrimary = Color(0xFF3E2D27); // Deep rich chocolate brown
  static const Color textSecondary = Color(0xFF8F7E78); // Warm milky cocoa grey
  static const Color border = Color(0xFFEFE6DD); // Tactile soft brown board outline

  // Bento Gradients
  static const LinearGradient romanticGradient = LinearGradient(
    colors: [Color(0xFFFF5D73), Color(0xFFFFAC62)], // Strawberry to Peach
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient creamGradient = LinearGradient(
    colors: [Color(0xFFFFFDFB), Color(0xFFFDF7F2)], // Warm cream to marshmallow
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [Color(0xFFF3EFFF), Color(0xFFE9E4FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFFFFF0F2), Color(0xFFFFE0E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient peachGradient = LinearGradient(
    colors: [Color(0xFFFFF5EC), Color(0xFFFFEAD8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Custom Playful Bento Card Decoration
  static BoxDecoration bentoDecoration({
    Color color = Colors.white,
    double borderRadius = 24.0,
    Color borderColor = border,
    double borderWidth = 2.0,
    bool hasShadow = true,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor,
        width: borderWidth,
      ),
      boxShadow: hasShadow
          ? const [
              BoxShadow(
                color: Color(0x0A3E2D27), // Extremely subtle dark brown shadow
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ]
          : null,
    );
  }

  // Playful Bento Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: scaffoldBackground,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: surface,
        error: Color(0xFFD32F2F),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: textPrimary,
          fontSize: 30,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.4,
          fontWeight: FontWeight.w600, // slightly bolder for readable playful look
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
