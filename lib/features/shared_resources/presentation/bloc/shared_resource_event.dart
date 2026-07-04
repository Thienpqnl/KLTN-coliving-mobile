abstract class SharedResourceEvent {}

class FetchSharedResources extends SharedResourceEvent {
  final String roomId;
  FetchSharedResources(this.roomId);
}

class RefreshSharedResources extends SharedResourceEvent {
  final String roomId;
  RefreshSharedResources(this.roomId);
}

class CreateBooking extends SharedResourceEvent {
  final String resourceId;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  CreateBooking({
    required this.resourceId,
    required this.title,
    required this.startTime,
    required this.endTime,
  });
}

class UpdateBookingStatus extends SharedResourceEvent {
  final String bookingId;
  final String status;
  UpdateBookingStatus({required this.bookingId, required this.status});
}
