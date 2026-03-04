# Custom Notification Sounds

This directory contains custom sound files for GeoRemind notifications.

## Required Files

1. **alert_sound.wav** or **alert_sound.mp3** (Android)

   - Place a 1-10 second alert/notification sound here
   - Format: WAV or MP3
   - Recommended: 128-192 kbps bitrate for MP3

2. **alert_sound.aiff** (iOS)
   - Place the same sound in AIFF format for iOS
   - iOS requires AIFF format for custom notification sounds

## Setup Instructions

1. Add your custom sound files:

   ```
   assets/sounds/alert_sound.wav    (for Android)
   assets/sounds/alert_sound.aiff   (for iOS)
   ```

2. The sound is automatically referenced in:
   - `lib/services/notification_service.dart` → `RawResourceAndroidNotificationSound('alert_sound')`
   - iOS configuration in `DarwinNotificationDetails`

## Quick Solution

For quick testing, you can:

- Use system default by removing `sound:` parameter from notification details
- Or use any free notification sound from resources like:
  - Freesound.org
  - Zapsplat.com
  - Your own recording

## Example: Adding Sound

1. Download a notification sound (e.g., `notification_alert.wav`)
2. Place it in `assets/sounds/alert_sound.wav`
3. Update `pubspec.yaml` if needed (usually auto-detected)
4. The notification service will automatically use it
