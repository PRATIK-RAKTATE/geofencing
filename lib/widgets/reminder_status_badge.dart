import 'package:flutter/material.dart';
import '../utils/reminder_status.dart';

/// Minimal status badge for reminders
class ReminderStatusBadge extends StatelessWidget {
  final ReminderStatus status;
  final bool compact;

  const ReminderStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      // Compact dot indicator
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: status.color, shape: BoxShape.circle),
      );
    }

    // Full badge with label
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: status.color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
