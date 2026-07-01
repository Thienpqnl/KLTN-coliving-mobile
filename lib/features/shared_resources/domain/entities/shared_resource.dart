class SharedResourceEntity {
  final String id;
  final String roomId;
  final String ownerId;
  final String description;
  final String name;
  final String type;
  final String status;
  final bool requiresApproval;
  final int maxDurationMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ResourceBookingEntity> resourceBookings;

  SharedResourceEntity({
    required this.id,
    required this.roomId,
    required this.ownerId,
    required this.description,
    required this.name,
    required this.type,
    required this.status,
    required this.requiresApproval,
    required this.maxDurationMinutes,
    required this.createdAt,
    required this.updatedAt,
    required this.resourceBookings,
  });
}

class ResourceBookingEntity {
  final String id;
  final String resourceId;
  final String userId;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  ResourceBookingEntity({
    required this.id,
    required this.resourceId,
    required this.userId,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
}
