import 'dart:ui';

import 'package:flutter/material.dart';
import '../utils/constants.dart';

typedef NavTap = void Function();

class AppDrawer extends StatelessWidget {
  final String current;
  final VoidCallback onMap;
  final VoidCallback onLocations;
  final VoidCallback onVisited;
  final VoidCallback onAlerts;
  final VoidCallback onTasks;
  final VoidCallback onSettings;
  final VoidCallback onHelp;

  const AppDrawer({
    super.key,
    required this.current,
    required this.onMap,
    required this.onLocations,
    required this.onVisited,
    required this.onAlerts,
    required this.onTasks,
    required this.onSettings,
    required this.onHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          // Glassmorphism background
          ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(color: Colors.white.withOpacity(0.75)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: AppColors.primaryGradient,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: const [AppShadows.md],
                        ),
                        child: const Icon(
                          Icons.navigation,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppConstants.appName, style: AppTextStyles.h4),
                          const SizedBox(height: 2),
                          const Text(
                            'Geo-Triggered Reminders',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _item(
                    context,
                    icon: Icons.map,
                    label: 'Map',
                    keyId: 'map',
                    onTap: onMap,
                  ),
                  const Divider(),
                  _item(
                    context,
                    icon: Icons.location_on,
                    label: 'My Locations',
                    keyId: 'locations',
                    onTap: onLocations,
                  ),
                  _item(
                    context,
                    icon: Icons.check_circle,
                    label: 'Visited Locations',
                    keyId: 'visited',
                    onTap: onVisited,
                  ),
                  _item(
                    context,
                    icon: Icons.notifications_active,
                    label: 'Alerts',
                    keyId: 'alerts',
                    onTap: onAlerts,
                  ),
                  _item(
                    context,
                    icon: Icons.event_note,
                    label: 'My Reminders',
                    keyId: 'tasks',
                    onTap: onTasks,
                  ),
                  const Divider(),
                  _item(
                    context,
                    icon: Icons.settings,
                    label: 'Settings',
                    keyId: 'settings',
                    onTap: onSettings,
                  ),
                  const Spacer(),
                  _item(
                    context,
                    icon: Icons.help_outline,
                    label: 'Help / About',
                    keyId: 'help',
                    onTap: onHelp,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String keyId,
    required VoidCallback onTap,
  }) {
    final bool active = keyId == current;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: active ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: active ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
