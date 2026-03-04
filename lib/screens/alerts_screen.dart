import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/reminder_status_badge.dart';
import '../utils/reminder_status.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Alerts')),
        body: const Center(child: Text('Please log in to view alerts')),
      );
    }

    // Listen to user's triggered_alerts subcollection so alerts persist until user clears them
    final stream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('triggered_alerts')
        .orderBy('triggeredAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Alerts',
          style: AppTextStyles.h5.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: 'Clear All Alerts',
            onPressed: () => _clearAllAlerts(context, user.uid),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return _buildEmptyState(context);
          }
          // Group alerts by locationId (fallback to locationName) so the UI groups
          // alerts under their corresponding locations.
          final Map<String, List<QueryDocumentSnapshot>> groups = {};
          for (final doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final key =
                (data['locationId'] as String?) ??
                (data['locationName'] as String?) ??
                'Unknown';
            groups.putIfAbsent(key, () => []).add(doc);
          }

          // Sort groups by the most recent alert inside each group
          final groupedEntries = groups.entries.toList()
            ..sort((a, b) {
              DateTime aLatest =
                  (a.value
                      .map(
                        (d) =>
                            (d.data() as Map<String, dynamic>)['triggeredAt']
                                as Timestamp?,
                      )
                      .whereType<Timestamp>()
                      .map((t) => t.toDate())
                      .toList()
                      .fold<DateTime?>(
                        null,
                        (prev, e) => prev == null || e.isAfter(prev) ? e : prev,
                      )) ??
                  DateTime.fromMillisecondsSinceEpoch(0);
              DateTime bLatest =
                  (b.value
                      .map(
                        (d) =>
                            (d.data() as Map<String, dynamic>)['triggeredAt']
                                as Timestamp?,
                      )
                      .whereType<Timestamp>()
                      .map((t) => t.toDate())
                      .toList()
                      .fold<DateTime?>(
                        null,
                        (prev, e) => prev == null || e.isAfter(prev) ? e : prev,
                      )) ??
                  DateTime.fromMillisecondsSinceEpoch(0);
              return bLatest.compareTo(aLatest);
            });

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: groupedEntries.length,
            itemBuilder: (context, gIndex) {
              final groupKey = groupedEntries[gIndex].key;
              final items = groupedEntries[gIndex].value;

              // Friendly location name
              final firstData = items.first.data() as Map<String, dynamic>;
              final locationName =
                  (firstData['locationName'] as String?) ?? groupKey;

              return ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                ),
                title: Text(locationName, style: AppTextStyles.h4),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.primaryGradient,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.place, color: Colors.white),
                ),
                children: items.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final reminderTitle =
                      data['reminderTitle'] as String? ?? 'Reminder';
                  final triggeredAt = (data['triggeredAt'] as Timestamp?)
                      ?.toDate();

                  return ListTile(
                    dense: true,
                    title: Row(
                      children: [
                        Expanded(child: Text(reminderTitle)),
                        const SizedBox(width: AppSpacing.sm),
                        const ReminderStatusBadge(
                          status: ReminderStatus.triggered,
                        ),
                      ],
                    ),
                    subtitle: Text(
                      triggeredAt != null
                          ? AppHelpers.getRelativeTime(triggeredAt)
                          : 'Unknown time',
                      style: const TextStyle(color: AppColors.textTertiary),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Mark as read',
                          icon: const Icon(Icons.check, size: 18),
                          color: AppColors.primary,
                          onPressed: () async =>
                              await doc.reference.update({'status': 'read'}),
                        ),
                        IconButton(
                          tooltip: 'Delete alert',
                          icon: const Icon(Icons.delete, size: 18),
                          color: AppColors.error,
                          onPressed: () async => await doc.reference.delete(),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          );
        },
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
                    AppColors.warning.withOpacity(0.1),
                    AppColors.primary.withOpacity(0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 64,
                color: AppColors.warning.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No alerts yet',
              style: AppTextStyles.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'You\'ll see notifications here when you arrive at your locations.',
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

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Future<void> _clearAllAlerts(BuildContext context, String userId) async {
    final confirmed = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Clear All Alerts',
      message: 'Are you sure you want to clear all alerts?',
      confirmText: 'Clear All',
      cancelText: 'Cancel',
    );

    if (!confirmed) return;

    try {
      final batch = FirebaseFirestore.instance.batch();
      final alerts = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('triggered_alerts')
          .get();

      for (final doc in alerts.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      if (context.mounted) {
        AppHelpers.showSuccessSnackbar(context, 'All alerts cleared');
      }
    } catch (e) {
      if (context.mounted) {
        AppHelpers.showErrorSnackbar(context, 'Failed to clear alerts');
      }
    }
  }
}
