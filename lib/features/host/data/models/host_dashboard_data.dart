import 'package:flutter_application_kltn/features/host/domain/entities/host_stats_entity.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_booking_entity.dart';

class HostDashboardData {
  final HostStatsEntity stats;
  final List<HostBookingEntity> bookings;

  HostDashboardData({required this.stats, required this.bookings});
}
