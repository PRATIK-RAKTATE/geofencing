import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/location_model.dart';
import '../services/firestore_service.dart';
import '../services/geofence_service.dart';

/// Firestore Service Provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Geofence Service Provider
final geofenceServiceProvider = Provider<GeofenceService>((ref) {
  return GeofenceService();
});

/// Current User Provider
final currentUserProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Locations Stream Provider
final locationsProvider = StreamProvider<List<LocationModel>>((ref) {
  final user = ref.watch(currentUserProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getLocations(user.uid);
});

/// Visited Locations Stream Provider
final visitedLocationsProvider = StreamProvider<List<LocationModel>>((ref) {
  final user = ref.watch(currentUserProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getVisitedLocations(user.uid);
});

/// Selected Location Provider
final selectedLocationProvider = StateProvider<LocationModel?>((ref) => null);

/// Location Controller
class LocationController extends StateNotifier<AsyncValue<void>> {
  LocationController(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  /// Add a new location
  Future<String?> addLocation(LocationModel location) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final locationId = await firestoreService.addLocation(location);

      state = const AsyncValue.data(null);
      return locationId;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return null;
    }
  }

  /// Update a location
  Future<bool> updateLocation(String locationId, LocationModel location) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.updateLocation(locationId, location);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Delete a location
  Future<bool> deleteLocation(String userId, String locationId) async {
    state = const AsyncValue.loading();

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.deleteLocation(userId, locationId);

      state = const AsyncValue.data(null);
      return true;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Start geofence monitoring
  Future<void> startMonitoring() async {
    final locations = ref.read(locationsProvider).value ?? [];
    final geofenceService = ref.read(geofenceServiceProvider);

    await geofenceService.startMonitoring(locations);
  }

  /// Stop geofence monitoring
  void stopMonitoring() {
    final geofenceService = ref.read(geofenceServiceProvider);
    geofenceService.stopMonitoring();
  }
}

/// Location Controller Provider
final locationControllerProvider =
    StateNotifierProvider<LocationController, AsyncValue<void>>((ref) {
      return LocationController(ref);
    });

/// All Reminders Stream Provider
final allRemindersProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider).value;

  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getAllReminders(user.uid);
});

/// User Profile Provider
final userProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(currentUserProvider).value;

  if (user == null) {
    return Stream.value(null);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return Stream.fromFuture(firestoreService.getUserProfile(user.uid));
});
