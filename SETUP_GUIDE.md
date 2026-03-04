# 🚀 Setup Guide - GeoRemind App

This guide will help you configure Firebase and Google Maps for your GeoRemind app.

## 📋 Prerequisites

Before starting, make sure you have:
- ✅ Flutter SDK installed (3.9.2+)
- ✅ Android Studio or Xcode installed
- ✅ A Google account
- ✅ A Firebase account

---

## 🔥 Firebase Setup

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `GeoRemind` (or your preferred name)
4. Disable Google Analytics (optional)
5. Click "Create project"

### Step 2: Add Android App

1. In Firebase Console, click "Add app" → Android icon
2. Enter package name: `com.example.google_reminder` (match with your `build.gradle`)
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json`

**Important Android Configuration:**

Add to `android/app/build.gradle`:
```gradle
plugins {
    id "com.android.application"
    id "com.google.gms.google-services"  // Add this line
}
```

Add to `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'  // Add this
    }
}
```

### Step 3: Add iOS App

1. In Firebase Console, click "Add app" → iOS icon
2. Enter bundle ID: `com.example.googleReminder` (match with Xcode)
3. Download `GoogleService-Info.plist`
4. Open Xcode: `open ios/Runner.xcworkspace`
5. Drag `GoogleService-Info.plist` into Runner folder
6. Ensure "Copy items if needed" is checked

### Step 4: Enable Firebase Services

In Firebase Console, enable:

**Authentication:**
1. Go to Authentication → Sign-in method
2. Enable "Email/Password"
3. Enable "Anonymous" (for guest login)

**Cloud Firestore:**
1. Go to Firestore Database → Create database
2. Start in "Test mode" (for development)
3. Choose a region close to your users

**Firestore Security Rules (for testing):**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**⚠️ Important:** Update these rules for production!

---

## 🗺️ Google Maps Setup

### Step 1: Enable Google Maps API

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to "APIs & Services" → "Library"
4. Enable these APIs:
   - **Maps SDK for Android**
   - **Maps SDK for iOS**
   - **Geocoding API**
   - **Places API** (optional, for autocomplete)

### Step 2: Create API Key

1. Go to "APIs & Services" → "Credentials"
2. Click "Create Credentials" → "API Key"
3. Copy the API key
4. Click "Restrict Key" (recommended)

**Recommended restrictions:**
- Application restrictions: None (for development)
- API restrictions: Select the enabled APIs above

### Step 3: Configure Android

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
    <application ...>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="YOUR_API_KEY_HERE"/>
        
        <!-- Add this for better location accuracy -->
        <uses-library
            android:name="org.apache.http.legacy"
            android:required="false"/>
    </application>

    <!-- Add these permissions -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
</manifest>
```

### Step 4: Configure iOS

1. Open `ios/Runner/AppDelegate.swift`

2. Add at the top:
```swift
import GoogleMaps
```

3. Add inside `didFinishLaunchingWithOptions`:
```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

4. Edit `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs your location to send reminders when you arrive at saved places</string>

<key>NSLocationAlwaysUsageDescription</key>
<string>This app needs background location access to monitor geofences</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs your location to send location-based reminders</string>

<key>io.flutter.embedded_views_preview</key>
<true/>
```

---

## 🔔 Notification Setup

### Android

Already configured! The app will request permission at runtime.

### iOS

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner → Signing & Capabilities
3. Click "+ Capability"
4. Add "Push Notifications"
5. Add "Background Modes"
6. Check "Location updates" and "Remote notifications"

---

## 🧪 Testing the App

### Step 1: Install Dependencies

```bash
cd geofence-service
flutter pub get
```

### Step 2: Run the App

For Android:
```bash
flutter run
```

For iOS:
```bash
cd ios
pod install
cd ..
flutter run
```

### Step 3: Test Features

1. **Onboarding**: Swipe through 3 slides
2. **Login**: Create account or use guest mode
3. **Permissions**: Grant location and notification permissions
4. **Add Location**: 
   - Tap the "+" button
   - Select location on map
   - Add location name and reminders
   - Adjust radius slider
   - Save
5. **Test Notification**: 
   - Go to location details
   - Tap "Test Notification"
6. **Geofence**: 
   - Physically visit the location
   - Or use location spoofing tools for testing

---

## 🐛 Common Issues & Solutions

### Issue: Firebase not initialized
**Solution:**
- Verify `google-services.json` / `GoogleService-Info.plist` are in correct locations
- Run `flutter clean` and `flutter pub get`

### Issue: Google Maps shows blank
**Solution:**
- Check API key is correct
- Verify APIs are enabled in Cloud Console
- Check billing is enabled (Google requires it even for free tier)
- Clear app data and reinstall

### Issue: Notifications not working
**Solution:**
- Grant notification permission in Settings
- Check device is not in "Do Not Disturb" mode
- For iOS, verify Push Notifications capability is added

### Issue: Location not updating
**Solution:**
- Grant location permission
- Enable "Location Services" in device settings
- For iOS, select "Always Allow" for location permission

### Issue: Build errors
**Solution:**
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter run
```

---

## 📱 Building for Production

### Android

1. Update `android/app/build.gradle`:
```gradle
signingConfigs {
    release {
        // Add your keystore config
    }
}
```

2. Build:
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS

1. Open in Xcode
2. Update signing team
3. Archive and upload to TestFlight/App Store

---

## 🎨 Customization

### Change App Name

**Android:** `android/app/src/main/AndroidManifest.xml`
```xml
<application android:label="YourAppName">
```

**iOS:** `ios/Runner/Info.plist`
```xml
<key>CFBundleName</key>
<string>YourAppName</string>
```

### Change App Icon

1. Add your icon to `assets/images/app_icon.png`
2. Use [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) package
3. Run: `flutter pub run flutter_launcher_icons`

### Change Colors

Edit `lib/utils/constants.dart` and `lib/theme/app_theme.dart`

---

## 📚 Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Flutter Setup](https://firebase.google.com/docs/flutter/setup)
- [Google Maps Flutter Plugin](https://pub.dev/packages/google_maps_flutter)
- [Flutter Riverpod](https://riverpod.dev/)

---

## 💡 Tips

1. **Development**: Use Firebase emulators for offline testing
2. **Testing**: Use Android Studio's location emulator to simulate movement
3. **Performance**: Monitor battery usage when implementing background location
4. **Security**: Always update Firestore rules before production
5. **UX**: Test geofence radius - too small = missed triggers, too large = early triggers

---

## 🆘 Need Help?

If you encounter issues:
1. Check Flutter doctor: `flutter doctor`
2. Clear cache: `flutter clean`
3. Update dependencies: `flutter pub upgrade`
4. Check logs: `flutter logs`

---

**Happy Building! 🎉**

