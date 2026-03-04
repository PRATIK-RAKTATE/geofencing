import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import '../providers/location_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'login_screen.dart';

/// Settings Screen
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final LocationService _locationService = LocationService();
  final NotificationService _notificationService = NotificationService();
  final AuthService _authService = AuthService();

  bool _hasLocationPermission = false;
  bool _hasNotificationPermission = false;
  bool _isCheckingPermissions = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final locationPermission = await _locationService.hasLocationPermission();
    final notificationPermission = await _notificationService.hasPermission();

    setState(() {
      _hasLocationPermission = locationPermission;
      _hasNotificationPermission = notificationPermission;
      _isCheckingPermissions = false;
    });
  }

  Future<void> _requestLocationPermission() async {
    final granted = await _locationService.requestLocationPermission();
    if (granted) {
      setState(() => _hasLocationPermission = true);
      if (mounted) {
        AppHelpers.showSuccessSnackbar(context, 'Location permission granted');
      }
    } else {
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Location permission denied');
      }
    }
  }

  Future<void> _requestNotificationPermission() async {
    final granted = await _notificationService.requestPermission();
    if (granted) {
      setState(() => _hasNotificationPermission = true);
      if (mounted) {
        AppHelpers.showSuccessSnackbar(
          context,
          'Notification permission granted',
        );
      }
    } else {
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Notification permission denied');
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
    );

    if (!confirmed) return;

    try {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Failed to logout: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userProfileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTextStyles.h5.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        centerTitle: true,
      ),
      body: _isCheckingPermissions
          ? _buildLoadingState()
          : _buildSettingsContent(user, userProfileAsync, ref),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildSettingsContent(
    User? user,
    AsyncValue<Map<String, dynamic>?> userProfileAsync,
    WidgetRef ref,
  ) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // User Info Section
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppColors.primaryGradient,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                userProfileAsync.when(
                  data: (profile) => Text(
                    profile?['name'] ?? user?.displayName ?? 'User',
                    style: AppTextStyles.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  loading: () => Text(
                    user?.displayName ?? 'User',
                    style: AppTextStyles.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  error: (_, __) => Text(
                    user?.displayName ?? 'User',
                    style: AppTextStyles.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                userProfileAsync.when(
                  data: (profile) => Text(
                    profile?['email'] ?? user?.email ?? 'No email',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  loading: () => Text(
                    user?.email ?? 'No email',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  error: (_, __) => Text(
                    user?.email ?? 'No email',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    'Active User',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Permissions Section
        Text(
          'PERMISSIONS',
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  _hasLocationPermission
                      ? Icons.location_on
                      : Icons.location_off,
                  color: _hasLocationPermission
                      ? AppColors.success
                      : AppColors.error,
                ),
                title: const Text('Location Permission'),
                subtitle: Text(
                  _hasLocationPermission ? 'Granted' : 'Not granted',
                ),
                trailing: _hasLocationPermission
                    ? const Icon(Icons.check_circle, color: AppColors.success)
                    : TextButton(
                        onPressed: _requestLocationPermission,
                        child: const Text('Enable'),
                      ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  _hasNotificationPermission
                      ? Icons.notifications_active
                      : Icons.notifications_off,
                  color: _hasNotificationPermission
                      ? AppColors.success
                      : AppColors.error,
                ),
                title: const Text('Notification Permission'),
                subtitle: Text(
                  _hasNotificationPermission ? 'Granted' : 'Not granted',
                ),
                trailing: _hasNotificationPermission
                    ? const Icon(Icons.check_circle, color: AppColors.success)
                    : TextButton(
                        onPressed: _requestNotificationPermission,
                        child: const Text('Enable'),
                      ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // App Info Section
        Text(
          'APP INFO',
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.info),
                title: Text('Version'),
                trailing: Text(AppConstants.appVersion),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('About'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: AppConstants.appName,
                    applicationVersion: AppConstants.appVersion,
                    applicationIcon: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: AppColors.primaryGradient,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    children: const [
                      Text(
                        'Smart location-based reminder system. '
                        'Never forget important tasks when you arrive '
                        'at or leave specific locations.',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xxl),

        // Logout Button
        Card(
          color: AppColors.error.withOpacity(0.1),
          child: ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: _logout,
          ),
        ),

        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
