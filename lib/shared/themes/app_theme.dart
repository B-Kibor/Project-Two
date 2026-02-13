import 'package:flutter/material.dart';
import '../core/accessibility/accessibility_provider.dart';

class AppTheme {
  static ThemeData getTheme(AccessibilitySettings settings) {
    final brightness = settings.lowLight ? Brightness.dark : Brightness.light;
    final colorScheme = settings.highContrast 
        ? _getHighContrastColorScheme(brightness)
        : ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: brightness,
          );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: _getTextTheme(settings),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(120, 56),
          textStyle: TextStyle(
            fontSize: settings.largeText ? 18 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ColorScheme _getHighContrastColorScheme(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const ColorScheme.dark(
        primary: Colors.white,
        onPrimary: Colors.black,
        secondary: Colors.white,
        onSecondary: Colors.black,
        surface: Colors.black,
        onSurface: Colors.white,
        background: Color(0xFF1a1a1a),
        onBackground: Colors.white,
      );
    } else {
      return const ColorScheme.light(
        primary: Colors.black,
        onPrimary: Colors.white,
        secondary: Colors.black,
        onSecondary: Colors.white,
        surface: Colors.white,
        onSurface: Colors.black,
        background: Colors.white,
        onBackground: Colors.black,
      );
    }
  }

  static TextTheme _getTextTheme(AccessibilitySettings settings) {
    final baseSize = settings.largeText ? 1.3 : 1.0;
    
    return TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32 * baseSize,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: TextStyle(
        fontSize: 28 * baseSize,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: TextStyle(
        fontSize: 24 * baseSize,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        fontSize: 20 * baseSize,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        fontSize: 18 * baseSize,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: TextStyle(
        fontSize: 16 * baseSize,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14 * baseSize,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontSize: 16 * baseSize,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}