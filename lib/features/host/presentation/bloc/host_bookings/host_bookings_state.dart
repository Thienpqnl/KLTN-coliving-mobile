import 'package:flutter_application_kltn/features/host/data/models/host_ai_evaluate_model.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_booking_entity.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_stats_entity.dart';

abstract class HostBookingsState {
  const HostBookingsState();
}

class HostBookingsInitial extends HostBookingsState {}

class HostBookingsLoading extends HostBookingsState {}

class HostDashboardLoaded extends HostBookingsState {
  final List<HostBookingEntity> bookings;
  final HostStatsEntity stats;

  const HostDashboardLoaded({required this.bookings, required this.stats});
}

class HostBookingsFailure extends HostBookingsState {
  final String error;
  const HostBookingsFailure(this.error);
}

class HostAiEvaluateLoading extends HostBookingsState {}

class HostAiEvaluateLoaded extends HostBookingsState {
  final HostAiEvaluateModel report;
  HostAiEvaluateLoaded(this.report);
}
