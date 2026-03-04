# GeoRemind - Geo-Triggered Personal Reminder System

A beautiful Flutter mobile app that provides smart location-based reminders. Get notified automatically when you enter or exit saved locations.

## 🎯 Features

- **Smart Location Reminders**: Set reminders that trigger when you arrive at or leave specific locations
- **Multiple Reminders per Location**: Add unlimited reminders for each saved location
- **Interactive Google Maps**: View all your saved locations on an interactive map with geofence radius visualization
- **Beautiful Material 3 UI**: Modern, minimal design with smooth animations and transitions
- **Dark Mode Support**: Automatically adapts to your system theme preference
- **Push Notifications**: Get instant notifications when entering geofenced areas
- **Firebase Integration**: Secure authentication and cloud data storage
- **Notification History**: View all past triggered reminders

## 📱 Screenshots

The app includes:
- Animated splash screen
- 3-slide onboarding experience
- Login/Signup with email or guest access
- Full-screen Google Maps with location markers
- Add location with radius preview
- Location details with reminder management
- Notifications center
- Settings with permissions management

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / Xcode for mobile development
- Firebase account (for backend)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd geofence-service
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   
   For Android:
   - Add your `google-services.json` to `android/app/`
   
   For iOS:
   - Add your `GoogleService-Info.plist` to `ios/Runner/`

4. **Configure Google Maps**
   
   For Android:
   - Add your Google Maps API key to `android/app/src/main/AndroidManifest.xml`:
     ```xml
     <meta-data
         android:name="com.google.android.geo.API_KEY"
         android:value="YOUR_API_KEY_HERE"/>
     ```
   
   For iOS:
   - Add your Google Maps API key to `ios/Runner/AppDelegate.swift`:
     ```swift
     GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
     ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # App configuration and routing
├── models/                   # Data models
│   ├── location_model.dart
│   └── reminder_model.dart
├── services/                 # Business logic services
│   ├── firestore_service.dart
│   ├── geofence_service.dart
│   ├── notification_service.dart
│   └── location_service.dart
├── providers/                # State management (Riverpod)
│   ├── location_provider.dart
│   └── reminder_provider.dart
├── screens/                  # UI screens
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── login_screen.dart
│   ├── home_map_screen.dart
│   ├── add_location_screen.dart
│   ├── location_details_screen.dart
│   ├── notifications_screen.dart
│   └── settings_screen.dart
├── widgets/                  # Reusable widgets
│   ├── reminder_card.dart
│   ├── location_card.dart
│   ├── custom_button.dart
│   └── input_field.dart
├── theme/                    # App theming
│   └── app_theme.dart
└── utils/                    # Utilities and constants
    ├── constants.dart
    └── helpers.dart
```

## 🎨 UI/UX Features

- **Material 3 Design**: Modern, clean interface following Material Design 3 guidelines
- **Smooth Animations**: Page transitions, FAB animations, and micro-interactions
- **Glassmorphism**: Beautiful frosted glass effects for modals and dialogs
- **Gradient Accents**: Eye-catching gradient backgrounds and buttons
- **Responsive Layout**: Optimized for various screen sizes
- **Dark Mode**: Full dark theme support

## 🔧 Configuration

### Geofence Settings

Adjust geofence parameters in `lib/utils/constants.dart`:
```dart
static const double defaultGeofenceRadius = 100.0; // meters
static const double minGeofenceRadius = 50.0;
static const double maxGeofenceRadius = 500.0;
```

### Theme Customization

Modify colors and styles in `lib/theme/app_theme.dart` and `lib/utils/constants.dart`.

## 📦 Dependencies

- **google_maps_flutter**: Interactive maps
- **geolocator**: Location tracking
- **geocoding**: Address lookup
- **flutter_local_notifications**: Push notifications
- **firebase_core, firebase_auth, cloud_firestore**: Backend services
- **flutter_riverpod**: State management
- **lottie**: Animations (optional)
- **permission_handler**: Permission management
- **intl**: Date formatting
- **uuid**: Unique ID generation

## 🔐 Permissions Required

### Android
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`
- `ACCESS_BACKGROUND_LOCATION` (for geofence monitoring)
- `POST_NOTIFICATIONS` (Android 13+)

### iOS
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription`

## 🐛 Troubleshooting

### Firebase not initialized
If you see Firebase errors, ensure you've:
1. Added Firebase configuration files
2. Enabled required Firebase services in console
3. Set up Firestore rules

### Google Maps not showing
1. Verify API key is correct
2. Enable Maps SDK for Android/iOS in Google Cloud Console
3. Check billing is enabled for your Google Cloud project

### Notifications not working
1. Request notification permissions in app
2. Check device notification settings
3. Verify Firebase Cloud Messaging is configured

## 📝 Notes

- This is a UI-focused implementation. Some features require Firebase backend configuration.
- For production use, implement proper Firebase security rules.
- Add error handling and analytics as needed.
- Consider implementing background location tracking with proper battery optimization.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is created for educational and demonstration purposes.

## 👨‍💻 Developer

Built with ❤️ using Flutter

---

**Happy Coding! 🚀**
