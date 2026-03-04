# 📁 Project Structure - GeoRemind

Complete file structure of the GeoRemind Flutter application.

```
geofence-service/
│
├── 📱 android/                          # Android native files
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── AndroidManifest.xml      # ⚙️ Add permissions & API key here
│   │   │   └── kotlin/
│   │   ├── build.gradle.kts             # Android app configuration
│   │   └── google-services.json         # 🔥 Firebase config (add this)
│   └── build.gradle.kts
│
├── 🍎 ios/                              # iOS native files
│   ├── Runner/
│   │   ├── AppDelegate.swift            # ⚙️ Add Google Maps key here
│   │   ├── Info.plist                   # iOS permissions & config
│   │   └── GoogleService-Info.plist     # 🔥 Firebase config (add this)
│   └── Runner.xcworkspace
│
├── 📦 lib/                              # Main Flutter code
│   │
│   ├── 🎯 main.dart                     # App entry point
│   ├── 🎨 app.dart                      # App configuration & routing
│   │
│   ├── 📊 models/                       # Data models
│   │   ├── location_model.dart          # Location + NotificationHistory models
│   │   └── reminder_model.dart          # Reminder model
│   │
│   ├── 🔧 services/                     # Business logic services
│   │   ├── firestore_service.dart       # Database operations
│   │   ├── geofence_service.dart        # Geofence monitoring
│   │   ├── notification_service.dart    # Push notifications
│   │   └── location_service.dart        # GPS & location tracking
│   │
│   ├── 🗂️ providers/                    # State management (Riverpod)
│   │   ├── location_provider.dart       # Location state & operations
│   │   └── reminder_provider.dart       # Reminder state & operations
│   │
│   ├── 📱 screens/                      # UI screens
│   │   ├── splash_screen.dart           # ✨ Animated splash screen
│   │   ├── onboarding_screen.dart       # 📖 3-slide onboarding
│   │   ├── login_screen.dart            # 🔐 Login/Signup screen
│   │   ├── home_map_screen.dart         # 🗺️ Main map with locations
│   │   ├── add_location_screen.dart     # ➕ Add location with radius
│   │   ├── location_details_screen.dart # 📍 Location details & reminders
│   │   ├── notifications_screen.dart    # 🔔 Notification history
│   │   └── settings_screen.dart         # ⚙️ Settings & permissions
│   │
│   ├── 🧩 widgets/                      # Reusable UI components
│   │   ├── reminder_card.dart           # Reminder display card
│   │   ├── location_card.dart           # Location display card
│   │   ├── custom_button.dart           # Custom button styles
│   │   └── input_field.dart             # Custom input fields
│   │
│   ├── 🎨 theme/                        # App theming
│   │   └── app_theme.dart               # Material 3 light/dark themes
│   │
│   └── 🛠️ utils/                        # Utilities & constants
│       ├── constants.dart               # App constants & colors
│       └── helpers.dart                 # Helper functions & extensions
│
├── 🖼️ assets/                           # Static assets
│   ├── images/                          # Images (app icon, etc.)
│   └── lottie/                          # Lottie animations (optional)
│
├── 🧪 test/                             # Unit & widget tests
│   └── widget_test.dart
│
├── 📄 Configuration Files
├── pubspec.yaml                         # Dependencies & assets
├── pubspec.lock                         # Locked dependency versions
├── analysis_options.yaml                # Linter rules
├── README.md                            # Project documentation
├── SETUP_GUIDE.md                       # Setup instructions
└── PROJECT_STRUCTURE.md                 # This file

```

---

## 🔥 Key Files Explained

### Entry Point
- **`main.dart`**: Initializes Firebase, sets system UI, runs the app
- **`app.dart`**: Configures app theme, routes, and navigation

### Data Layer
- **`models/`**: Plain Dart classes representing data structures
  - Includes Firebase serialization methods
  - Includes model validation and copying

