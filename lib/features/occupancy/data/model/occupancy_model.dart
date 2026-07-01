import '../../domain/entities/occupancy.dart';

class OccupancyModel extends OccupancyEntity {
  OccupancyModel({
    required super.id,
    required super.roomId,
    required super.userId,
    required super.joinedAt,
    required super.status,
    super.terminatedAt,
    super.terminationReason,
    super.notes,
    required super.room,
  });

  factory OccupancyModel.fromJson(Map<String, dynamic> json) {
    final roomData = json['room'] as Map<String, dynamic>?;
    
    return OccupancyModel(
      id: json['id']?.toString() ?? '',
      roomId: json['roomId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      joinedAt: DateTime.parse(json['joinedAt']?.toString() ?? DateTime.now().toIso8601String()),
      status: json['status']?.toString() ?? '',
      terminatedAt: json['terminatedAt'] != null
          ? DateTime.parse(json['terminatedAt'])
          : null,
      terminationReason: json['terminationReason']?.toString(),
      notes: json['notes']?.toString(),
      room: RoomInfo(
        id: roomData?['id']?.toString() ?? '',
        title: roomData?['title']?.toString() ?? '',
        address: roomData?['address']?.toString() ?? '',
      ),
    );
  }

  static OccupancyResponse fromResponseJson(Map<String, dynamic> json) {
    final occupancyData = json['occupancy'];
    OccupancyModel? occupancy;
    
    if (occupancyData != null && occupancyData is Map<String, dynamic>) {
      occupancy = OccupancyModel.fromJson(occupancyData);
    }
    
    return OccupancyResponse(
      occupancy: occupancy,
      ownedRooms: json['ownedRooms'] as List<dynamic>? ?? [],
    );
  }
}
