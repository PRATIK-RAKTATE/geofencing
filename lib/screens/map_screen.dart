import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/location_model.dart';
import '../providers/location_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/app_drawer.dart';

/// A standalone Google Map screen that:
/// - Requests location permission with geolocator
/// - Centers camera on user's current location
/// - Listens to location updates and animates camera
/// - Enables myLocation, myLocationButton and zoom gestures
/// - Shows a loading indicator until the map is ready and a location is obtained
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  StreamSubscription<Position>? _positionSubscription;
  MapType _mapType = MapType.normal;

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
    zoom: AppConstants.defaultZoom,
  );

  bool _mapReady = false;
  bool _hasLocation = false;
  bool _requestInFlight = false;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    _ensurePermissionsAndInit();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _ensurePermissionsAndInit() async {
    if (_requestInFlight) return;
    _requestInFlight = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          AppHelpers.showErrorSnackbar(
            context,
            'Location services are disabled. Please enable GPS to continue.',
          );
        }
        await Geolocator.openLocationSettings();
      }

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

      final current = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        setState(() {
          _hasLocation = true;
          _initialCameraPosition = CameraPosition(
            target: LatLng(current.latitude, current.longitude),
            zoom: 16,
          );
        });
      }

      _positionSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5, // meters
            ),
          ).listen((pos) {
            if (_mapController == null) return;
            _mapController!.animateCamera(
              CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
            );
          });
    } catch (e) {
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Failed to initialize map: $e');
      }
    } finally {
      _requestInFlight = false;
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    setState(() => _mapReady = true);
  }

  void _toggleMapType() {
    setState(() {
      _mapType = _mapType == MapType.normal
          ? MapType.satellite
          : MapType.normal;
    });
  }

  void _refreshOverlays(List<LocationModel> locations) {
    final newMarkers = <Marker>{};
    final newCircles = <Circle>{};
    for (final location in locations) {
      final reminderCount = location.reminders?.length ?? 0;
      newMarkers.add(
        Marker(
          markerId: MarkerId(location.id),
          position: LatLng(location.latitude, location.longitude),
          // Use one consistent color for all markers (previous default)
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueViolet,
          ),
          infoWindow: InfoWindow(
            title: location.name,
            snippet: '$reminderCount reminder${reminderCount == 1 ? '' : 's'}',
          ),
        ),
      );

      newCircles.add(
        Circle(
          circleId: CircleId(location.id),
          center: LatLng(location.latitude, location.longitude),
          radius: location.radius,
          fillColor: AppColors.primary.withOpacity(0.15),
          strokeColor: AppColors.primary.withOpacity(0.5),
          strokeWidth: 2,
        ),
      );
    }

    if (mounted) {
      setState(() {
        _markers = newMarkers;
        _circles = newCircles;
      });
    }

    // Start/update geofence monitoring
    final controller = ref.read(locationControllerProvider.notifier);
    controller.startMonitoring();
  }

  String _getGreeting() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final display = (user.displayName != null && user.displayName!.isNotEmpty)
          ? user.displayName!.split(' ').first
          : (user.email != null ? user.email!.split('@').first : 'There');
      return 'Hi, $display 👋';
    }
    return 'Hi 👋';
  }

  @override
  Widget build(BuildContext context) {
    final isReadyToShowMap = _mapReady || _hasLocation;
    final locationsAsync = ref.watch(locationsProvider);
    locationsAsync.whenData((locations) => _refreshOverlays(locations));

    return Scaffold(
      appBar: AppBar(title: Text(_getGreeting()), centerTitle: false),
      drawer: AppDrawer(
        current: 'map',
        onMap: () => Navigator.pop(context),
        onLocations: () => Navigator.pushNamed(context, '/my-locations'),
        onVisited: () => Navigator.pushNamed(context, '/visited-locations'),
        onAlerts: () => Navigator.pushNamed(context, '/alerts'),
        onTasks: () => Navigator.pushNamed(context, '/my-reminders'),
        onSettings: () =>
            Navigator.pushNamed(context, AppConstants.settingsRoute),
        onHelp: () => Navigator.pushNamed(context, '/help'),
      ),
      body: Stack(
        children: [
          // Map
          if (isReadyToShowMap)
            GoogleMap(
              initialCameraPosition: _initialCameraPosition,
              onMapCreated: _onMapCreated,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: false,
              zoomGesturesEnabled: true,
              compassEnabled: true,
              mapToolbarEnabled: false,
              mapType: _mapType,
              markers: _markers,
              circles: _circles,
            ),

          // Loading overlay while waiting for map/location
          if (!isReadyToShowMap)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.05),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),

          // Top-right mini actions
          Positioned(
            right: 16,
            top: MediaQuery.of(context).padding.top + 72,
            child: Column(
              children: [
                _miniFab(icon: Icons.my_location, onTap: _recenter),
                const SizedBox(height: 12),
                _miniFab(icon: Icons.layers, onTap: _toggleMapType),
              ],
            ),
          ),

          // Beautiful Animated Add Location FAB
          Positioned(
            right: 16,
            bottom: 16,
            child: _buildAnimatedAddLocationButton(),
          ),
        ],
      ),
    );
  }

  Future<void> _recenter() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(pos.latitude, pos.longitude), zoom: 17),
        ),
      );
    } catch (e) {
      if (mounted) {
        AppHelpers.showErrorSnackbar(context, 'Unable to recenter: $e');
      }
    }
  }

  Widget _buildAnimatedAddLocationButton() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              gradient: const LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.full),
                onTap: () =>
                    Navigator.pushNamed(context, AppConstants.addLocationRoute),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_location_alt,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Text(
                        'Add Location',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _miniFab({required IconData icon, required VoidCallback onTap}) {
  return Material(
    color: Colors.white,
    shape: const CircleBorder(),
    elevation: 3,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, color: AppColors.primary),
      ),
    ),
  );
}
