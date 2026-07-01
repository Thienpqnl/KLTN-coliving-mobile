// features/host/data/models/host_booking_model.dart
import '../../domain/entities/host_booking_entity.dart';

class HostBookingModel extends HostBookingEntity {
  const HostBookingModel({
    required super.id,
    required super.status,
    required super.startDate,
    required super.endDate,
    required super.tenantName,
    required super.tenantEmail,
    required super.tenantPhone,
    required super.roomTitle,
  });

  factory HostBookingModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] as Map<String, dynamic>? ?? {};
    final roomMap = json['room'] as Map<String, dynamic>? ?? {};
    return HostBookingModel(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      startDate: DateTime.parse(
        json['startDate'] as String? ?? DateTime.now().toIso8601String(),
      ),
      endDate: DateTime.parse(
        json['endDate'] as String? ?? DateTime.now().toIso8601String(),
      ),
      tenantName:
          userMap['fullName'] as String? ??
          userMap['name'] as String? ??
          'Khách ẩn danh',
      tenantEmail: userMap['email'] as String? ?? '',
      tenantPhone: userMap['phone'] as String? ?? 'Chưa cập nhật',
      roomTitle: roomMap['title'] as String? ?? 'N/A',
    );
  }
  HostBookingEntity toEntity() {
    return HostBookingEntity(
      id: id,
      status: status,
      startDate: startDate,
      endDate: endDate,
      tenantName: tenantName,
      tenantEmail: tenantEmail,
      tenantPhone: tenantPhone,
      roomTitle: roomTitle,
    );
  }
}
