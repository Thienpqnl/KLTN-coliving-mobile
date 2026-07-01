import '../entities/shared_resource.dart';

abstract class SharedResourceRepository {
  Future<List<SharedResourceEntity>> getSharedResources(String roomId);
  Future<SharedResourceEntity> createBooking({
    required String resourceId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String roomId,
  });
  Future<SharedResourceEntity> updateBookingStatus(
    String bookingId,
    String status,
  );
}
