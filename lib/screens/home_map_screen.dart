import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';
import '../providers/location_provider.dart';
import '../services/location_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/location_card.dart';
import 'add_location_screen.dart';

/// Home Map Screen with Google Maps
class HomeMapScreen extends ConsumerStatefulWidget {
  const HomeMapScreen({super.key});
  
  @override
  ConsumerState<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends ConsumerState<HomeMapScreen> {
  GoogleMapController? _mapController;
  final LocationService _locationService = LocationService();
  
  Position? _currentPosition;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }
  
  Future<void> _initializeLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      if (position != null) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
        });
        
        // Move camera to current location
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(
            LatLng(position.latitude, position.longitude),
          ),
        );
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Failed to get location');
      }
    }
  }
  
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    if (_currentPosition != null) {
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          AppConstants.defaultZoom,
        ),
      );
    }
  }
  
  void _updateMarkers(List<LocationModel> locations) {
    final markers = <Marker>{};
    final circles = <Circle>{};
    
    for (final location in locations) {
      // Add marker
      markers.add(
        Marker(
          markerId: MarkerId(location.id),
          position: location.latLng,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
          infoWindow: InfoWindow(
            title: location.name,
            snippet: '${location.reminderCount} reminders',
            onTap: () => _navigateToLocationDetails(location),
          ),
          onTap: () => _showLocationBottomSheet(location),
        ),
      );
      
      // Add circle for geofence radius
      circles.add(
        Circle(
          circleId: CircleId(location.id),
          center: location.latLng,
          radius: location.radius,
          fillColor: AppColors.primary.withOpacity(0.15),
          strokeColor: AppColors.primary.withOpacity(0.5),
          strokeWidth: 2,
        ),
      );
    }
    
    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }
  
  Future<void> _goToCurrentLocation() async {
    if (_mapController == null) return;
    
    final position = await _locationService.getCurrentPosition();
    if (position != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(position.latitude, position.longitude),
          AppConstants.defaultZoom,
        ),
      );
      
      setState(() => _currentPosition = position);
    }
  }
  
  void _showLocationBottomSheet(LocationModel location) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocationCard(
              location: location,
              onTap: () {
                Navigator.pop(context);
                _navigateToLocationDetails(location);
              },
            ),
          ],
        ),
      ),
    );
  }
  
  void _navigateToLocationDetails(LocationModel location) {
    ref.read(selectedLocationProvider.notifier).state = location;
    Navigator.of(context).pushNamed(
      AppConstants.locationDetailsRoute,
      arguments: location,
    );
  }
  
  void _navigateToAddLocation() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddLocationScreen(
          initialPosition: _currentPosition,
        ),
      ),
    );
    
    if (result == true) {
      if (mounted) {
        AppHelpers.showSuccessSnackbar(context, 'Location added successfully');
      }
    }
  }
  
  void _navigateToNotifications() {
    Navigator.of(context).pushNamed(AppConstants.notificationsRoute);
  }
  
  void _navigateToSettings() {
    Navigator.of(context).pushNamed(AppConstants.settingsRoute);
  }
  
  void _showMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
                _navigateToNotifications();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                _navigateToSettings();
              },
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(locationsProvider);
    
    // Update markers when locations change
    locationsAsync.whenData((locations) {
      _updateMarkers(locations);
    });
    
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: _currentPosition != null
                        ? LatLng(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                          )
                        : const LatLng(
                            AppConstants.defaultLatitude,
                            AppConstants.defaultLongitude,
                          ),
                    zoom: AppConstants.defaultZoom,
                  ),
                  markers: _markers,
                  circles: _circles,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                ),
          
          // App Bar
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
                      icon: const Icon(Icons.menu),
                      onPressed: _showMenu,
                    ),
                    const Expanded(
                      child: Text(
                        AppConstants.appName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: _navigateToNotifications,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Floating Action Buttons
          Positioned(
            bottom: AppSpacing.xl,
            right: AppSpacing.md,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Current Location Button
                FloatingActionButton.small(
                  heroTag: 'current_location',
                  onPressed: _goToCurrentLocation,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  foregroundColor: AppColors.primary,
                  child: const Icon(Icons.my_location),
                ),
                
                const SizedBox(height: AppSpacing.sm),
                
                // Add Location Button
                FloatingActionButton(
                  heroTag: 'add_location',
                  onPressed: _navigateToAddLocation,
                  child: const Icon(Icons.add_location),
                ),
              ],
            ),
          ),
          
          // Locations List (Optional)
          locationsAsync.when(
            data: (locations) {
              if (locations.isEmpty) {
                return Positioned(
                  bottom: AppSpacing.xl,
                  left: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: const [AppShadows.md],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_off, size: 32),
                        SizedBox(height: AppSpacing.sm),
                        Text('No locations yet'),
                        Text('Tap + to add one'),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}

