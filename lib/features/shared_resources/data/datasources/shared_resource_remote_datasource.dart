import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';

import '../model/shared_resource_model.dart';

abstract class SharedResourceRemoteDataSource {
  Future<List<SharedResourceModel>> fetchSharedResources(String roomId);
  Future<SharedResourceModel> createBooking({
    required String resourceId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String roomId,
  });
  Future<SharedResourceModel> updateBookingStatus(
    String bookingId,
    String status,
  );
}

class SharedResourceRemoteDataSourceImpl
    implements SharedResourceRemoteDataSource {
  final ApiClient apiClient;

  SharedResourceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<SharedResourceModel>> fetchSharedResources(String roomId) async {
    try {
      final response = await apiClient.get(
        '/rooms/$roomId/shared-resources/bookings',
      );
      final data = response.data['data'] as List<dynamic>;
      return SharedResourceModel.fromJsonList(data);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<SharedResourceModel> createBooking({
    required String resourceId,
    required String title,
    required DateTime startTime,
    required DateTime endTime,
    required String roomId,
  }) async {
    try {
      final response = await apiClient.post(
        '/rooms/$roomId/shared-resources/bookings',
        data: {
          'resourceId': resourceId,
          'title': title,
          'startTime': startTime.toIso8601String(),
          'endTime': endTime.toIso8601String(),
        },
      );
      return SharedResourceModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<SharedResourceModel> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    try {
      final response = await apiClient.put(
        '/shared-resources/bookings/$bookingId',
        data: {'status': status},
      );
      return SharedResourceModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}
