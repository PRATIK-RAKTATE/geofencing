import 'package:flutter/material.dart';
import '../models/reminder_model.dart';

enum ReminderStatus { upcoming, triggered, completed, missed }

extension ReminderStatusExtension on ReminderStatus {
  String get label {
    switch (this) {
      case ReminderStatus.upcoming:
        return 'Upcoming';
      case ReminderStatus.triggered:
        return 'Triggered';
      case ReminderStatus.completed:
        return 'Completed';
      case ReminderStatus.missed:
        return 'Missed';
    }
  }

  Color get color {
    switch (this) {
      case ReminderStatus.upcoming:
        return const Color(0xFFFACC15); // Yellow
      case ReminderStatus.triggered:
        return const Color(0xFF3B82F6); // Blue
      case ReminderStatus.completed:
        return const Color(0xFF22C55E); // Green
      case ReminderStatus.missed:
        return const Color(0xFFEF4444); // Red
    }
  }

  Color get textColor {
    switch (this) {
      case ReminderStatus.upcoming:
        return const Color(0xFF78350F); // Dark brown for yellow
      case ReminderStatus.triggered:
        return Colors.white;
      case ReminderStatus.completed:
        return Colors.white;
      case ReminderStatus.missed:
        return Colors.white;
    }
  }
}

/// Determines the status of a reminder based on its date and trigger history
ReminderStatus getReminderStatus(ReminderModel reminder) {
  if (!reminder.isActive) {
    // Inactive reminders don't show a status
    return ReminderStatus.upcoming;
  }

  final today = DateTime.now();
  final todayStr =
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  // Check if reminder has a specific date
  if (reminder.reminderDate != null) {
    final reminderDate = reminder.reminderDate!;
    final reminderDateStr =
        '${reminderDate.year}-${reminderDate.month.toString().padLeft(2, '0')}-${reminderDate.day.toString().padLeft(2, '0')}';

    // If reminder date is in the future
    if (reminderDateStr.compareTo(todayStr) > 0) {
      return ReminderStatus.upcoming;
    }

    // Reminder date is today or in the past
    if (reminderDateStr == todayStr) {
      // Check if it was triggered today
      if (reminder.lastTriggeredDate != null &&
          reminder.lastTriggeredDate == todayStr) {
        return ReminderStatus.triggered;
      }
      // If not triggered yet today, it's upcoming (will trigger when geofence is entered)
      return ReminderStatus.upcoming;
    }

    // Reminder date is in the past
    if (reminder.lastTriggeredDate != null) {
      // Was triggered at some point
      return ReminderStatus.completed;
    }

    // Was never triggered
    return ReminderStatus.missed;
  }

  // No specific date set - determine by trigger history
  if (reminder.lastTriggeredDate != null) {
    // If it was triggered today, show triggered
    if (reminder.lastTriggeredDate == todayStr) {
      return ReminderStatus.triggered;
    }
    // Otherwise it has been triggered in the past -> completed
    return ReminderStatus.completed;
  }

  // No trigger history and no date -> still upcoming
  return ReminderStatus.upcoming;
}