### Business Logic
- **`services/`**: Handles all external interactions
  - Firebase Firestore operations
  - Location tracking & geofencing
  - Push notifications
  - GPS & geocoding

### State Management
- **`providers/`**: Riverpod providers for reactive state
  - Location CRUD operations
  - Reminder management
  - User authentication state

### User Interface
- **`screens/`**: Full-page screens with routing
  - Each screen is a complete feature
  - Uses widgets from `widgets/` folder

- **`widgets/`**: Reusable UI components
  - Cards, buttons, inputs
  - Consistent design system

### Styling
- **`theme/`**: Material 3 theme configuration
  - Light and dark themes
  - Custom colors and typography
  
- **`utils/constants.dart`**: Design tokens
  - Colors, spacing, radius
  - Text styles
  - App constants

---

## 📂 Important Locations

### Add Firebase Config Files:
```
android/app/google-services.json          ← Add Android Firebase config
ios/Runner/GoogleService-Info.plist       ← Add iOS Firebase config
```

### Configure API Keys:
```
android/app/src/main/AndroidManifest.xml  ← Add Google Maps API key
ios/Runner/AppDelegate.swift              ← Add Google Maps API key
```

### Assets:
```
assets/images/                            ← App icons & images
assets/lottie/                            ← Lottie animation files
```

---

## 🎯 Key Features Location

| Feature | File |
|---------|------|
| 🗺️ Google Maps Integration | `screens/home_map_screen.dart` |
| 📍 Add Location | `screens/add_location_screen.dart` |
| 🔔 Geofence Monitoring | `services/geofence_service.dart` |
| 🔐 Authentication | `screens/login_screen.dart` |
| ✨ Splash Animation | `screens/splash_screen.dart` |
| 📖 Onboarding | `screens/onboarding_screen.dart` |
| ⚙️ Permissions | `screens/settings_screen.dart` |
| 🎨 Theme | `theme/app_theme.dart` |

---

## 🔄 Data Flow

```
User Action
    ↓
Screen (UI)
    ↓
Provider (State)
    ↓
Service (Logic)
    ↓
Model (Data)
    ↓
Firebase / Device
```

---

## 🎨 Design System

All design tokens are centralized in:
- **Colors**: `utils/constants.dart` → `AppColors`
- **Spacing**: `utils/constants.dart` → `AppSpacing`
- **Text Styles**: `utils/constants.dart` → `AppTextStyles`
- **Border Radius**: `utils/constants.dart` → `AppRadius`
- **Shadows**: `utils/constants.dart` → `AppShadows`

---

## 🔧 Customization Points

Want to change...

### Colors?
→ Edit `lib/utils/constants.dart` → `AppColors`

### App Name?
→ Edit `lib/utils/constants.dart` → `AppConstants.appName`

### Theme?
→ Edit `lib/theme/app_theme.dart`

### Routes?
→ Edit `lib/utils/constants.dart` → `AppConstants` (route names)
→ Edit `lib/app.dart` (route definitions)

### Geofence Radius?
→ Edit `lib/utils/constants.dart` → `AppConstants` (geofence settings)

---

## 📊 Dependencies by Category

### Core
- `flutter` - Framework
- `flutter_riverpod` - State management

### Firebase
- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database

### Location
- `google_maps_flutter` - Maps
- `geolocator` - GPS tracking
- `geocoding` - Address lookup

### Notifications
- `flutter_local_notifications` - Push notifications
- `permission_handler` - Permissions

### UI
- `lottie` - Animations (optional)
- `animated_bottom_navigation_bar` - Bottom nav

### Utils
- `intl` - Date formatting
- `uuid` - ID generation

---

## 🚀 Next Steps

1. ✅ Structure created
2. 📝 Add Firebase config files
3. 🔑 Add Google Maps API keys
4. 🧪 Run `flutter pub get`
5. ▶️ Run the app!

---

**Navigate confidently! 🎯**

