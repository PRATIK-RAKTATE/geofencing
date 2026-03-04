import 'package:flutter/material.dart';
import '../models/reminder_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../utils/reminder_status.dart';
import 'reminder_status_badge.dart';

/// Reminder Card Widget
class ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final VoidCallback? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ReminderCard({
    super.key,
    required this.reminder,
    this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final status = getReminderStatus(reminder);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            // Status Indicator
            Container(
              width: 4,
              height: 48,
              decoration: BoxDecoration(
                color: reminder.isActive
                    ? AppColors.success
                    : AppColors.textTertiary,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Reminder Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          reminder.title,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                            decoration: reminder.isActive
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ReminderStatusBadge(status: status),
                    ],
                  ),
                  if (reminder.description != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      reminder.description!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (reminder.lastTriggered != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active,
                          size: 12,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Last: ${AppHelpers.getRelativeTime(reminder.lastTriggered!)}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${reminder.triggerCount}x',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Actions and Toggle (explicit edit/delete icons)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: reminder.isActive,
                  onChanged: (_) => onToggle?.call(),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit reminder',
                      icon: const Icon(Icons.edit, size: 20),
                      color: AppColors.primary,
                      onPressed: onEdit,
                    ),
                    IconButton(
                      tooltip: 'Delete reminder',
                      icon: const Icon(Icons.delete, size: 20),
                      color: AppColors.error,
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact Reminder Item for lists
class CompactReminderItem extends StatelessWidget {
  final String title;
  final bool isActive;

  const CompactReminderItem({
    super.key,
    required this.title,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: isActive ? AppColors.success : AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isActive
                    ? Theme.of(context).colorScheme.onSurface
                    : AppColors.textTertiary,
                decoration: isActive ? null : TextDecoration.lineThrough,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
