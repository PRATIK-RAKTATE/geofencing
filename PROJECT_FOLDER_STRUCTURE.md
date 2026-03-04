# GeoRemind Project - Complete Folder Structure

## Project Overview

This is a Flutter-based geofence reminder application with Firebase integration, Google Maps support, and real-time location monitoring.

---

## Complete Directory Tree

```
geofence-service/
│
├── 📄 **Configuration & Documentation Files**
│   ├── pubspec.yaml                          [Flutter project dependencies & metadata]
│   ├── pubspec.lock                          [Locked dependency versions]
│   ├── analysis_options.yaml                 [Dart analysis rules & linting config]
│   ├── firestore.rules                       [Firestore security rules]
│   └── .metadata                             [Flutter project metadata]
│
├── 📄 **Documentation Files**
│   ├── README.md                             [Main project documentation]
│   ├── QUICK_START.md                        [Quick setup & run instructions]
│   ├── SETUP_GUIDE.md                        [Detailed setup guide]
│   ├── FIREBASE_SETUP_GUIDE.md               [Firebase configuration steps]
│   ├── FLUTTER_ENGINE_FIX.md                 [Flutter engine fix notes]
│   ├── BUILD_SUCCESS_GUIDE.md                [Build troubleshooting]
│   ├── GRADLE_FIX_SUMMARY.md                 [Gradle configuration fixes]
│   ├── GRADLE_REPOSITORY_FIX.md              [Gradle repository setup]
│   ├── QUICK_TEST_GUIDE.md                   [Testing quick reference]
│   ├── DEMO_MODE_GUIDE.md                    [Demo mode setup]
│   ├── PROJECT_STRUCTURE.md                  [Project structure overview]
│   ├── BEAUTIFUL_UI_FEATURES.md              [UI/UX feature list]
│   ├── DELIVERY_SUMMARY.md                   [Project delivery summary]
│   ├── FINAL_FIX_COMPLETE.md                 [Final fixes documentation]
│   ├── FIX_LOG.md                            [Fix history log]
│   ├── REMAINING_WORK.md                     [Remaining tasks]
│   ├── STATUS_REPORT.md                      [Current status report]
│   └── CHECKLIST.md                          [Project checklist]
│
├── 📁 **lib/** → Main Dart Application Code
│   ├── main.dart                             [App entry point - initializes Firebase, notifications, ProviderScope]
│   ├── app.dart                              [Root MaterialApp with routing, GeofenceInitializer, theme]
│   ├── firebase_options.dart                 [Firebase configuration for platforms]
│   │
│   ├── 📁 **models/** → Data Models
│   │   ├── location_model.dart               [LocationModel - represents saved locations with radius]
│   │   └── reminder_model.dart               [ReminderModel - represents reminders for locations]
│   │
│   ├── 📁 **providers/** → Riverpod State Management
│   │   ├── location_provider.dart            [Providers for locations state (watch, add, update, delete)]
│   │   └── reminder_provider.dart            [Providers for reminders state (watch, add, update, delete)]
│   │
│   ├── 📁 **services/** → Business Logic & External Integrations
│   │   ├── auth_service.dart                 [Firebase Auth: sign up, login, logout, current user]
│   │   ├── firestore_service.dart            [Firestore CRUD: locations, reminders, triggered alerts, immediate trigger on add]
│   │   ├── geofence_service.dart             [Core geofence monitoring: distance validation, cooldown, trigger logic]
│   │   ├── location_service.dart             [GPS & permissions: position stream (5m filter), distance calculations]
│   │   └── notification_service.dart         [Local notifications: display, initialization, sound/vibration]
│   │
│   ├── 📁 **screens/** → UI Screens
│   │   ├── splash_screen.dart                [App splash/loading screen]
│   │   ├── onboarding_screen.dart            [App onboarding walkthrough]
│   │   ├── login_screen.dart                 [Firebase login UI]
│   │   ├── signup_screen.dart                [Firebase signup UI]
│   │   ├── home_map_screen.dart              [Main map screen with saved locations (production)]
│   │   ├── home_map_screen_demo.dart         [Demo mode map screen (dev/testing)]
│   │   ├── map_screen.dart                   [Standalone map navigation screen]
│   │   ├── map_picker_screen.dart            [Map picker for adding new locations]
│   │   ├── add_location_screen.dart          [UI for adding new location + radius]
│   │   ├── my_locations_screen.dart          [List of saved locations with edit/delete]
│   │   ├── my_reminders_screen.dart          [Reminders organized by location with details]
│   │   ├── location_details_screen.dart      [Detailed view of a location + its reminders]
│   │   ├── alerts_screen.dart                [My Alerts: real-time triggered alerts from Firestore]
│   │   ├── notifications_screen.dart         [Notifications history/settings]
│   │   ├── help_screen.dart                  [Help & support screen]
│   │   └── settings_screen.dart              [App settings (theme, notifications, permissions)]
│   │
│   ├── 📁 **theme/** → App Theme & Styling
│   │   └── app_theme.dart                    [App theme: colors (AppColors), typography, Material Design 3]
│   │
│   ├── 📁 **utils/** → Utilities & Constants
│   │   ├── constants.dart                    [App constants: API keys, URLs, app name, default radius]
│   │   └── helpers.dart                      [Helper functions: date formatting, distance formatting, color utilities]
│   │
│   └── 📁 **widgets/** → Reusable UI Components
│       ├── app_drawer.dart                   [Navigation drawer with menu items]
│       ├── custom_button.dart                [Reusable button widget with styling]
│       ├── input_field.dart                  [Text input field with validation]
│       ├── location_card.dart                [Card widget displaying location info]
│       └── reminder_card.dart                [Card widget displaying reminder info]
│
├── 📁 **android/** → Android Native Code & Build Configuration
│   ├── build.gradle.kts                      [Root Gradle build configuration (Kotlin DSL)]
│   ├── settings.gradle.kts                   [Gradle project settings]
│   ├── gradle.properties                     [Gradle properties (JVM args, SDK versions)]
│   ├── local.properties                      [Local SDK/NDK paths (git ignored)]
│   ├── gradlew                               [Gradle wrapper script (Linux/Mac)]
│   ├── gradlew.bat                           [Gradle wrapper script (Windows)]
│   │
│   ├── 📁 **gradle/**
│   │   └── wrapper/
│   │       ├── gradle-wrapper.jar
│   │       └── gradle-wrapper.properties     [Gradle wrapper version config]
│   │
│   ├── 📁 **app/**
│   │   ├── build.gradle.kts                  [App module Gradle config (dependencies, SDK versions)]
│   │   └── 📁 **src/**
│   │       ├── 📁 **debug/**
│   │       │   ├── AndroidManifest.xml       [Debug-specific manifest overrides]
│   │       │   └── google-services.json      [Firebase config for debug]
│   │       ├── 📁 **profile/**
│   │       │   └── AndroidManifest.xml       [Profile-specific manifest]
│   │       ├── 📁 **main/**
│   │       │   ├── AndroidManifest.xml       [Main Android manifest with permissions, services, activities]
│   │       │   ├── google-services.json      [Firebase config for production]
│   │       │   └── 📁 **res/**               [Android resources: layouts, drawables, strings, colors]
│   │       └── 📁 **generated/**             [Auto-generated build files]
│   │
│   └── 📁 **build/** [Generated build artifacts]
│
├── 📁 **ios/** → iOS Native Code & Build Configuration
│   ├── Runner.xcodeproj/                     [Xcode project file]
│   ├── Runner.xcworkspace/                   [Xcode workspace (for CocoaPods)]
│   ├── 📁 **Runner/**
│   │   ├── GeneratedPluginRegistrant.swift
│   │   ├── GeneratedPluginRegistrant.h
│   │   ├── Info.plist                        [iOS app configuration (permissions, background modes)]
│   │   └── **/*.swift                        [Additional Swift files if any]
│   ├── 📁 **RunnerTests/**                   [iOS unit tests]
│   └── 📁 **Flutter/**                       [Flutter iOS integration files]
│
├── 📁 **windows/** → Windows Desktop App
│   ├── CMakeLists.txt                        [CMake build config for Windows]
│   ├── 📁 **flutter/**                       [Flutter Windows integration]
│   ├── 📁 **runner/**                        [Windows app runner/entry point]
│   └── 📁 **build/** [Generated build artifacts]
│
├── 📁 **linux/** → Linux Desktop App
│   ├── CMakeLists.txt                        [CMake build config for Linux]
│   ├── 📁 **flutter/**                       [Flutter Linux integration]
│   ├── 📁 **runner/**                        [Linux app runner/entry point]
│   └── 📁 **build/** [Generated build artifacts]
│
├── 📁 **macos/** → macOS Desktop App
│   ├── Runner.xcodeproj/                     [Xcode project for macOS]
│   ├── Runner.xcworkspace/                   [Xcode workspace]
│   ├── 📁 **Runner/**
│   │   ├── Info.plist
│   │   └── **/*.swift
│   ├── 📁 **RunnerTests/**
│   └── 📁 **Flutter/**
│
├── 📁 **web/** → Web Platform
│   ├── index.html                            [Web app HTML entry point]
│   ├── manifest.json                         [Web app manifest (PWA config)]
│   └── 📁 **icons/**                         [Web app icons for different sizes]
│
├── 📁 **assets/** → App Assets
│   ├── 📁 **images/**                        [Image assets (PNG, JPG, SVG)]
│   │   └── location.png                      [App logo/icon image]
│   └── 📁 **lottie/**                        [Lottie animation JSON files]
│
├── 📁 **test/** → Unit & Widget Tests
│   └── widget_test.dart                      [Widget smoke test (wraps app with ProviderScope, asserts splash)]
│
├── 📁 **build/** → Generated Build Artifacts
│   ├── 📁 **app/**                           [Android app build outputs]
│   ├── 📁 **cloud_firestore/**               [Plugin build artifacts]
│   ├── 📁 **firebase_auth/**                 [Plugin build artifacts]
│   ├── 📁 **firebase_core/**                 [Plugin build artifacts]
│   ├── 📁 **flutter_local_notifications/**
│   ├── 📁 **geolocator_android/**
│   ├── 📁 **google_maps_flutter_android/**
│   ├── 📁 **permission_handler_android/**
│   ├── 📁 **geocoding_android/**
│   ├── 📁 **path_provider_android/**
│   ├── 📁 **shared_preferences_android/**
│   └── ... [other plugin build directories]
│
├── 📁 **.dart_tool/** → Dart Tool Cache
│   └── [Auto-generated, git ignored]
│
├── 📁 **.git/** → Git Repository
│   └── [Version control metadata]
│
├── 📄 **.gitignore** → Git Ignore Rules
│
├── 📄 **.flutter-plugins** → Flutter Plugin Registry
│
└── 📄 **.flutter-plugins-dependencies** → Plugin Dependencies

```

