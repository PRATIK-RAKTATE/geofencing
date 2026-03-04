import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/location_provider.dart';
import '../providers/reminder_provider.dart';
import '../models/reminder_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/reminder_status.dart';
import '../widgets/reminder_status_badge.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyRemindersScreen extends ConsumerWidget {
  const MyRemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Reminders',
          style: AppTextStyles.h5.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: locationsAsync.when(
        data: (locations) {
          if (locations.isEmpty) {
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
                        Icons.task_alt_outlined,
                        size: 64,
                        color: AppColors.primary.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'No reminders yet',
                      style: AppTextStyles.h4.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Create reminders for your locations to stay organized and never miss important tasks.',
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

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: locations.length,
            itemBuilder: (context, locIndex) {
              final loc = locations[locIndex];
              final remindersAsync = ref.watch(remindersProvider(loc.id));

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      const Icon(Icons.place, color: AppColors.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          loc.name,
                          style: AppTextStyles.h4.copyWith(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    remindersAsync.when(
                      data: (reminders) {
                        if (reminders.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Text(
                              'No reminders for this location',
                              style: AppTextStyles.bodySmall,
                            ),
                          );
                        }

                        return Column(
                          children: reminders.map((rem) {
                            final status = getReminderStatus(rem);
                            return ListTile(
                              tileColor: Theme.of(context).colorScheme.surface,
                              title: Row(
                                children: [
                                  Expanded(child: Text(rem.title)),
                                  const SizedBox(width: AppSpacing.sm),
                                  ReminderStatusBadge(status: status),
                                ],
                              ),
                              subtitle: Text(
                                AppHelpers.formatDate(rem.createdAt),
                                style: const TextStyle(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Edit reminder',
                                    icon: const Icon(Icons.edit, size: 20),
                                    color: AppColors.primary,
                                    onPressed: () => _editReminder(
                                      context,
                                      rem,
                                      loc.id,
                                      ref,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete reminder',
                                    icon: const Icon(Icons.delete, size: 20),
                                    color: AppColors.error,
                                    onPressed: () => _deleteReminder(
                                      context,
                                      rem,
                                      loc.id,
                                      ref,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text('Error loading reminders: $e'),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text('Error: $e'),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteReminder(
    BuildContext context,
    ReminderModel reminder,
    String locationId,
    WidgetRef ref,
  ) async {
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
      locationId,
    );
    if (success && context.mounted) {
      AppHelpers.showSuccessSnackbar(context, 'Reminder deleted');
    } else if (context.mounted) {
      AppHelpers.showErrorSnackbar(context, 'Failed to delete reminder');
    }
  }

  Future<void> _editReminder(
    BuildContext context,
    ReminderModel reminder,
    String locationId,
    WidgetRef ref,
  ) async {
    final titleController = TextEditingController(text: reminder.title);
    final descController = TextEditingController(
      text: reminder.description ?? '',
    );
    double newRadius = reminder.triggerCount > 0
        ? reminder.triggerCount.toDouble()
        : 100.0; // fallback

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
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
              final reminderController = ref.read(
                reminderControllerProvider.notifier,
              );
              final updated = reminder.copyWith(
                title: titleController.text.trim(),
                description: descController.text.trim().isEmpty
                    ? null
                    : descController.text.trim(),
              );
              final ok = await reminderController.updateReminder(
                user.uid,
                reminder.id,
                updated,
              );
              Navigator.of(context).pop(ok);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      AppHelpers.showSuccessSnackbar(context, 'Reminder updated');
    }
  }
}
