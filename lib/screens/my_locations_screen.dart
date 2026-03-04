import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/location_provider.dart';
import '../widgets/location_card.dart';
import '../utils/constants.dart';
import 'map_screen.dart';
import 'map_picker_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../utils/helpers.dart';

class MyLocationsScreen extends ConsumerWidget {
  const MyLocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Locations',
          style: AppTextStyles.h5.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt),
            tooltip: 'Add Location',
            onPressed: () => _navigateToAddLocation(context),
          ),
        ],
      ),
      body: locationsAsync.when(
        data: (locations) {
          if (locations.isEmpty) {
            return _buildEmptyState(context, ref);
          }

          return _buildLocationsList(locations, ref);
        },
        loading: () => _buildLoadingState(),
        error: (e, _) => _buildErrorState(e.toString(), context, ref),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.secondary.withOpacity(0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_off_outlined,
                size: 64,
                color: AppColors.primary.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No locations yet',
              style: AppTextStyles.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add your first location to start creating reminders for places that matter to you.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(
              onPressed: () => _navigateToAddLocation(context),
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Add Your First Location'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationsList(List locations, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: locations.length,
      itemBuilder: (context, index) => LocationCard(
        location: locations[index],
        onTap: () => _navigateToLocationOnMap(context, locations[index]),
        onEdit: () => _editLocation(context, locations[index], ref),
        onDelete: () => _deleteLocation(context, locations[index], ref),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState(String error, BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error.withOpacity(0.6),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Something went wrong',
              style: AppTextStyles.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => ref.invalidate(locationsProvider),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAddLocation(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const MapPickerScreen()));
  }

  void _navigateToLocationOnMap(BuildContext context, location) {
    // Navigate to map screen with the selected location
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const MapScreen()));
  }

  Future<void> _deleteLocation(
    BuildContext context,
    location,
    WidgetRef ref,
  ) async {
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
      location.id,
    );
    if (success && context.mounted) {
      AppHelpers.showSuccessSnackbar(context, 'Location deleted');
    } else if (context.mounted) {
      AppHelpers.showErrorSnackbar(context, 'Failed to delete location');
    }
  }

  Future<void> _editLocation(
    BuildContext context,
    location,
    WidgetRef ref,
  ) async {
    final nameController = TextEditingController(text: location.name);
    double? newLat;
    double? newLng;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Location name'),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: () async {
                final pos = await Navigator.of(context).push<LatLng?>(
                  MaterialPageRoute(
                    builder: (_) => MapPickerScreen(
                      initialPosition: LatLng(
                        location.latitude,
                        location.longitude,
                      ),
                    ),
                  ),
                );
                if (pos != null) {
                  newLat = pos.latitude;
                  newLng = pos.longitude;
                }
              },
              icon: const Icon(Icons.place),
              label: const Text('Change location on map'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;

              final firestore = FirestoreService();
              final updated = location.copyWith(
                name: nameController.text.trim(),
                latitude: newLat ?? location.latitude,
                longitude: newLng ?? location.longitude,
              );
              await firestore.updateLocation(location.id, updated);
              Navigator.of(context).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      AppHelpers.showSuccessSnackbar(context, 'Location updated');
    }
  }
}
