import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tzlib;

/// Notification Service for handling local notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialization settings
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - can be used for navigation
    print('Notification tapped: ${response.payload}');
  }

  /// Request notification permission
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Check if notification permission is granted
  Future<bool> hasPermission() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  /// Show a location reminder notification using default system sound
  Future<void> showLocationReminderNotification({
    required String locationName,
    required List<String> reminders,
    required String triggerType, // 'enter' or 'exit'
  }) async {
    if (!_initialized) await initialize();

    final title = triggerType == 'enter'
        ? '📍 Arrived at $locationName'
        : '🚶 Leaving $locationName';

    final body = reminders.length == 1
        ? reminders.first
        : '${reminders.length} reminders:\n${reminders.take(3).join('\n')}';

    print('Showing location reminder notification for: $locationName');
    print('Reminders: ${reminders.join(", ")}');

    // Android notification details with default system sound
    const androidDetails = AndroidNotificationDetails(
      'geofence_reminders',
      'Location Reminders',
      channelDescription: 'Notifications for location-based reminders',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
      playSound: true,
      // Using default system notification sound (no custom sound)
    );

    // iOS notification details with default system sound
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      // Using default system notification sound (no custom sound)
    );

    // Notification details
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Show notification
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
      payload: locationName,
    );

    print('Location reminder notification shown successfully');
  }

  /// Show an upcoming / early reminder notification (one-day-before style)
  /// This uses a distinct title/body and should be used only for early reminders
  /// (e.g. reminders scheduled for tomorrow). It does NOT imply arrival.
  Future<void> showUpcomingReminderNotification({
    required String locationName,
    required List<String> reminders,
  }) async {
    if (!_initialized) await initialize();

    final title = '🔔 Upcoming reminder at $locationName';

    final body = reminders.length == 1
        ? reminders.first
        : '${reminders.length} reminders:\n${reminders.take(3).join('\n')}';

    print('Showing upcoming reminder notification for: $locationName');
    print('Reminders: ${reminders.join(", ")}');

    // Android notification details with default system sound
    const androidDetails = AndroidNotificationDetails(
      'upcoming_date_reminders',
      'Upcoming Date Reminders',
      channelDescription: 'Notifications for upcoming date-based reminders',
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      (DateTime.now().millisecondsSinceEpoch % 100000) + 1,
      title,
      body,
      details,
      payload: locationName,
    );

    print('Upcoming reminder notification shown successfully');
  }

  /// Schedule a reminder notification one day before the reminder date using default system sound
  Future<void> scheduleDateReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime reminderDate,
  }) async {
    if (!_initialized) await initialize();

    try {
      // Calculate the notification time (one day before at 9:00 AM)
      final notificationDate = reminderDate.subtract(const Duration(days: 1));
      final notificationTime = DateTime(
        notificationDate.year,
        notificationDate.month,
        notificationDate.day,
        9, // 9:00 AM
        0,
      );

      // Only schedule if the time is in the future
      if (notificationTime.isBefore(DateTime.now())) {
        print(
          'Reminder date is in the past. Skipping notification scheduling.',
        );
        return;
      }

      print('Scheduling pre-day reminder: $title');
      print(
        'Reminder date: $reminderDate, notification time: $notificationTime',
      );

      // Android notification details with default system sound
      const androidDetails = AndroidNotificationDetails(
        'date_reminders',
        'Date Reminders',
        channelDescription: 'Notifications for date-based reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        // Using default system notification sound (no custom sound)
      );

      // iOS notification details with default system sound
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        // Using default system notification sound (no custom sound)
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Schedule the notification using timezone
      await _notifications.zonedSchedule(
        notificationId,
        title,
        body,
        tzlib.TZDateTime.from(notificationTime, tzlib.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('Pre-day reminder scheduled successfully for: $notificationTime');
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  /// Show a test notification
  Future<void> showTestNotification({
    required String locationName,
    required List<String> reminders,
  }) async {
    await showLocationReminderNotification(
      locationName: locationName,
      reminders: reminders,
      triggerType: 'enter',
    );
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Get pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
