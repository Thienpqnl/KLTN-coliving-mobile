import '../../domain/entities/shared_resource.dart';
import '../../domain/repositories/shared_resource_repository.dart';
import '../datasources/shared_resource_remote_datasource.dart';

class SharedResourceRepositoryImpl implements SharedResourceRepository {
  final SharedResourceRemoteDataSource remoteDataSource;

  SharedResourceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<SharedResourceEntity>> getSharedResources(String roomId) async {
    return await remoteDataSource.fetchSharedResources(roomId);
  }

  @override
  Future<SharedResourceEntity> createBooking({
    required String resourceId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String roomId,
  }) async {
    return await remoteDataSource.createBooking(
      resourceId: resourceId,
      title: title,
      startTime: startTime,
      endTime: endTime,
      roomId: roomId,
    );
  }

  @override
  Future<SharedResourceEntity> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    return await remoteDataSource.updateBookingStatus(bookingId, status);
  }
}
