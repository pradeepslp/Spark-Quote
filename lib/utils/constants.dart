import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Theme Colors - Light Mode
  static const Color primaryLight = Colors.deepPurple;
  static const Color primaryAccentLight = Colors.purpleAccent;
  static const Color backgroundLight = Color(0xFFF3F2F8);
  static const Color surfaceLight = Colors.white;
  static const Color onBackgroundLight = Color(0xFF1E1C24);
  static const Color onSurfaceLight = Color(0xFF1E1C24);

  // Theme Colors - Dark Mode
  static const Color primaryDark = Color(0xFF9E82F0);
  static const Color primaryAccentDark = Colors.purpleAccent;
  static const Color backgroundDark = Color(0xFF0F0E13);
  static const Color surfaceDark = Color(0xFF1B1A22);
  static const Color onBackgroundDark = Color(0xFFECEBEE);
  static const Color onSurfaceDark = Color(0xFFECEBEE);

  // Custom Card Gradients
  static const List<Color> cardGradientLight = [
    Color(0xFF6A11CB),
    Color(0xFF2575FC),
  ];

  static const List<Color> cardGradientDark = [
    Color(0xFF3A0D75),
    Color(0xFF173F8A),
  ];
}

class AppGradients {
  static const LinearGradient quoteCardGradientLight = LinearGradient(
    colors: AppColors.cardGradientLight,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient quoteCardGradientDark = LinearGradient(
    colors: AppColors.cardGradientDark,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppPaddings {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

class AppTextStyles {
  static TextStyle quoteText(BuildContext context, {bool isDark = false}) {
    return GoogleFonts.outfit(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: Colors.white,
      shadows: [
        Shadow(
          blurRadius: 4.0,
          color: Colors.black.withValues(alpha: 0.25),
          offset: const Offset(1.0, 1.0),
        ),
      ],
    );
  }

  static TextStyle authorText(BuildContext context, {bool isDark = false}) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      fontStyle: FontStyle.italic,
      color: Colors.white.withValues(alpha: 0.9),
      letterSpacing: 0.5,
    );
  }

  static TextStyle appBarTitle(BuildContext context, {bool isDark = false}) {
    return GoogleFonts.outfit(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: isDark ? AppColors.onBackgroundDark : AppColors.primaryLight,
    );
  }
}

class AppAnimations {
  static const Duration fadeDuration = Duration(milliseconds: 400);
  static const Duration scaleDuration = Duration(milliseconds: 250);
}
