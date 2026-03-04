import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/location_model.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/map_screen.dart';
import 'screens/add_location_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/my_locations_screen.dart';
import 'screens/visited_locations_screen.dart';
import 'screens/my_reminders_screen.dart';
import 'screens/help_screen.dart';
import 'screens/location_details_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';
import 'providers/location_provider.dart';

/// Small helper that ensures geofence monitoring starts when user is signed in
/// and whenever locations change. It intentionally does not modify UI.
class GeofenceInitializer extends ConsumerWidget {
  final Widget child;
  const GeofenceInitializer({required this.child, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start/stop monitoring on auth changes
    ref.listen<AsyncValue<User?>>(currentUserProvider, (previous, next) {
      final controller = ref.read(locationControllerProvider.notifier);
      final user = next.asData?.value;
      if (user != null) {
        // Ensure monitoring starts with the latest locations
        controller.startMonitoring();
      } else {
        controller.stopMonitoring();
      }
    });

    // Restart monitoring whenever locations list changes
    ref.listen(locationsProvider, (previous, next) {
      final controller = ref.read(locationControllerProvider.notifier);
      controller.startMonitoring();
    });

    // Proactively start monitoring if user is already signed in at build time
    final currentUser = ref.read(currentUserProvider).value;
    if (currentUser != null) {
      ref.read(locationControllerProvider.notifier).startMonitoring();
    }

    return child;
  }
}

/// Main App Widget
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // Routes
      initialRoute: AppConstants.splashRoute,
      routes: {
        AppConstants.splashRoute: (context) => const SplashScreen(),
        AppConstants.onboardingRoute: (context) => const OnboardingScreen(),
        AppConstants.loginRoute: (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        AppConstants.homeRoute: (context) => const MapScreen(),
        AppConstants.addLocationRoute: (context) => const AddLocationScreen(),
        AppConstants.notificationsRoute: (context) =>
            const NotificationsScreen(),
        '/alerts': (context) => const AlertsScreen(),
        '/my-locations': (context) => const MyLocationsScreen(),
        '/visited-locations': (context) => const VisitedLocationsScreen(),
        '/my-reminders': (context) => const MyRemindersScreen(),
        '/help': (context) => const HelpScreen(),
        AppConstants.settingsRoute: (context) => const SettingsScreen(),
      },

      // Handle named routes with arguments
      onGenerateRoute: (settings) {
        if (settings.name == AppConstants.locationDetailsRoute) {
          final location = settings.arguments as LocationModel;
          return MaterialPageRoute(
            builder: (context) => LocationDetailsScreen(location: location),
          );
        }

        return null;
      },

      // Unknown route
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Page not found')),
          ),
        );
      },
    );

    // Wrap the app with GeofenceInitializer so monitoring starts in background
    return GeofenceInitializer(child: app);
  }
}
