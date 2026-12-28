import 'package:flutter/material.dart';

/// Professional space-themed design system.
class SpaceTheme {
  // Deep space background
  static const Color spaceDark = Color(0xFF050A14);
  static const Color spaceSurface = Color(0xFF0B1226);
  static const Color spaceCard = Color(0xFF121A33);
  static const Color spaceElevated = Color(0xFF1C254A);

  // Accent colors
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color nebulaPurple = Color(0xFF8B5CF6);
  static const Color starGold = Color(0xFFFBBF24);
  static const Color cometRed = Color(0xFFF87171);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: spaceDark,
      colorScheme: const ColorScheme.dark(
        surface: spaceSurface,
        primary: neonBlue,
        secondary: nebulaPurple,
        tertiary: starGold,
        surfaceContainerHighest: spaceCard,
        onSurface: textPrimary,
        onSurfaceVariant: textSecondary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: spaceDark,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: spaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: spaceDark,
        selectedItemColor: neonBlue,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: spaceSurface,
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        prefixIconColor: neonBlue,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: neonBlue, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonBlue,
          foregroundColor: spaceDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: textPrimary,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textSecondary,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
      ),
    );
  }
}

/// Glow decoration for space-themed containers.
class SpaceGlow extends StatelessWidget {
  final Widget child;
  final Color color;
  final double blurRadius;

  const SpaceGlow({
    super.key,
    required this.child,
    this.color = SpaceTheme.neonBlue,
    this.blurRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          color.withValues(alpha: 0.15),
          Colors.transparent,
        ],
      ).createShader(bounds),
      blendMode: BlendMode.srcATop,
      child: child,
    );
  }
}