---

## Key Directories Explained

### **lib/ - Main Application**

- **models/**: Data classes (LocationModel, ReminderModel)
- **providers/**: Riverpod state management providers
- **services/**: Core business logic and integrations
  - `GeofenceService`: Monitors position stream, validates entries, triggers alerts
  - `FirestoreService`: Persists data to Firebase, includes immediate trigger logic
  - `LocationService`: GPS positioning and permission handling
  - `NotificationService`: Local notification delivery
  - `AuthService`: Firebase authentication
- **screens/**: 16 UI screens for the complete user journey
- **theme/**: App styling and colors
- **utils/**: Constants and helper functions
- **widgets/**: Reusable UI components

### **android/ - Android Configuration**

- `build.gradle.kts`: Gradle build configuration
- `app/src/main/AndroidManifest.xml`: Includes permissions (LOCATION, FOREGROUND_SERVICE, WAKE_LOCK)
- `app/src/main/google-services.json`: Firebase configuration

### **assets/ - Static Assets**

- **images/**: App logo and graphics (location.png)
- **lottie/**: Animation files

### **test/ - Testing**

- Smoke test validating app initialization

---

## Core Feature Architecture

### **Geofence & Alert System**

```
LocationService (GPS Stream, 5m filter)
    ↓
GeofenceService (monitors position updates)
    ↓
Distance Check (Geolocator.distanceBetween)
    ↓
Cooldown Check (2-min per reminder)
    ↓
Trigger Alert (Notification + Firestore save)
    ↓
NotificationService (display to user)
```

### **Immediate Trigger on Add**

```
FirestoreService.addReminder()
    ↓
Get current device position
    ↓
Check distance to location
    ↓
If within radius → trigger alert immediately
```

### **Firebase Structure**

```
users/{uid}/
  ├── locations/
  │   └── {locationId}/reminders/{reminderId}
  └── triggered_alerts/{alertId}
```

---

## Important Files to Know

| File                                       | Purpose                                |
| ------------------------------------------ | -------------------------------------- |
| `lib/main.dart`                            | App entry point                        |
| `lib/app.dart`                             | Root MaterialApp + GeofenceInitializer |
| `lib/services/geofence_service.dart`       | Core geofence monitoring logic         |
| `lib/services/firestore_service.dart`      | Firebase CRUD + immediate trigger      |
| `lib/screens/home_map_screen.dart`         | Main map UI with reminders             |
| `lib/screens/alerts_screen.dart`           | My Alerts display (Firestore stream)   |
| `android/app/src/main/AndroidManifest.xml` | Android permissions & config           |
| `pubspec.yaml`                             | Flutter dependencies                   |

---

## Build Artifacts (Generated)

- `build/`: Compiled app outputs, generated Dart code, plugin artifacts
- `.dart_tool/`: Dart compiler cache
- `pubspec.lock`: Locked versions of all dependencies

---

## Documentation Files

All `.md` files in the root document various aspects:

- Setup & configuration (SETUP_GUIDE, FIREBASE_SETUP_GUIDE, FLUTTER_ENGINE_FIX)
- Build troubleshooting (BUILD_SUCCESS_GUIDE, GRADLE_FIX_SUMMARY)
- Feature documentation (BEAUTIFUL_UI_FEATURES, DELIVERY_SUMMARY)
- Current status (STATUS_REPORT, REMAINING_WORK)
