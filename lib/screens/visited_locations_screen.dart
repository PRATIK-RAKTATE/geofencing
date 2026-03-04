import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/location_provider.dart';
import '../providers/reminder_provider.dart';
import '../widgets/location_card.dart';
import '../utils/constants.dart';
import 'map_screen.dart';
import 'map_picker_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../utils/helpers.dart';

class VisitedLocationsScreen extends ConsumerWidget {
  const VisitedLocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitedLocationsAsync = ref.watch(visitedLocationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Visited Locations',
          style: AppTextStyles.h5.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: visitedLocationsAsync.when(
        data: (locations) {
          if (locations.isEmpty) {
            return _buildEmptyState(context);
          }

          return _buildVisitedLocationsList(locations, ref);
        },
        loading: () => _buildLoadingState(),
        error: (error, stack) => _buildErrorState(error.toString(), context),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
                    AppColors.success.withOpacity(0.1),
                    AppColors.primary.withOpacity(0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline,
                size: 64,
                color: AppColors.success.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No visited locations yet',
              style: AppTextStyles.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Locations you visit will appear here with all their completed reminders.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitedLocationsList(List locations, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: locations.length,
      itemBuilder: (context, index) {
        final location = locations[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: LocationCard(
            location: location,
            onTap: () => _showVisitedLocationDetails(context, location, ref),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState(String error, BuildContext context) {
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
          ],
        ),
      ),
    );
  }

  void _showVisitedLocationDetails(
    BuildContext context,
    dynamic location,
    WidgetRef ref,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      location.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (location.address != null) ...[
                Text(
                  'Address: ${location.address}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              Text(
                'Radius: ${location.radius}m',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Coordinates: ${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Reminders for this location:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _buildVisitedRemindersList(
                  context,
                  location,
                  ref,
                  scrollController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitedRemindersList(
    BuildContext context,
    dynamic location,
    WidgetRef ref,
    ScrollController scrollController,
  ) {
    final visitedRemindersAsync = ref.watch(
      visitedRemindersProvider(location.id),
    );

    return visitedRemindersAsync.when(
      data: (reminders) {
        if (reminders.isEmpty) {
          return const Center(child: Text('No reminders for this location'));
        }

        return ListView.builder(
          controller: scrollController,
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final reminder = reminders[index];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                leading: const Icon(Icons.event_note, color: Colors.green),
                title: Text(reminder.title),
                subtitle: reminder.description != null
                    ? Text(reminder.description!)
                    : null,
                trailing: Text(
                  'Visited',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text('Error loading reminders: $error')),
    );
  }
}
