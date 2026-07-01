import '../../domain/entities/shared_resource.dart';

class SharedResourceModel extends SharedResourceEntity {
  SharedResourceModel({
    required super.id,
    required super.roomId,
    required super.ownerId,
    required super.description,
    required super.name,
    required super.type,
    required super.status,
    required super.requiresApproval,
    required super.maxDurationMinutes,
    required super.createdAt,
    required super.updatedAt,
    required super.resourceBookings,
  });

  factory SharedResourceModel.fromJson(Map<String, dynamic> json) {
    final bookings = json['resourceBookings'] as List<dynamic>? ?? [];
    
    return SharedResourceModel(
      id: json['id']?.toString() ?? '',
      roomId: json['roomId']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      requiresApproval: json['requiresApproval'] as bool? ?? false,
      maxDurationMinutes: json['maxDurationMinutes'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt']?.toString() ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt']?.toString() ?? DateTime.now().toIso8601String()),
      resourceBookings: bookings
          .map((e) => ResourceBookingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static List<SharedResourceModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((e) => SharedResourceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class ResourceBookingModel extends ResourceBookingEntity {
  ResourceBookingModel({
    required super.id,
    required super.resourceId,
    required super.userId,
    required super.title,
    required super.startTime,
    required super.endTime,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ResourceBookingModel.fromJson(Map<String, dynamic> json) {
    return ResourceBookingModel(
      id: json['id']?.toString() ?? '',
      resourceId: json['resourceId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      startTime: DateTime.parse(json['startTime']?.toString() ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['endTime']?.toString() ?? DateTime.now().toIso8601String()),
      status: json['status']?.toString() ?? '',
      createdAt: DateTime.parse(json['createdAt']?.toString() ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }
}
