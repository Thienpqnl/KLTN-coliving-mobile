class OccupancyEntity {
  final String id;
  final String roomId;
  final String userId;
  final DateTime joinedAt;
  final String status;
  final DateTime? terminatedAt;
  final String? terminationReason;
  final String? notes;
  final RoomInfo room;

  OccupancyEntity({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.joinedAt,
    required this.status,
    this.terminatedAt,
    this.terminationReason,
    this.notes,
    required this.room,
  });

  bool get isActive => status == 'ACTIVE';
}

class RoomInfo {
  final String id;
  final String title;
  final String address;

  RoomInfo({
    required this.id,
    required this.title,
    required this.address,
  });
}

class OccupancyResponse {
  final OccupancyEntity? occupancy;
  final List<dynamic> ownedRooms;

  OccupancyResponse({
    this.occupancy,
    required this.ownedRooms,
  });

  bool get hasOccupancy => occupancy != null;
}
