class HostBookingEntity {
  final String id;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final String tenantName;
  final String tenantEmail;
  final String tenantPhone;
  final String roomTitle;

  const HostBookingEntity({
    required this.id,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.tenantName,
    required this.tenantEmail,
    required this.tenantPhone,
    required this.roomTitle,
  });
}
