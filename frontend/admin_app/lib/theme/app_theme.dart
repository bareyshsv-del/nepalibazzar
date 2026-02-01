import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // ============================================================================
  // COLORS - Nepali Flag Theme
  // ============================================================================

  // Nepali Flag Colors
  static const Color primaryRed =
      Color(0xFFCE1126); // Nepali Flag Red (Crimson)
  static const Color primaryBlue = Color(0xFF003893); // Nepali Flag Blue (Navy)
  static const Color white = Color(0xFFFFFFFF); // Nepali Flag White

  // Accent Colors
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color accentLightBlue =
      Color(0xFF4A90E2); // Light blue for highlights

  // Neutral Colors
  static const Color darkGrey = Color(0xFF2C2C2C);
  static const Color mediumGrey = Color(0xFF666666);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color black = Color(0xFF000000);

  // Status Colors
  static const Color successGreen = Color(0xFF27AE60);
  static const Color warningYellow = Color(0xFFF39C12);
  static const Color errorRed = Color(0xFFE74C3C);
  static const Color infoBluey = Color(0xFF3498DB);

  // Semantic Colors
  static const Color dividerColor = Color(0xFFE0E0E0);
  static const Color shadowColor = Color(0x1F000000);

  // ============================================================================
  // SPACING
  // ============================================================================

  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;

  // ============================================================================
  // TEXT STYLES
  // ============================================================================

  static TextStyle get displayLarge => GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: darkGrey,
        height: 1.2,
      );

  static TextStyle get displayMedium => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: darkGrey,
        height: 1.2,
      );

  static TextStyle get headingLarge => GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: darkGrey,
      );

  static TextStyle get headingMedium => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: darkGrey,
      );

  static TextStyle get headingSmall => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: darkGrey,
      );

  static TextStyle get titleLarge => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: darkGrey,
      );

  static TextStyle get titleMedium => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: darkGrey,
      );

  static TextStyle get titleSmall => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: darkGrey,
      );

  static TextStyle get bodyLarge => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: mediumGrey,
        height: 1.5,
      );

  static TextStyle get bodyMedium => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: mediumGrey,
        height: 1.5,
      );

  static TextStyle get bodySmall => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: mediumGrey,
        height: 1.5,
      );

  static TextStyle get labelLarge => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: darkGrey,
      );

  static TextStyle get labelMedium => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: darkGrey,
      );

  static TextStyle get labelSmall => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: mediumGrey,
      );

  static TextStyle get buttonText => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: white,
      );

  static TextStyle get buttonTextSmall => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: white,
      );

  // ============================================================================
  // MATERIAL THEME
  // ============================================================================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primaryRed,
        secondary: primaryBlue,
        surface: white,
        background: lightGrey,
        error: errorRed,
        onPrimary: white,
        onSecondary: white,
        onSurface: darkGrey,
        onBackground: darkGrey,
        onError: white,
      ),
      scaffoldBackgroundColor: white,
      textTheme: TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        headlineSmall: headingSmall,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryRed,
        foregroundColor: white,
        elevation: 2,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: white,
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(
            vertical: spacing12,
            horizontal: spacing24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue),
          padding: const EdgeInsets.symmetric(
            vertical: spacing12,
            horizontal: spacing24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: buttonText.copyWith(color: primaryBlue),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          padding: const EdgeInsets.symmetric(
            vertical: spacing8,
            horizontal: spacing16,
          ),
          textStyle: buttonText.copyWith(color: primaryBlue),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(
          vertical: spacing12,
          horizontal: spacing16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        labelStyle: titleMedium,
        hintStyle: bodyMedium,
        errorStyle: bodySmall.copyWith(color: errorRed),
        filled: true,
        fillColor: lightGrey,
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: dividerColor, width: 1),
        ),
        margin: const EdgeInsets.all(0),
      ),
      dividerColor: dividerColor,
      dividerTheme: const DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: spacing16,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: white,
        scrimColor: shadowColor,
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: titleMedium,
        subtitleTextStyle: bodySmall,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      iconTheme: const IconThemeData(
        color: primaryBlue,
        size: 24,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: lightGrey,
        deleteIconColor: primaryRed,
        labelPadding: const EdgeInsets.symmetric(horizontal: spacing8),
        padding: const EdgeInsets.all(spacing8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

// ============================================================================
// CONVENIENCE ALIASES
// ============================================================================

class AppColors {
  static const Color primary = AppTheme.primaryRed;
  static const Color secondary = AppTheme.primaryBlue;
  static const Color background = AppTheme.lightGrey;
  static const Color surface = AppTheme.white;
  static const Color error = AppTheme.errorRed;
  static const Color success = AppTheme.successGreen;
  static const Color warning = AppTheme.warningYellow;
  static const Color text = AppTheme.darkGrey;
}

class AppTypography {
  static TextStyle? get displayLarge => AppTheme.displayLarge;
  static TextStyle? get displayMedium => AppTheme.displayMedium;
  static TextStyle? get headlineMedium => AppTheme.headingMedium;
  static TextStyle? get headingLarge => AppTheme.headingLarge;
  static TextStyle? get headingMedium => AppTheme.headingMedium;
  static TextStyle? get headingSmall => AppTheme.headingSmall;
  static TextStyle? get titleLarge => AppTheme.titleLarge;
  static TextStyle? get titleMedium => AppTheme.titleMedium;
  static TextStyle? get titleSmall => AppTheme.titleSmall;
  static TextStyle? get bodyLarge => AppTheme.bodyLarge;
  static TextStyle? get bodyMedium => AppTheme.bodyMedium;
  static TextStyle? get bodySmall => AppTheme.bodySmall;
  static TextStyle? get labelLarge => AppTheme.labelLarge;
  static TextStyle? get labelMedium => AppTheme.labelMedium;
  static TextStyle? get labelSmall => AppTheme.labelSmall;
}
