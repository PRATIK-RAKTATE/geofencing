import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import '../models/location_model.dart';
import '../models/reminder_model.dart';
import '../providers/location_provider.dart';
import '../providers/reminder_provider.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Add Location Screen with map and radius preview
class AddLocationScreen extends ConsumerStatefulWidget {
  final Position? initialPosition;

  const AddLocationScreen({super.key, this.initialPosition});

  @override
  ConsumerState<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends ConsumerState<AddLocationScreen> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final List<TextEditingController> _reminderControllers = [
    TextEditingController(),
  ];
  final List<DateTime?> _reminderDates = [
    null,
  ]; // Track dates for each reminder

  LatLng? _selectedLocation;
  double _radius = AppConstants.defaultGeofenceRadius;
  String? _address;
  bool _isLoading = false;
  bool _isLocationLoading = true;
  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
    zoom: AppConstants.defaultZoom,
  );

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    if (widget.initialPosition != null) {
      _selectedLocation = LatLng(
        widget.initialPosition!.latitude,
        widget.initialPosition!.longitude,
      );
      _getAddress();
    }
  }

  Future<void> _getAddress() async {
    if (_selectedLocation == null) return;

    final address = await _locationService.getAddressFromCoordinates(
      _selectedLocation!.latitude,
      _selectedLocation!.longitude,
    );

    if (address != null) {
      setState(() => _address = address);
    }
  }

  Future<void> _initializeLocation() async {
    try {
      // Check if location service is enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          AppHelpers.showErrorSnackbar(
            context,
            'Location services are disabled. Please enable GPS to continue.',
          );
        }
        await Geolocator.openLocationSettings();
        return;
      }

      // Check and request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) {
          AppHelpers.showErrorSnackbar(
            context,
            'Location permission denied. Please grant permission to see the map centered on your position.',
          );
        }
        return;
      }

      // Get current position
      final current = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        setState(() {
          _isLocationLoading = false;
          _initialCameraPosition = CameraPosition(
            target: LatLng(current.latitude, current.longitude),
            zoom: 16,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLocationLoading = false);
        AppHelpers.showErrorSnackbar(
          context,
          'Failed to get current location: $e',
        );
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onMapTapped(LatLng position) {
    setState(() {
      _selectedLocation = position;
    });
    _getAddress();
  }

  void _addReminderField() {
    setState(() {
      _reminderControllers.add(TextEditingController());
      _reminderDates.add(null);
    });
  }

  void _removeReminderField(int index) {
    if (_reminderControllers.length > 1) {
      setState(() {
        _reminderControllers[index].dispose();
        _reminderControllers.removeAt(index);
        _reminderDates.removeAt(index);
      });
    }
  }

  Future<void> _selectReminderDate(int index) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDates[index] ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _reminderDates[index] = picked;
      });
    }
  }

  Future<void> _saveLocation() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocation == null) {
      AppHelpers.showErrorSnackbar(context, 'Please select a location on map');
      return;
    }

    // Get non-empty reminders
    final reminders = _reminderControllers
        .where((controller) => controller.text.trim().isNotEmpty)
        .map((controller) => controller.text.trim())
        .toList();

    if (reminders.isEmpty) {
      AppHelpers.showErrorSnackbar(context, 'Please add at least one reminder');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          AppHelpers.showErrorSnackbar(
            context,
            'Please log in to add locations',
          );
          Navigator.of(context).pop();
        }
        return;
      }

      print('User authenticated: ${user.uid}');
      print('User email: ${user.email}');

      // Create location
      final location = LocationModel(
        id: '',
        userId: user.uid,
        name: _nameController.text.trim(),
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
        radius: _radius,
        address: _address,
        createdAt: DateTime.now(),
        reminderCount: reminders.length,
        reminders: reminders,
      );

      // Save location
      final locationController = ref.read(locationControllerProvider.notifier);
      final locationId = await locationController.addLocation(location);

      if (locationId == null) {
        throw Exception('Failed to add location');
      }

      // Save reminders
      final reminderController = ref.read(reminderControllerProvider.notifier);
      for (int i = 0; i < reminders.length; i++) {
        final reminder = ReminderModel(
          id: '',
          locationId: locationId,
          title: reminders[i],
          createdAt: DateTime.now(),
          reminderDate: _reminderDates[i],
          hasTriggeredToday: false,
        );
        await reminderController.addReminder(user.uid, reminder);
      }

      if (mounted) {
        AppHelpers.showSuccessSnackbar(
          context,
          '✅ Location added successfully.',
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        AppHelpers.showErrorSnackbar(
          context,
          'Failed to add location: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Map
          if (!_isLocationLoading)
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: _initialCameraPosition,
              onTap: _onMapTapped,
              markers: _selectedLocation != null
                  ? {
                      Marker(
                        markerId: const MarkerId('selected'),
                        position: _selectedLocation!,
                      ),
                    }
                  : {},
              circles: _selectedLocation != null
                  ? {
                      Circle(
                        circleId: const CircleId('radius'),
                        center: _selectedLocation!,
                        radius: _radius,
                        fillColor: AppColors.primary.withOpacity(0.2),
                        strokeColor: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    }
                  : {},
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),

          // Loading indicator while fetching location
          if (_isLocationLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.05),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),

          // Top Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.all(AppSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  boxShadow: const [AppShadows.md],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Add Location',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.4,
            minChildSize: 0.2,
            maxChildSize: 0.8,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xl),
                  ),
                  boxShadow: const [AppShadows.lg],
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // Form
                    Expanded(
                      child: Form(
                        key: _formKey,
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            // Location Name
                            InputField(
                              label: 'Location Name',
                              hint: 'e.g., Home, Office, Gym',
                              controller: _nameController,
                              prefixIcon: const Icon(Icons.location_on),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter a location name';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: AppSpacing.md),

                            // Address Display
                            if (_address != null) ...[
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.place,
                                      size: 20,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Text(
                                        _address!,
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],

                            // Radius Slider
                            Text(
                              'Radius: ${AppHelpers.formatDistance(_radius)}',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Slider(
                              value: _radius,
                              min: AppConstants.minGeofenceRadius,
                              max: AppConstants.maxGeofenceRadius,
                              divisions: 45,
                              label: AppHelpers.formatDistance(_radius),
                              onChanged: (value) {
                                setState(() => _radius = value);
                              },
                            ),

                            const SizedBox(height: AppSpacing.md),

                            // Reminders Section
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Reminders',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _addReminderField,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add'),
                                ),
                              ],
                            ),

                            const SizedBox(height: AppSpacing.sm),

                            // Reminder Fields
                            ..._reminderControllers.asMap().entries.map((
                              entry,
                            ) {
                              final index = entry.key;
                              final controller = entry.value;
                              final selectedDate = _reminderDates[index];

                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: InputField(
                                            hint: 'Enter reminder',
                                            controller: controller,
                                            prefixIcon: const Icon(
                                              Icons.check_circle_outline,
                                            ),
                                          ),
                                        ),
                                        if (_reminderControllers.length > 1)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.remove_circle,
                                            ),
                                            color: AppColors.error,
                                            onPressed: () =>
                                                _removeReminderField(index),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    // Date Picker Button
                                    InkWell(
                                      onTap: () => _selectReminderDate(index),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.md,
                                          vertical: AppSpacing.sm,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.grey.shade800
                                              : Colors.grey.shade100,
                                          border: Border.all(
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.grey.shade600
                                                : Colors.grey.shade300,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today,
                                              size: 18,
                                              color: selectedDate == null
                                                  ? Colors.grey
                                                  : AppColors.primary,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            Text(
                                              selectedDate == null
                                                  ? 'Select date (optional)'
                                                  : 'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: selectedDate == null
                                                    ? Colors.grey
                                                    : Theme.of(
                                                            context,
                                                          ).brightness ==
                                                          Brightness.dark
                                                    ? Colors.white
                                                    : Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: AppSpacing.lg),

                            // Save Button
                            CustomButton(
                              text: 'Save Location',
                              onPressed: _isLoading ? null : _saveLocation,
                              isLoading: _isLoading,
                              icon: Icons.save,
                              backgroundColor: AppColors.primary,
                            ),

                            const SizedBox(height: AppSpacing.md),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final controller in _reminderControllers) {
      controller.dispose();
    }
    _mapController?.dispose();
    super.dispose();
  }
}
