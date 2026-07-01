import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../features/room/domain/entities/room.dart';
import '../../config/map_config.dart';

class RoomsMap extends StatefulWidget {
  final List<RoomEntity> rooms;
  final ValueChanged<RoomEntity> onSelectRoom;
  final double height;

  const RoomsMap({
    super.key,
    required this.rooms,
    required this.onSelectRoom,
    this.height = 320,
  });

  @override
  State<RoomsMap> createState() => _RoomsMapState();
}

class _RoomsMapState extends State<RoomsMap> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  bool _isMapCreated = false;
  bool _isReadyToRender = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isReadyToRender = true;
          _buildMarkers();
        });
      }
    });
  }

  @override
  void didUpdateWidget(RoomsMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Chỉ xử lý lại marker nếu thực sự danh sách phòng thay đổi giá trị pointer
    if (oldWidget.rooms != widget.rooms) {
      _buildMarkers();
      _moveToCenter(); // Tự động dời camera đến vùng có các phòng mới nếu cần
    }
  }

  void _buildMarkers() {
    final markers = <Marker>{};

    for (final room in widget.rooms) {
      if (!room.hasLocation) continue;

      final priceLabel = room.price >= 1000000
          ? '${(room.price / 1000000).round()}Tr'
          : '${(room.price / 1000).round()}K';

      markers.add(
        Marker(
          markerId: MarkerId(room.id),
          position: LatLng(room.latitude!, room.longitude!),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(
            title: room.name,
            snippet: '$priceLabel/tháng',
          ),
          onTap: () {
            widget.onSelectRoom(room);
            _mapController?.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(room.latitude!, room.longitude!),
                16,
              ),
            );
          },
        ),
      );
    }

    if (mounted) {
      setState(() => _markers = markers);
    }
  }

  // Hàm di chuyển camera an toàn thông qua Controller sau khi map đã sẵn sàng
  void _moveToCenter() {
    if (_mapController == null || !_isMapCreated) return;

    final locatedRooms = widget.rooms.where((r) => r.hasLocation).toList();
    if (locatedRooms.isEmpty) return;

    final avgLat =
        locatedRooms.map((r) => r.latitude!).reduce((a, b) => a + b) /
        locatedRooms.length;
    final avgLng =
        locatedRooms.map((r) => r.longitude!).reduce((a, b) => a + b) /
        locatedRooms.length;

    _mapController!.animateCamera(
      CameraUpdate.newLatLng(LatLng(avgLat, avgLng)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locatedCount = widget.rooms.where((r) => r.hasLocation).length;
    if (!_isReadyToRender || locatedCount == 0) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(
            locatedCount == 0
                ? 'Chưa có phòng nào có tọa độ trên bản đồ'
                : 'Đang tải bản đồ...',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }
    return SizedBox(
      height: widget.height,
      child: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(MapConfig.defaultLat, MapConfig.defaultLng),
          zoom: 12,
        ),
        markers: _markers,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapType: MapType.normal,
        onMapCreated: (controller) {
          _mapController = controller;
          _isMapCreated = true;

          // Sau khi map dựng xong hoàn toàn, dịch mượt camera về trung tâm các phòng
          Future.delayed(const Duration(milliseconds: 300), () {
            _moveToCenter();
          });
        },
      ),
    );
  }
}
