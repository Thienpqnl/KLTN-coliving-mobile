import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../config/map_config.dart';
import '../../services/geocoding_service.dart';

typedef LocationSelectCallback =
    void Function(double lat, double lng, String address);

class MapPicker extends StatefulWidget {
  final LocationSelectCallback onLocationSelect;
  final double? initialLat;
  final double? initialLng;
  final GeocodingService geocodingService;

  const MapPicker({
    super.key,
    required this.onLocationSelect,
    required this.geocodingService,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  GoogleMapController? _mapController;
  Marker? _marker;
  bool _isLoading = false;
  ({double lat, double lng, String address})? _selectedLocation;

  LatLng get _initialPosition {
    if (widget.initialLat != null && widget.initialLng != null) {
      return LatLng(widget.initialLat!, widget.initialLng!);
    }
    return const LatLng(MapConfig.defaultLat, MapConfig.defaultLng);
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialLat != null && widget.initialLng != null) {
      _marker = _buildMarker(widget.initialLat!, widget.initialLng!);
    }
  }

  Marker _buildMarker(double lat, double lng) {
    return Marker(
      markerId: const MarkerId('selected_location'),
      position: LatLng(lat, lng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
    );
  }

  Future<void> _onMapTap(LatLng position) async {
    setState(() => _isLoading = true);

    final address = await widget.geocodingService.reverseGeocode(
      position.latitude,
      position.longitude,
    );

    if (!mounted) return;

    setState(() {
      _marker = _buildMarker(position.latitude, position.longitude);
      _selectedLocation = (
        lat: position.latitude,
        lng: position.longitude,
        address: address,
      );
      _isLoading = false;
    });

    widget.onLocationSelect(position.latitude, position.longitude, address);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.location_on, color: Colors.orange.shade500, size: 20),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Bấm vào bản đồ để chọn vị trí',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
            if (_isLoading)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.orange.shade500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 280,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _initialPosition,
                zoom: MapConfig.defaultZoom,
              ),
              markers: _marker != null ? {_marker!} : {},
              onMapCreated: (controller) => _mapController = controller,
              onTap: _isLoading ? null : _onMapTap,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),
        ),
        if (_selectedLocation != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vị trí đã chọn:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_selectedLocation!.lat.toStringAsFixed(6)}, '
                  '${_selectedLocation!.lng.toStringAsFixed(6)}',
                  style: TextStyle(fontSize: 13, color: Colors.blue.shade800),
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedLocation!.address,
                  style: TextStyle(fontSize: 13, color: Colors.blue.shade800),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mẹo:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '• Bấm vào bản đồ để xác định vị trí phòng\n'
                '• Hệ thống tự lấy địa chỉ từ tọa độ\n'
                '• Bạn có thể chỉnh sửa địa chỉ ở ô nhập bên dưới',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
