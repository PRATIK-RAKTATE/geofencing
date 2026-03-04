import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';
import 'notification_service.dart';
import '../models/location_model.dart';
import '../models/reminder_model.dart';
// constants not required here; keep Firestore paths user-scoped

/// Firestore Service for database operations
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections - using user-based structure
  String _getUserLocationsPath(String userId) => 'users/$userId/locations';
  String _getUserVisitedLocationsPath(String userId) =>
      'users/$userId/visited_locations';
  String _getUserRemindersPath(String userId, String locationId) =>
      'users/$userId/locations/$locationId/reminders';
  String _getUserVisitedRemindersPath(String userId, String locationId) =>
      'users/$userId/visited_locations/$locationId/reminders';
  String _getUserNotificationsPath(String userId) =>
      'users/$userId/notifications';
  String _getUserTriggeredAlertsPath(String userId) =>
      'users/$userId/triggered_alerts';

  /// Get all locations for a user
  Stream<List<LocationModel>> getLocations(String userId) {
    return _firestore
        .collection(_getUserLocationsPath(userId))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('Loading locations for user: $userId');
          print('Found ${snapshot.docs.length} location documents');

          return snapshot.docs
              .map((doc) {
                final data = doc.data();
                print(
                  'Location: ${data['name']}, Status: ${data['status']}, Reminders: ${data['reminders']}',
                );

                final location = LocationModel.fromFirestore(doc);
                final locationWithUserId = location.copyWith(userId: userId);

                print(
                  'LocationModel reminders: ${locationWithUserId.reminders}',
                );
                return locationWithUserId;
              })
              .where(
                (location) => location.status != 'visited',
              ) // Filter out visited locations
              .toList();
        });
  }

  /// Get a single location
  Future<LocationModel?> getLocation(String userId, String locationId) async {
    final doc = await _firestore
        .collection(_getUserLocationsPath(userId))
        .doc(locationId)
        .get();

    if (doc.exists) {
      return LocationModel.fromFirestore(doc);
    }
    return null;
  }

  /// Add a new location with better error handling
  Future<String> addLocation(LocationModel location) async {
    try {
      // Verify user is authenticated
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not logged in");
      }

      print('Logged in user: ${user.uid}');
      print('Adding location: ${location.name}');
      print('Reminders to save: ${location.reminders}');

      // Add location to user's subcollection
      final docRef = await _firestore
          .collection(_getUserLocationsPath(user.uid))
          .add({
            'name': location.name,
            'address': location.address,
            'radius': location.radius,
            'latitude': location.latitude,
            'longitude': location.longitude,
            'reminders': location.reminders ?? [],
            'createdAt': FieldValue.serverTimestamp(),
          });

      print('Location added successfully with ID: ${docRef.id}');
      print('Saved reminders: ${location.reminders ?? []}');
      return docRef.id;
    } catch (e) {
      print('Firestore Add Error: $e');
      rethrow;
    }
  }

  /// Update a location
  Future<void> updateLocation(String locationId, LocationModel location) async {
    await _firestore
        .collection(_getUserLocationsPath(location.userId))
        .doc(locationId)
        .update(location.toMap());
  }

  /// Delete a location
  Future<void> deleteLocation(String userId, String locationId) async {
    // Delete all reminders for this location first
    final reminders = await _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .get();

    for (var doc in reminders.docs) {
      await doc.reference.delete();
    }

    // Delete the location
    await _firestore
        .collection(_getUserLocationsPath(userId))
        .doc(locationId)
        .delete();
  }

  /// Get all reminders for a location
  Stream<List<ReminderModel>> getReminders(String userId, String locationId) {
    return _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReminderModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get active reminders for a location
  Future<List<ReminderModel>> getActiveReminders(
    String userId,
    String locationId,
  ) async {
    final snapshot = await _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => ReminderModel.fromFirestore(doc))
        .toList();
  }

  /// Add a new reminder
  Future<String> addReminder(String userId, ReminderModel reminder) async {
    final docRef = await _firestore
        .collection(_getUserRemindersPath(userId, reminder.locationId))
        .add(reminder.toMap());

    // Update reminder count in location
    await _updateLocationReminderCount(userId, reminder.locationId);

    // If reminder has a date, schedule a notification for one day before
    if (reminder.reminderDate != null) {
      try {
        final notificationService = NotificationService();
        await notificationService.initialize();

        final loc = await getLocation(userId, reminder.locationId);
        if (loc != null) {
          // Always schedule the pre-day reminder (existing behavior)
          await notificationService.scheduleDateReminder(
            notificationId: docRef.id.hashCode,
            title: 'Reminder: ${reminder.title}',
            body:
                'You need to visit ${loc.name} tomorrow on ${_formatDate(reminder.reminderDate!)}',
            reminderDate: reminder.reminderDate!,
          );

          // If reminder date is TOMORROW, send an immediate early notification.
          // This does NOT mark the reminder as triggered or write to triggered_alerts.
          final today = DateTime.now();
          final todayNormalized = DateTime(today.year, today.month, today.day);
          final reminderDay = DateTime(
            reminder.reminderDate!.year,
            reminder.reminderDate!.month,
            reminder.reminderDate!.day,
          );

          final differenceDays = reminderDay.difference(todayNormalized).inDays;
          if (differenceDays == 1) {
            try {
              // Use upcoming reminder notification (distinct text from arrival)
              await notificationService.showUpcomingReminderNotification(
                locationName: loc.name,
                reminders: [reminder.title],
              );
              print(
                'Early pre-day notification delivered immediately for reminder ${docRef.id}',
              );
            } catch (e) {
              print('Error sending immediate early notification: $e');
            }
          }
        }
      } catch (e) {
        print('Error scheduling date reminder: $e');
      }
    }

    // After adding the reminder, if the user's current position is within
    // the reminder radius, trigger the alert immediately.
    try {
      final loc = await getLocation(userId, reminder.locationId);
      if (loc != null) {
        final locationService = LocationService();
        final pos = await locationService.getCurrentPosition();
        if (pos != null) {
          final distance = Geolocator.distanceBetween(
            pos.latitude,
            pos.longitude,
            loc.latitude,
            loc.longitude,
          );
          if (distance <= loc.radius) {
            // Check if this is a date-based reminder for today
            if (reminder.reminderDate != null) {
              final today = DateTime.now();
              final reminderDay = DateTime(
                reminder.reminderDate!.year,
                reminder.reminderDate!.month,
                reminder.reminderDate!.day,
              );
              final todayNormalized = DateTime(
                today.year,
                today.month,
                today.day,
              );

              if (todayNormalized != reminderDay) {
                // Not today, skip immediate trigger
                print(
                  'Date-based reminder is not for today. Skipping immediate trigger.',
                );
              } else {
                // Mark reminder triggered and save triggered alert and show notification
                final todayString =
                    '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
                await markReminderTriggered(
                  userId,
                  reminder.locationId,
                  docRef.id,
                  todayString,
                );
                await saveTriggeredAlert(
                  userId: userId,
                  reminderId: docRef.id,
                  reminderTitle: reminder.title,
                  locationId: loc.id,
                  locationName: loc.name,
                );
                // Show immediate notification
                final notificationService = NotificationService();
                await notificationService.showLocationReminderNotification(
                  locationName: loc.name,
                  reminders: [reminder.title],
                  triggerType: 'enter',
                );

                // Mark location as visited after immediate trigger
                print(
                  'Immediate trigger for date-based reminder - marking location ${loc.name} (${loc.id}) as visited',
                );
                try {
                  await markLocationAsVisited(userId, loc.id);
                  print(
                    'Successfully marked location ${loc.name} as visited after immediate date-based trigger',
                  );
                } catch (e) {
                  print(
                    'Error marking location as visited after immediate date-based trigger: $e',
                  );
                }
              }
            } else {
              // No specific date, trigger immediately
              final today = DateTime.now();
              final todayString =
                  '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
              await markReminderTriggered(
                userId,
                reminder.locationId,
                docRef.id,
                todayString,
              );
              await saveTriggeredAlert(
                userId: userId,
                reminderId: docRef.id,
                reminderTitle: reminder.title,
                locationId: loc.id,
                locationName: loc.name,
              );
              // Show immediate notification
              final notificationService = NotificationService();
              await notificationService.showLocationReminderNotification(
                locationName: loc.name,
                reminders: [reminder.title],
                triggerType: 'enter',
              );

              // Mark location as visited after immediate trigger
              print(
                'Immediate trigger for non-date reminder - marking location ${loc.name} (${loc.id}) as visited',
              );
              try {
                await markLocationAsVisited(userId, loc.id);
                print(
                  'Successfully marked location ${loc.name} as visited after immediate non-date trigger',
                );
              } catch (e) {
                print(
                  'Error marking location as visited after immediate non-date trigger: $e',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error checking immediate reminder trigger: $e');
    }

    return docRef.id;
  }

  /// Helper function to format date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Update a reminder
  Future<void> updateReminder(
    String userId,
    String reminderId,
    ReminderModel reminder,
  ) async {
    await _firestore
        .collection(_getUserRemindersPath(userId, reminder.locationId))
        .doc(reminderId)
        .update(reminder.toMap());
  }

  /// Delete a reminder
  Future<void> deleteReminder(
    String userId,
    String reminderId,
    String locationId,
  ) async {
    await _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .doc(reminderId)
        .delete();

    // Update reminder count in location
    await _updateLocationReminderCount(userId, locationId);
  }

  /// Update reminder count for a location
  Future<void> _updateLocationReminderCount(
    String userId,
    String locationId,
  ) async {
    final reminders = await _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .get();

    await _firestore
        .collection(_getUserLocationsPath(userId))
        .doc(locationId)
        .update({'reminderCount': reminders.docs.length});
  }

  /// Save notification history
  Future<void> saveNotificationHistory(
    NotificationHistoryModel notification,
  ) async {
    await _firestore
        .collection(_getUserNotificationsPath(notification.userId))
        .add(notification.toMap());
  }

  /// Get notification history
  Stream<List<NotificationHistoryModel>> getNotificationHistory(String userId) {
    return _firestore
        .collection(_getUserNotificationsPath(userId))
        .orderBy('triggeredAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationHistoryModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get all reminders from all locations for a user
  Stream<List<Map<String, dynamic>>> getAllReminders(String userId) {
    return _firestore
        .collection(_getUserLocationsPath(userId))
        .snapshots()
        .asyncMap((snapshot) async {
          List<Map<String, dynamic>> allReminders = [];

          print('Fetching reminders for user: $userId');
          print('Found ${snapshot.docs.length} locations');

          for (var locationDoc in snapshot.docs) {
            final locationData = locationDoc.data();
            final locationName = locationData['name'] ?? 'Unknown Location';
            final reminders = locationData['reminders'] as List<dynamic>? ?? [];

            print('Location: $locationName, Reminders: $reminders');

            for (var reminder in reminders) {
              allReminders.add({
                'id': '${locationDoc.id}_${reminders.indexOf(reminder)}',
                'title': reminder.toString(),
                'locationName': locationName,
                'locationId': locationDoc.id,
                'createdAt': locationData['createdAt'],
              });
            }
          }

          print('Total reminders found: ${allReminders.length}');
          return allReminders;
        });
  }

  /// Trigger early (pre-day) notifications for reminders that are due tomorrow.
  /// This scans all reminders for the user and fires an immediate early notification
  /// for any reminder where reminderDate == today + 1 day.
  /// DOES NOT mark reminders as triggered or write to triggered_alerts.
  Future<void> triggerEarlyRemindersForUser(String userId) async {
    try {
      final today = DateTime.now();
      final todayNormalized = DateTime(today.year, today.month, today.day);

      // Get all locations for the user
      final locationsSnapshot = await _firestore
          .collection(_getUserLocationsPath(userId))
          .get();

      final notificationService = NotificationService();
      await notificationService.initialize();

      for (final locDoc in locationsSnapshot.docs) {
        final locationId = locDoc.id;
        final locationData = locDoc.data();
        final locationName = locationData['name'] as String? ?? 'Location';

        // Get all reminders for this location
        final remindersSnapshot = await _firestore
            .collection(_getUserRemindersPath(userId, locationId))
            .get();

        for (final remDoc in remindersSnapshot.docs) {
          final remData = remDoc.data();
          final reminderId = remDoc.id;

          if (remData['reminderDate'] == null) continue;

          final ts = remData['reminderDate'];
          if (ts is Timestamp) {
            final remDate = ts.toDate();
            final remDay = DateTime(remDate.year, remDate.month, remDate.day);
            final diffDays = remDay.difference(todayNormalized).inDays;

            // If reminder is tomorrow, send immediate early notification
            if (diffDays == 1) {
              try {
                final title = remData['title'] as String? ?? 'Reminder';

                // Send early notification (do NOT mark as triggered or save to triggered_alerts)
                await notificationService.showUpcomingReminderNotification(
                  locationName: locationName,
                  reminders: [title],
                );
                print(
                  'Early pre-day notification sent for reminder $reminderId at location $locationName',
                );
              } catch (e) {
                print(
                  'Error sending early notification for reminder $reminderId: $e',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error triggering early reminders on launch: $e');
    }
  }

  /// Mark reminder as triggered and set lastTriggeredDate flag
  Future<void> markReminderTriggered(
    String userId,
    String locationId,
    String reminderId,
    String dateString, // Format: YYYY-MM-DD
  ) async {
    final reminder = await _firestore
        .collection(_getUserRemindersPath(userId, locationId))
        .doc(reminderId)
        .get();

    if (reminder.exists) {
      final data = reminder.data() as Map<String, dynamic>;
      final triggerCount = (data['triggerCount'] ?? 0) + 1;

      await _firestore
          .collection(_getUserRemindersPath(userId, locationId))
          .doc(reminderId)
          .update({
            'lastTriggered': Timestamp.now(),
            'triggerCount': triggerCount,
            'lastTriggeredDate': dateString,
          });
    }
  }

  /// Save a triggered alert record to central collection and update location status
  Future<void> saveTriggeredAlert({
    required String userId,
    required String reminderId,
    required String reminderTitle,
    required String locationId,
    required String locationName,
  }) async {
    final now = Timestamp.now();
    // Prevent duplicate alerts for the same reminder: if an alert already
    // exists for this reminderId, do not insert another one.
    final alertsRef = _firestore.collection(
      _getUserTriggeredAlertsPath(userId),
    );
    final existing = await alertsRef
        .where('reminderId', isEqualTo: reminderId)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      // An alert for this reminder already exists; skip adding a duplicate.
      return;
    }

    // Add to the user's triggered_alerts subcollection so alerts persist until user clears them
    await alertsRef.add({
      'userId': userId,
      'reminderId': reminderId,
      'reminderTitle': reminderTitle,
      'locationId': locationId,
      'locationName': locationName,
      'triggeredAt': now,
      'status': 'triggered',
    });

    // Update location document to reflect triggered status (optional, non-destructive)
    await _firestore
        .collection(_getUserLocationsPath(userId))
        .doc(locationId)
        .update({'status': 'triggered'});
  }

  /// Save user profile data
  Future<void> saveUserProfile(String userId, String name, String email) async {
    await _firestore.collection('users').doc(userId).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Get all visited locations for a user
  Stream<List<LocationModel>> getVisitedLocations(String userId) {
    return _firestore
        .collection(_getUserVisitedLocationsPath(userId))
        .orderBy('visitedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          print('Loading visited locations for user: $userId');
          print('Found ${snapshot.docs.length} visited location documents');

          return snapshot.docs.map((doc) {
            final data = doc.data();
            print(
              'Visited Location: ${data['name']}, Visited At: ${data['visitedAt']}',
            );

            final location = LocationModel.fromFirestore(doc);
            final locationWithUserId = location.copyWith(userId: userId);

            return locationWithUserId;
          }).toList();
        });
  }

  /// Get all visited reminders for a location
  Stream<List<ReminderModel>> getVisitedReminders(
    String userId,
    String locationId,
  ) {
    return _firestore
        .collection(_getUserVisitedRemindersPath(userId, locationId))
        .orderBy('visitedAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ReminderModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Move location and all its reminders to visited locations after geofence arrival.
  /// This removes alerts, moves location + reminders to visited section, marks location as visited, and prevents re-triggering.
  Future<void> moveLocationAndRemindersToVisitedAfterArrival(
    String userId,
    String locationId,
  ) async {
    print(
      '🔄 Starting move to visited for location: $locationId (user: $userId)',
    );

    try {
      // 1. Get the location data first
      print('📍 Getting location data for $locationId');
      final locationDoc = await _firestore
          .collection(_getUserLocationsPath(userId))
          .doc(locationId)
          .get();

      if (!locationDoc.exists) {
        print('❌ Location $locationId not found, skipping move');
        return;
      }

      final locationData = locationDoc.data()!;
      final visitedAt = Timestamp.now();
      print('✅ Found location: ${locationData['name']}');

      // 2. Move location to visited_locations with visited timestamp
      print('🏠 Moving location to visited_locations');
      await _firestore
          .collection(_getUserVisitedLocationsPath(userId))
          .doc(locationId)
          .set({...locationData, 'visitedAt': visitedAt, 'status': 'visited'});
      print('✅ Moved location to visited: $locationId');

      // 3. Move all reminders to visited location
      print('📝 Moving reminders to visited location');
      final remindersSnapshot = await _firestore
          .collection(_getUserRemindersPath(userId, locationId))
          .get();

      print('📝 Found ${remindersSnapshot.docs.length} reminders to move');
      for (final remDoc in remindersSnapshot.docs) {
        final reminderData = remDoc.data();
        await _firestore
            .collection(_getUserVisitedRemindersPath(userId, locationId))
            .doc(remDoc.id)
            .set({...reminderData, 'visitedAt': visitedAt});
        print('✅ Moved reminder to visited: ${remDoc.id}');
      }

      // 4. Delete all triggered_alerts documents matching this locationId
      print('🗑️ Deleting triggered alerts');
      final alertsQuery = _firestore
          .collection(_getUserTriggeredAlertsPath(userId))
          .where('locationId', isEqualTo: locationId);

      final alertsSnapshot = await alertsQuery.get();
      print('🗑️ Found ${alertsSnapshot.docs.length} alerts to delete');
      for (final alertDoc in alertsSnapshot.docs) {
        await alertDoc.reference.delete();
        print('✅ Deleted triggered_alert: ${alertDoc.id}');
      }

      // 5. Delete all reminders from active location
      print('🗑️ Deleting active reminders');
      for (final remDoc in remindersSnapshot.docs) {
        await remDoc.reference.delete();
        print('✅ Deleted active reminder: ${remDoc.id}');
      }

      // 6. Update the active location document status to 'visited' (don't delete)
      print('🏷️ Updating active location status to visited');
      await _firestore
          .collection(_getUserLocationsPath(userId))
          .doc(locationId)
          .update({'status': 'visited', 'visitedAt': visitedAt});
      print('✅ Updated active location status to visited: $locationId');

      print(
        '🎉 Move to visited completed successfully for location: $locationId',
      );
    } catch (e) {
      print('❌ Error during move to visited: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Mark location as visited - called whenever alerts are triggered
  /// This is a critical method that must be called after ANY alert trigger
  Future<void> markLocationAsVisited(String userId, String locationId) async {
    print(
      '🔄 CRITICAL: markLocationAsVisited called for location: $locationId',
    );

    try {
      // First get the document snapshots outside the transaction
      final remindersSnapshot = await _firestore
          .collection(_getUserRemindersPath(userId, locationId))
          .get();
      final alertsSnapshot = await _firestore
          .collection(_getUserTriggeredAlertsPath(userId))
          .where('locationId', isEqualTo: locationId)
          .get();

      print('📝 Found ${remindersSnapshot.docs.length} reminders to move');
      print('🗑️ Found ${alertsSnapshot.docs.length} alerts to delete');

      // Use Firestore transaction to ensure atomic operation and prevent duplicates
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // 1. Check if location is already visited (guard against duplicates)
        final locationRef = _firestore
            .collection(_getUserLocationsPath(userId))
            .doc(locationId);
        final locationSnapshot = await transaction.get(locationRef);

        if (!locationSnapshot.exists) {
          print('❌ Location $locationId does not exist or already processed');
          return;
        }

        final locationData = locationSnapshot.data()!;
        final currentStatus = locationData['status'] ?? 'active';

        if (currentStatus == 'visited') {
          print('⚠️ Location $locationId already marked as visited, skipping');
          return;
        }

        final visitedAt = Timestamp.now();
        print('✅ Processing location: ${locationData['name']}');

        // 2. Copy location to visited_locations
        final visitedLocationRef = _firestore
            .collection(_getUserVisitedLocationsPath(userId))
            .doc(locationId);
        transaction.set(visitedLocationRef, {
          ...locationData,
          'visitedAt': visitedAt,
          'status': 'visited',
        });

        // 3. Copy all reminders to visited location
        for (final reminderDoc in remindersSnapshot.docs) {
          final reminderData = reminderDoc.data();
          final visitedReminderRef = _firestore
              .collection(_getUserVisitedRemindersPath(userId, locationId))
              .doc(reminderDoc.id);
          transaction.set(visitedReminderRef, {
            ...reminderData,
            'visitedAt': visitedAt,
          });
        }

        // 4. Delete all triggered alerts for this location
        for (final alertDoc in alertsSnapshot.docs) {
          transaction.delete(alertDoc.reference);
        }

        // 5. Delete all reminders from active location
        for (final reminderDoc in remindersSnapshot.docs) {
          transaction.delete(reminderDoc.reference);
        }

        // 6. Update location status to visited (keeps it in locations but filtered out)
        transaction.update(locationRef, {
          'status': 'visited',
          'visitedAt': visitedAt,
        });

        print(
          '🎉 Transaction completed successfully for location: $locationId',
        );
      });
    } catch (e) {
      print('❌ CRITICAL ERROR in markLocationAsVisited: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Get user profile data
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.exists ? doc.data() : null;
  }
}
