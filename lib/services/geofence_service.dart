import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/location_model.dart';
import 'location_service.dart';
import 'notification_service.dart';
import 'firestore_service.dart';

/// Geofence Service for monitoring location-based triggers
class GeofenceService {
  final LocationService _locationService = LocationService();
  final NotificationService _notificationService = NotificationService();
  final FirestoreService _firestoreService = FirestoreService();

  StreamSubscription<Position>? _positionSubscription;
  List<LocationModel> _monitoredLocations = [];
  final Map<String, bool> _isInsideGeofence = {};
  final Map<String, DateTime> _lastTriggered = {};

  /// Cooldown duration to avoid duplicate triggers for the same reminder
  final Duration _triggerCooldown = const Duration(minutes: 2);

  bool _isMonitoring = false;

  /// Start monitoring geofences
  Future<void> startMonitoring(List<LocationModel> locations) async {
    // If already monitoring, just update the locations list and return.
    if (_isMonitoring) {
      _monitoredLocations = locations;
      return;
    }

    _monitoredLocations = locations;
    _isMonitoring = true;

    // Initialize notification service
    await _notificationService.initialize();
    // Request notification permission (iOS/Android 13+)
    try {
      await _notificationService.requestPermission();
    } catch (e) {
      print('Notification permission request failed: $e');
    }

    // Request background location permission (Android) if available
    try {
      await _locationService.requestBackgroundLocationPermission();
    } catch (e) {
      print('Background location permission request failed: $e');
    }

    // Start listening to position updates
    _positionSubscription = _locationService.getPositionStream().listen(
      _onPositionChanged,
      onError: (error) {
        print('Position stream error: $error');
      },
    );
  }

  /// Stop monitoring geofences
  void stopMonitoring() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _isMonitoring = false;
    _monitoredLocations.clear();
    _isInsideGeofence.clear();
  }

  /// Update monitored locations
  void updateLocations(List<LocationModel> locations) {
    _monitoredLocations = locations;
  }

  /// Handle position changes
  Future<void> _onPositionChanged(Position position) async {
    for (final location in _monitoredLocations) {
      if (!location.isActive) continue;

      final isInside = _locationService.isWithinGeofence(
        position,
        location.latitude,
        location.longitude,
        location.radius,
      );

      final wasInside = _isInsideGeofence[location.id] ?? false;

      // Check for entry
      if (isInside && !wasInside) {
        await _onGeofenceEnter(location, position);
        _isInsideGeofence[location.id] = true;
      }
      // Check for exit
      else if (!isInside && wasInside) {
        await _onGeofenceExit(location);
        _isInsideGeofence[location.id] = false;
      }
    }
  }

  /// Handle geofence entry
  Future<void> _onGeofenceEnter(
    LocationModel location,
    Position position,
  ) async {
    print('Entered geofence: ${location.name}');

    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isEmpty) return;

    // Get active reminders for this location
    final reminders = await _firestoreService.getActiveReminders(
      userId,
      location.id,
    );

    if (reminders.isEmpty) return;

    // Double-check distance accuracy using Geolocator.distanceBetween
    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      location.latitude,
      location.longitude,
    );

    if (distance > location.radius) {
      // Not actually within radius according to distanceBetween, skip trigger
      print('Distance check failed: $distance > ${location.radius}');
      return;
    }

    // Get today's date in normalized form (YYYY-MM-DD)
    final now = DateTime.now();
    final todayString = _formatDateString(now);

    // Filter reminders to trigger and collect notification titles
    final remindersToTrigger =
        <String, String>{}; // reminderId -> reminderTitle
    final now2 = DateTime.now();

    for (final reminder in reminders) {
      // Skip if already triggered today (check using lastTriggeredDate)
      if (reminder.lastTriggeredDate == todayString) {
        print('Reminder ${reminder.id} already triggered today. Skipping.');
        continue;
      }

      // Check cooldown (2 minutes)
      final last = _lastTriggered[reminder.id];
      if (last != null && now2.difference(last) < _triggerCooldown) {
        print('Skipping reminder ${reminder.id} due to cooldown');
        continue;
      }

      // If reminder has a specific date, only trigger on that date
      if (reminder.reminderDate != null) {
        final reminderDay = DateTime(
          reminder.reminderDate!.year,
          reminder.reminderDate!.month,
          reminder.reminderDate!.day,
        );
        final today = DateTime(now.year, now.month, now.day);

        if (today != reminderDay) {
          print(
            'Reminder ${reminder.id} is not for today (is for ${_formatDateString(reminderDay)}). Skipping trigger.',
          );
          continue;
        }
      }

      // This reminder should trigger
      remindersToTrigger[reminder.id] = reminder.title;
    }

    if (remindersToTrigger.isEmpty) {
      print('No reminders to trigger for location: ${location.name}');
      return;
    }

    // Show single notification with all triggered reminder titles
    await _notificationService.showLocationReminderNotification(
      locationName: location.name,
      reminders: remindersToTrigger.values.toList(),
      triggerType: 'enter',
    );

    // Mark each reminder as triggered
    for (final reminderId in remindersToTrigger.keys) {
      await _firestoreService.markReminderTriggered(
        userId,
        location.id,
        reminderId,
        todayString,
      );
      await _firestoreService.saveTriggeredAlert(
        userId: userId,
        reminderId: reminderId,
        reminderTitle: remindersToTrigger[reminderId]!,
        locationId: location.id,
        locationName: location.name,
      );

      // Update last triggered timestamp for this reminder
      _lastTriggered[reminderId] = DateTime.now();
    }

    // Save notification history
    await _firestoreService.saveNotificationHistory(
      NotificationHistoryModel(
        id: '',
        userId: userId,
        locationId: location.id,
        locationName: location.name,
        reminderTitles: remindersToTrigger.values.toList(),
        triggeredAt: DateTime.now(),
        triggerType: 'enter',
      ),
    );

    // Immediately mark location as visited after successful trigger
    // This ensures the location disappears from active lists right after the notification
    print(
      'About to mark location ${location.name} (${location.id}) as visited',
    );
    // Add a small delay to ensure all Firestore operations complete
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      await _firestoreService.markLocationAsVisited(userId, location.id);
      print('Successfully marked location ${location.name} as visited');
    } catch (e) {
      print('Error marking location as visited after arrival: $e');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  /// Helper to format date as YYYY-MM-DD string
  String _formatDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Handle geofence exit
  Future<void> _onGeofenceExit(LocationModel location) async {
    print('Exited geofence: ${location.name}');

    // Optionally, you can also trigger notifications on exit
    // For now, we'll just log it
  }

  /// Check current status for a location
  bool isInsideGeofence(String locationId) {
    return _isInsideGeofence[locationId] ?? false;
  }

  /// Check if monitoring is active
  bool get isMonitoring => _isMonitoring;

  /// Test notification for a location
  Future<void> testNotification(LocationModel location) async {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isEmpty) return;

    // Get active reminders for this location
    final reminders = await _firestoreService.getActiveReminders(
      userId,
      location.id,
    );

    if (reminders.isEmpty) {
      await _notificationService.showTestNotification(
        locationName: location.name,
        reminders: ['No active reminders'],
      );
      return;
    }

    // Show test notification
    await _notificationService.showTestNotification(
      locationName: location.name,
      reminders: reminders.map((r) => r.title).toList(),
    );
  }
}
