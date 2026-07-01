abstract class HostBookingsEvent {
  const HostBookingsEvent();
}

class FetchHostDashboardData extends HostBookingsEvent {}

class EvaluateApplicantEvent extends HostBookingsEvent {
  final String userId;
  final String roomId;
  EvaluateApplicantEvent({required this.userId, required this.roomId});
}
