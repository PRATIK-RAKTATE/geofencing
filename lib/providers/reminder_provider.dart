import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reminder_model.dart';
import '../models/location_model.dart';
import '../services/firestore_service.dart';
import 'location_provider.dart';

/// Reminders Stream Provider for a specific location
final remindersProvider = StreamProvider.family<List<ReminderModel>, String>((
  ref,
  locationId,
) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return Stream.value([]);

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getReminders(user.uid, locationId);
});

/// Visited Reminders Stream Provider for a specific visited location
final visitedRemindersProvider =
    StreamProvider.family<List<ReminderModel>, String>((ref, locationId) {
      final user = ref.watch(currentUserProvider).value;
      if (user == null) return Stream.value([]);

      final firestoreService = ref.watch(firestoreServiceProvider);
      return firestoreService.getVisitedReminders(user.uid, locationId);
    });

/// Notification History Provider
final notificationHistoryProvider =
    StreamProvider<List<NotificationHistoryModel>>((ref) {
      final user = ref.watch(currentUserProvider).value;

      if (user == null) {
        return Stream.value([]);
      }

      final firestoreService = ref.watch(firestoreServiceProvider);
      return firestoreService.getNotificationHistory(user.uid);
    });

/// Reminder Controller
class ReminderController extends StateNotifier<AsyncValue<void>> {
  ReminderController(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  /// Add a new reminder
  Future<String?> addReminder(String userId, ReminderModel reminder) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final reminderId = await firestoreService.addReminder(userId, reminder);

      state = const AsyncValue.data(null);
      return reminderId;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }

  /// Update a reminder
  Future<bool> updateReminder(
    String userId,
    String reminderId,
    ReminderModel reminder,
  ) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.updateReminder(userId, reminderId, reminder);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Delete a reminder
  Future<bool> deleteReminder(
    String userId,
    String reminderId,
    String locationId,
  ) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.deleteReminder(userId, reminderId, locationId);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Toggle reminder active status
  Future<bool> toggleReminderStatus(
    String userId,
    ReminderModel reminder,
  ) async {
    final updatedReminder = reminder.copyWith(isActive: !reminder.isActive);
    return await updateReminder(userId, reminder.id, updatedReminder);
  }
}

/// Reminder Controller Provider
final reminderControllerProvider =
    StateNotifierProvider<ReminderController, AsyncValue<void>>((ref) {
      return ReminderController(ref);
    });
