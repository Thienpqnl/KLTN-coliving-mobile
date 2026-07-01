class HostOccupantModel {
  final String id;
  final String roomId;
  final String userId;
  final String joinedAt;
  final String status;
  final String? terminatedAt;
  final String? terminationReason;
  final Map<String, dynamic> user;
  final Map<String, dynamic>? room;

  HostOccupantModel({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.joinedAt,
    required this.status,
    this.terminatedAt,
    this.terminationReason,
    required this.user,
    this.room,
  });

  factory HostOccupantModel.fromJson(Map<String, dynamic> json) {
    return HostOccupantModel(
      id: json['id'] ?? '',
      roomId: json['roomId'] ?? '',
      userId: json['userId'] ?? '',
      joinedAt: json['joinedAt'] ?? '',
      status: json['status'] ?? '',
      terminatedAt: json['terminatedAt'],
      terminationReason: json['terminationReason'],
      user: json['user'] as Map<String, dynamic>? ?? {},
      room: json['room'] as Map<String, dynamic>?,
    );
  }
}
