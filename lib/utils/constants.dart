import 'package:flutter/material.dart';

/// App Constants
class AppConstants {
  // App Info
  static const String appName = 'GeoRemind';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String locationsCollection = 'locations';
  static const String remindersCollection = 'reminders';
  static const String triggeredAlertsCollection = 'triggered_alerts';
  static const String notificationsCollection = 'notifications';

  // Geofence Settings
  static const double defaultGeofenceRadius = 100.0; // meters
  static const double minGeofenceRadius = 50.0;
  static const double maxGeofenceRadius = 500.0;

  // Map Settings
  static const double defaultZoom = 15.0;
  static const double defaultLatitude = 37.7749;
  static const double defaultLongitude = -122.4194;

  // Animation Durations
  static const Duration animation = Duration(milliseconds: 300);
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);

  // Notification Settings
  static const String notificationChannelId = 'geofence_reminders';
  static const String notificationChannelName = 'Location Reminders';
  static const String notificationChannelDescription =
      'Notifications for location-based reminders';

  // Shared Preferences Keys
  static const String themeKey = 'theme_mode';
  static const String onboardingKey = 'onboarding_completed';
  static const String notificationsEnabledKey = 'notifications_enabled';

  // Routes
  static const String splashRoute = '/';
  static const String onboardingRoute = '/onboarding';
  static const String loginRoute = '/login';
  static const String homeRoute = '/home';
  static const String addLocationRoute = '/add-location';
  static const String locationDetailsRoute = '/location-details';
  static const String notificationsRoute = '/notifications';
  static const String settingsRoute = '/settings';
}

/// App Colors - Premium Blue & Neutral Theme
class AppColors {
  // Primary Colors - Professional Blue
  static const Color primary = Color(0xFF2563EB); // Modern blue
  static const Color primaryLight = Color(0xFF3B82F6); // Lighter blue
  static const Color primaryDark = Color(0xFF1D4ED8); // Darker blue

  // Secondary Colors - Sophisticated Gray-Blue
  static const Color secondary = Color(0xFFF1F5F9); // Light gray-blue
  static const Color secondaryLight = Color(0xFFF8FAFC); // Very light
  static const Color secondaryDark = Color(0xFFE2E8F0); // Medium gray

  // Accent Colors - Professional Blue
  static const Color accent = Color(0xFF2563EB);
  static const Color accentLight = Color(0xFF3B82F6);
  static const Color accentDark = Color(0xFF1D4ED8);

  // Gradient Colors - Premium Blue Theme
  static const List<Color> primaryGradient = [
    Color(0xFF2563EB), // Professional blue
    Color(0xFF3B82F6), // Light blue
  ];

  static const List<Color> secondaryGradient = [
    Color(0xFFF8FAFC),
    Color(0xFFFFFFFF),
  ];

  static const List<Color> backgroundGradient = [
    Color(0xFFF8FAFC),
    Color(0xFFFFFFFF),
  ];

  // Neutral Colors - Premium Grays
  static const Color background = Color(0xFFF8FAFC); // Very light gray
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(
    0xFFF1F5F9,
  ); // Light surface variant
  static const Color error = Color(0xFFEF4444); // Professional red
  static const Color success = Color(0xFF10B981); // Professional green
  static const Color warning = Color(0xFFF59E0B); // Professional amber
  static const Color info = Color(0xFF2563EB); // Same as primary

  // Text Colors - High Contrast & Readable
  static const Color textPrimary = Color(0xFF0F172A); // Very dark blue-gray
  static const Color textSecondary = Color(0xFF475569); // Medium gray
  static const Color textTertiary = Color(0xFF64748B); // Light gray
  static const Color textDisabled = Color(0xFF94A3B8); // Disabled gray

  // Border Colors - Subtle
  static const Color border = Color(0xFFE2E8F0); // Light border
  static const Color borderFocused = Color(
    0xFF2563EB,
  ); // Primary border when focused
  static const Color borderLight = Color(0xFFF1F5F9); // Very light border

  // Status Colors
  static const Color upcoming = Color(0xFFF59E0B); // Amber for upcoming
  static const Color triggered = Color(0xFF10B981); // Green for triggered
  static const Color visited = Color(0xFF64748B); // Gray for visited

  // Dark Mode Colors - Premium Dark Theme
  static const Color backgroundDark = Color(0xFF0F172A); // Dark blue-gray
  static const Color surfaceDark = Color(0xFF1E293B); // Medium dark
  static const Color surfaceVariantDark = Color(0xFF334155); // Light dark
  static const Color textPrimaryDark = Color(0xFFF8FAFC); // Very light
  static const Color textSecondaryDark = Color(0xFFCBD5E1); // Light gray
  static const Color textTertiaryDark = Color(0xFF94A3B8); // Medium gray
  static const Color borderDark = Color(0xFF334155); // Dark border
}

/// Text Styles - Using Inter Font for Professional Look
class AppTextStyles {
  // Headings - Inter Font
  static const TextStyle h1 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.3,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.4,
  );

  static const TextStyle h5 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.4,
  );

  static const TextStyle h6 = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    height: 1.5,
  );

  // Body - Inter Font
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.5,
  );

  // Button - Inter Font
  static const TextStyle button = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.2,
  );

  // Label - Inter Font
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.4,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    height: 1.4,
  );

  // Caption - Inter Font
  static const TextStyle caption = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.5,
  );

  // Overline - Inter Font
  static const TextStyle overline = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    height: 1.6,
  );
}

/// Spacing
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// Border Radius
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;
}

/// Shadows
class AppShadows {
  static const BoxShadow sm = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 4,
    offset: Offset(0, 2),
  );

  static const BoxShadow md = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow lg = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 16,
    offset: Offset(0, 8),
  );
}
