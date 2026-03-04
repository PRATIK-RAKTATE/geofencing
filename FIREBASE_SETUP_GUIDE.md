# 🔥 Complete Firebase Setup Guide for Geo-Triggered Reminder App

## ✅ What's Already Done
- ✅ Google Services plugin enabled in `android/app/build.gradle.kts`
- ✅ Firebase options file created (`lib/firebase_options.dart`)
- ✅ Main.dart updated with proper Firebase initialization
- ✅ Firestore service updated with user-based structure
- ✅ All providers updated to pass userId parameters
- ✅ Secure Firestore rules created

## 🚀 Step-by-Step Setup

### 1. Firebase Console Setup
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing
3. Add Android app with package name: `com.example.google_reminder`
4. Download `google-services.json` and place in `android/app/`
5. Enable Authentication → Sign-in method → Email/Password
6. Create Firestore database in production mode
7. Copy the Firestore rules from `firestore.rules` file

### 2. Update Firebase Options
Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase config:

```dart
// Get these values from your Firebase project settings
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ACTUAL_API_KEY',
  appId: 'YOUR_ACTUAL_APP_ID',
  messagingSenderId: 'YOUR_ACTUAL_SENDER_ID',
  projectId: 'YOUR_ACTUAL_PROJECT_ID',
  storageBucket: 'YOUR_ACTUAL_STORAGE_BUCKET',
);
```

### 3. Firestore Security Rules
Copy the rules from `firestore.rules` to Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. Test the Setup

#### A. Authentication Test
1. Run the app: `flutter run`
2. Navigate to login screen
3. Create a new account or sign in
4. Verify you can access the map screen

#### B. Location Saving Test
1. On map screen, tap "Add Location"
2. Tap on map to select location
3. Enter location name (e.g., "Home")
4. Set radius (50-1000m)
5. Add reminders (e.g., "Buy groceries")
6. Tap "Save Location"
7. Verify marker appears on map
8. Check Firestore console for saved data

#### C. Notification Test
1. Move device/emulator near saved location
2. Verify notification appears
3. Check notification history in app

### 5. Data Structure
Your Firestore will have this structure:
```
users/
  {userId}/
    locations/
      {locationId}/
        name: "Home"
        latitude: 37.7749
        longitude: -122.4194
        radius: 100
        userId: "user123"
        createdAt: timestamp
        reminderCount: 2
    locations/
      {locationId}/
        reminders/
          {reminderId}/
            title: "Buy groceries"
            locationId: "loc123"
            createdAt: timestamp
            isActive: true
    notifications/
      {notificationId}/
        locationId: "loc123"
        locationName: "Home"
        reminderTitles: ["Buy groceries"]
        triggeredAt: timestamp
        triggerType: "enter"
        userId: "user123"
```

### 6. Common Issues & Solutions

#### Issue: "Firebase not initialized"
**Solution:** Ensure `google-services.json` is in `android/app/` and Google Services plugin is enabled.

#### Issue: "Permission denied"
**Solution:** Check Firestore rules and ensure user is authenticated.

#### Issue: "Location not saving"
**Solution:** 
1. Check if user is logged in
2. Verify Firestore rules allow writes
3. Check console for error messages

#### Issue: "Notifications not working"
**Solution:**
1. Check notification permissions
2. Verify location permissions
3. Test with `NotificationService().showTestNotification()`

### 7. Production Checklist
- [ ] Replace placeholder Firebase options with real values
- [ ] Set up proper Firestore rules
- [ ] Test authentication flow
- [ ] Test location saving
- [ ] Test notification triggering
- [ ] Test on real device
- [ ] Configure release signing

### 8. Next Steps
1. **Replace Firebase Options:** Update `lib/firebase_options.dart` with your real Firebase config
2. **Test Authentication:** Create test users and verify login flow
3. **Test Location Saving:** Add locations and verify they appear in Firestore
4. **Test Notifications:** Move near saved locations to trigger notifications
5. **Deploy Rules:** Copy Firestore rules to Firebase Console

## 🎯 Expected Behavior
1. User logs in → Map screen opens
2. User taps "Add Location" → Map selection screen
3. User selects location, sets radius, adds reminders → Saves to Firestore
4. Marker appears on map with geofence circle
5. When user enters geofence → Notification triggers
6. Notification history saved to Firestore

## 🔧 Troubleshooting
If you encounter issues:
1. Check Firebase Console for errors
2. Verify `google-services.json` is correct
3. Ensure all permissions are granted
4. Check Flutter console for error messages
5. Verify Firestore rules match the data structure

Your app should now have complete Firebase integration with authentication, location saving, and notifications working!
