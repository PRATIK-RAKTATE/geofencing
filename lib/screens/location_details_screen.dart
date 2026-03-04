import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/location_model.dart';
import '../models/reminder_model.dart';
import '../providers/location_provider.dart';
import '../providers/reminder_provider.dart';
import '../services/geofence_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/reminder_card.dart';
import 'map_picker_screen.dart';

/// Location Details Screen
class LocationDetailsScreen extends ConsumerStatefulWidget {
  final LocationModel location;

  const LocationDetailsScreen({super.key, required this.location});

  @override
  ConsumerState<LocationDetailsScreen> createState() =>
      _LocationDetailsScreenState();
}

class _LocationDetailsScreenState extends ConsumerState<LocationDetailsScreen> {
  GoogleMapController? _mapController;
  final GeofenceService _geofenceService = GeofenceService();

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> _deleteLocation() async {
    final confirmed = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Delete Location',
      message:
          'Are you sure you want to delete this location and all its reminders?',
      confirmText: 'Delete',
      cancelText: 'Cancel',
    );

    if (!confirmed) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final locationController = ref.read(locationControllerProvider.notifier);
    final success = await locationController.deleteLocation(
      user.uid,
      widget.location.id,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
      AppHelpers.showSuccessSnackbar(context, 'Location deleted');
    } else if (mounted) {
      AppHelpers.showErrorSnackbar(context, 'Failed to delete location');
    }
  }

  Future<void> _testNotification() async {
    await _geofenceService.testNotification(widget.location);
    if (mounted) {
      AppHelpers.showInfoSnackbar(context, 'Test notification sent');
    }
  }

  Future<void> _toggleReminderStatus(ReminderModel reminder) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final reminderController = ref.read(reminderControllerProvider.notifier);
    await reminderController.toggleReminderStatus(user.uid, reminder);
  }

  Future<void> _deleteReminder(ReminderModel reminder) async {
    final confirmed = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Delete Reminder',
      message: 'Are you sure you want to delete this reminder?',
      confirmText: 'Delete',
      cancelText: 'Cancel',
    );

    if (!confirmed) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final reminderController = ref.read(reminderControllerProvider.notifier);
    final success = await reminderController.deleteReminder(
      user.uid,
      reminder.id,
      widget.location.id,
    );

    if (success && mounted) {
      // Refresh geofence monitoring to remove listeners for deleted reminders if necessary
      final locationController = ref.read(locationControllerProvider.notifier);
      await locationController.startMonitoring();
      AppHelpers.showSuccessSnackbar(context, 'Reminder deleted');
    } else if (mounted) {
      AppHelpers.showErrorSnackbar(context, 'Failed to delete reminder');
    }
  }

  Future<void> _editReminder(ReminderModel reminder) async {
    final titleController = TextEditingController(text: reminder.title);
    final descController = TextEditingController(
      text: reminder.description ?? '',
    );
    double? newLatitude;
    double? newLongitude;
    double newRadius = widget.location.radius;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Edit Reminder', style: AppTextStyles.h4),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Change Location',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            // Open simple map picker centered on this location
                            final pos = await Navigator.of(context)
                                .push<LatLng?>(
                                  MaterialPageRoute(
                                    builder: (_) => MapPickerScreen(
                                      initialPosition: widget.location.latLng,
                                    ),
                                  ),
                                );
                            if (pos != null) {
                              newLatitude = pos.latitude;
                              newLongitude = pos.longitude;
                            }
                          },
                          icon: const Icon(Icons.place),
                          label: const Text('Pick on Map'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(newLatitude != null ? 'Selected' : 'No change'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Radius: ${AppHelpers.formatDistance(newRadius)}'),
                    Slider(
                      value: newRadius,
                      min: AppConstants.minGeofenceRadius,
                      max: AppConstants.maxGeofenceRadius,
                      divisions: 45,
                      onChanged: (v) => newRadius = v,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ElevatedButton(
                          onPressed: () async {
                            // Validate and update
                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) return;

                            final reminderController = ref.read(
                              reminderControllerProvider.notifier,
                            );
                            final updatedReminder = reminder.copyWith(
                              title: titleController.text.trim(),
                              description: descController.text.trim().isEmpty
                                  ? null
                                  : descController.text.trim(),
                            );
                            await reminderController.updateReminder(
                              user.uid,
                              reminder.id,
                              updatedReminder,
                            );

                            // If location coords changed, update location
                            if (newLatitude != null && newLongitude != null) {
                              final firestore = ref.read(
                                firestoreServiceProvider,
                              );
                              final loc = await firestore.getLocation(
                                user.uid,
                                widget.location.id,
                              );
                              if (loc != null) {
                                final updatedLoc = loc.copyWith(
                                  latitude: newLatitude,
                                  longitude: newLongitude,
                                  radius: newRadius,
                                );
                                await firestore.updateLocation(
                                  widget.location.id,
                                  updatedLoc,
                                );
                              }
                            } else {
                              // update radius even if coords unchanged
                              if (newRadius != widget.location.radius) {
                                final firestore = ref.read(
                                  firestoreServiceProvider,
                                );
                                final loc = await firestore.getLocation(
                                  user.uid,
                                  widget.location.id,
                                );
                                if (loc != null) {
                                  final updatedLoc = loc.copyWith(
                                    radius: newRadius,
                                  );
                                  await firestore.updateLocation(
                                    widget.location.id,
                                    updatedLoc,
                                  );
                                }
                              }
                            }

                            Navigator.of(context).pop(true);
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (result == true && mounted) {
      AppHelpers.showSuccessSnackbar(context, 'Reminder updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    final remindersAsync = ref.watch(remindersProvider(widget.location.id));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Map Preview
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.location.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  GoogleMap(
                    onMapCreated: _onMapCreated,
                    initialCameraPosition: CameraPosition(
                      target: widget.location.latLng,
                      zoom: 15,
                    ),
                    markers: {
                      Marker(
                        markerId: MarkerId(widget.location.id),
                        position: widget.location.latLng,
                      ),
                    },
                    circles: {
                      Circle(
                        circleId: CircleId(widget.location.id),
                        center: widget.location.latLng,
                        radius: widget.location.radius,
                        fillColor: AppColors.primary.withOpacity(0.2),
                        strokeColor: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    },
                    zoomControlsEnabled: false,
                    scrollGesturesEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: _testNotification,
                    child: const Row(
                      children: [
                        Icon(Icons.notifications_active),
                        SizedBox(width: AppSpacing.sm),
                        Text('Test Notification'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: _deleteLocation,
                    child: const Row(
                      children: [
                        Icon(Icons.delete, color: AppColors.error),
                        SizedBox(width: AppSpacing.sm),
                        Text(
                          'Delete Location',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Location Info
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: const [AppShadows.sm],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.location.address != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.place, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            widget.location.address!,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Row(
                    children: [
                      const Icon(Icons.radio_button_checked, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Radius: ${AppHelpers.formatDistance(widget.location.radius)}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Created: ${AppHelpers.formatDate(widget.location.createdAt)}',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Reminders Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reminders',
                    style: AppTextStyles.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  remindersAsync.when(
                    data: (reminders) => Chip(
                      label: Text('${reminders.length}'),
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),

          // Reminders List
          remindersAsync.when(
            data: (reminders) {
              if (reminders.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No reminders yet',
                          style: AppTextStyles.h4.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const Text(
                          'Add reminders to get notified\nwhen you arrive here',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final reminder = reminders[index];
                    return ReminderCard(
                      reminder: reminder,
                      onToggle: () => _toggleReminderStatus(reminder),
                      onDelete: () => _deleteReminder(reminder),
                      onEdit: () => _editReminder(reminder),
                    );
                  }, childCount: reminders.length),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: AppColors.error),
                    const SizedBox(height: AppSpacing.md),
                    Text('Error: $error'),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Padding
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),

      // Floating Test Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _testNotification,
        icon: const Icon(Icons.notifications_active),
        label: const Text('Test Notification'),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
