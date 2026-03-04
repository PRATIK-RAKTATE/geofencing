import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/constants.dart';

/// Simple Map Picker Screen that returns a LatLng when user confirms selection
class MapPickerScreen extends StatefulWidget {
  final LatLng? initialPosition;

  const MapPickerScreen({super.key, this.initialPosition});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng? _selected;

  @override
  void initState() {
    super.initState();
    // If an initial position was provided, preselect it.
    _selected = widget.initialPosition;
  }

  void _onMapCreated(GoogleMapController controller) {
    // Controller intentionally unused for now. Kept to satisfy GoogleMap onMapCreated.
  }

  void _onTap(LatLng pos) {
    setState(() => _selected = pos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick location'),
        actions: [
          TextButton(
            onPressed: _selected == null
                ? null
                : () => Navigator.of(context).pop(_selected),
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: GoogleMap(
        onMapCreated: _onMapCreated,
        initialCameraPosition: CameraPosition(
          target: widget.initialPosition ?? const LatLng(20.5937, 78.9629),
          // If we're centering on India default to a country-level zoom.
          zoom: widget.initialPosition != null ? AppConstants.defaultZoom : 5,
        ),
        onTap: _onTap,
        markers: _selected != null
            ? {Marker(markerId: const MarkerId('picked'), position: _selected!)}
            : {},
      ),
    );
  }
}
