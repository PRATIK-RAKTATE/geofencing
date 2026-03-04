import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

/// App Theme Configuration
class AppTheme {
  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondaryDark,
        tertiary: AppColors.accent,
        surface: AppColors.surface,
        surfaceVariant: AppColors.surfaceVariant,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        onError: Colors.white,
        outline: AppColors.border,
        outlineVariant: AppColors.borderLight,
      ),
      scaffoldBackgroundColor: AppColors.background,

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        color: AppColors.surface,
        shadowColor: Colors.black.withOpacity(0.1),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textTertiary),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        elevation: 8,
        backgroundColor: AppColors.surface,
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        elevation: 8,
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primary.withOpacity(0.1),
        labelStyle: const TextStyle(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary.withOpacity(0.5);
          }
          return Colors.grey.shade300;
        }),
      ),

      // Text Theme - Using Inter Font from Google Fonts
      textTheme: TextTheme(
        displayLarge:
            GoogleFonts.interTextTheme().displayLarge?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h1.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        displayMedium:
            GoogleFonts.interTextTheme().displayMedium?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h2.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        displaySmall:
            GoogleFonts.interTextTheme().displaySmall?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h3.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        headlineMedium:
            GoogleFonts.interTextTheme().headlineMedium?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h4.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        headlineSmall:
            GoogleFonts.interTextTheme().headlineSmall?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h5.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        titleLarge:
            GoogleFonts.interTextTheme().titleLarge?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.h6.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        bodyLarge:
            GoogleFonts.interTextTheme().bodyLarge?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.bodyLarge.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        bodyMedium:
            GoogleFonts.interTextTheme().bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ) ??
            AppTextStyles.bodyMedium.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
            ),
        bodySmall:
            GoogleFonts.interTextTheme().bodySmall?.copyWith(
              color: AppColors.textTertiary,
            ) ??
            AppTextStyles.bodySmall.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textTertiary,
            ),
        labelLarge:
            GoogleFonts.interTextTheme().labelLarge?.copyWith(
              color: AppColors.textPrimary,
            ) ??
            AppTextStyles.button.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
            ),
        labelMedium:
            GoogleFonts.interTextTheme().labelMedium?.copyWith(
              color: AppColors.textSecondary,
            ) ??
            AppTextStyles.labelMedium.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
            ),
        labelSmall:
            GoogleFonts.interTextTheme().labelSmall?.copyWith(
              color: AppColors.textTertiary,
            ) ??
            AppTextStyles.labelSmall.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textTertiary,
            ),
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryLight,
        secondary: AppColors.surfaceVariantDark,
        tertiary: AppColors.accentLight,
        surface: AppColors.surfaceDark,
        surfaceVariant: AppColors.surfaceVariantDark,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: AppColors.textPrimaryDark,
        onSurface: AppColors.textPrimaryDark,
        onSurfaceVariant: AppColors.textSecondaryDark,
        onError: Colors.white,
        outline: AppColors.borderDark,
        outlineVariant: AppColors.surfaceVariantDark,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimaryDark,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        color: AppColors.surfaceDark,
        shadowColor: Colors.black.withOpacity(0.3),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          backgroundColor: AppColors.primaryLight,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          foregroundColor: AppColors.primaryLight,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          side: const BorderSide(color: AppColors.primaryLight, width: 1.5),
          foregroundColor: AppColors.primaryLight,
          textStyle: AppTextStyles.button,
        ),
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondaryDark),
        hintStyle: TextStyle(color: Colors.grey.shade600),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primaryLight,
        unselectedItemColor: AppColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Dialog Theme
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        elevation: 8,
        backgroundColor: AppColors.surfaceDark,
      ),

      // Bottom Sheet Theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        elevation: 8,
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primaryLight.withOpacity(0.2),
        labelStyle: const TextStyle(color: AppColors.primaryLight),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryLight;
          }
          return Colors.grey.shade600;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryLight.withOpacity(0.5);
          }
          return Colors.grey.shade700;
        }),
      ),

      // Text Theme - Using Inter Font from Google Fonts (Dark Theme)
      textTheme: TextTheme(
        displayLarge:
            GoogleFonts.interTextTheme().displayLarge?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h1.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        displayMedium:
            GoogleFonts.interTextTheme().displayMedium?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h2.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        displaySmall:
            GoogleFonts.interTextTheme().displaySmall?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h3.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        headlineMedium:
            GoogleFonts.interTextTheme().headlineMedium?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h4.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        headlineSmall:
            GoogleFonts.interTextTheme().headlineSmall?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h5.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        titleLarge:
            GoogleFonts.interTextTheme().titleLarge?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.h6.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        bodyLarge:
            GoogleFonts.interTextTheme().bodyLarge?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.bodyLarge.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        bodyMedium:
            GoogleFonts.interTextTheme().bodyMedium?.copyWith(
              color: AppColors.textSecondaryDark,
            ) ??
            AppTextStyles.bodyMedium.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textSecondaryDark,
            ),
        bodySmall:
            GoogleFonts.interTextTheme().bodySmall?.copyWith(
              color: AppColors.textTertiaryDark,
            ) ??
            AppTextStyles.bodySmall.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textTertiaryDark,
            ),
        labelLarge:
            GoogleFonts.interTextTheme().labelLarge?.copyWith(
              color: AppColors.textPrimaryDark,
            ) ??
            AppTextStyles.button.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textPrimaryDark,
            ),
        labelMedium:
            GoogleFonts.interTextTheme().labelMedium?.copyWith(
              color: AppColors.textSecondaryDark,
            ) ??
            AppTextStyles.labelMedium.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textSecondaryDark,
            ),
        labelSmall:
            GoogleFonts.interTextTheme().labelSmall?.copyWith(
              color: AppColors.textTertiaryDark,
            ) ??
            AppTextStyles.labelSmall.copyWith(
              fontFamily: 'Inter',
              color: AppColors.textTertiaryDark,
            ),
      ),
    );
  }
}
