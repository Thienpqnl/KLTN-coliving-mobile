import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';
import 'package:flutter_application_kltn/features/host/data/datasources/host_remove_datasources.dart'; // Lưu ý: file name đang sai chính tả "remove" thay vì "remote", bạn nên đổi lại tên file nhé.
import 'package:flutter_application_kltn/features/host/data/models/host_ai_evaluate_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_booking_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_occupant_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_stats_model.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';

class HostRemoteDataSourceImpl implements HostRemoteDataSource {
  final ApiClient apiClient;

  HostRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<RoomModel>> fetchHostRooms() async {
    try {
      final response = await apiClient.get('/rooms-upload');
      final payload = response.data as Map<String, dynamic>;
      print('payload: $payload');
      final dataField = payload['data'] as Map<String, dynamic>? ?? {};
      final List rooms = dataField['rooms'] as List? ?? [];

      return rooms
          .map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<Map<String, dynamic>> createRoom(Map<String, dynamic> roomData) async {
    try {
      final response = await apiClient.post(
        '/rooms-upload/create',
        data: roomData,
      );
      final payload = response.data as Map<String, dynamic>;
      return payload['data'] as Map<String, dynamic>? ?? {};
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<List<HostBookingModel>> fetchHostBookings() async {
    try {
      final response = await apiClient.get('/host/bookings');
      final payload = response.data as Map<String, dynamic>;
      final List bookings = payload['data'] as List? ?? [];

      return bookings
          .map((e) => HostBookingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<HostStatsModel> fetchHostStats() async {
    try {
      final response = await apiClient.get('/host/bookings/stats');
      final payload = response.data as Map<String, dynamic>;
      final statsData = payload['data'] as Map<String, dynamic>? ?? {};
      print('stardata: $statsData');
      return HostStatsModel.fromJson(statsData);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<HostAiEvaluateModel> fetchEvaluateApplicant(
    String userId,
    String roomId,
  ) async {
    try {
      // Endpoint: api/landlord/evaluate-applicant/{userId}/{roomId}
      final response = await apiClient.get(
        '/landlord/evaluate-applicant/$userId/$roomId',
      );
      final payload = response.data as Map<String, dynamic>;
      return HostAiEvaluateModel.fromJson(payload);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<List<HostOccupantModel>> fetchRoomOccupants(String roomId) async {
    try {
      // Endpoint: /api/host/occupancy/rooms/{roomId}
      final response = await apiClient.get('/host/occupancy/rooms/$roomId');
      final payload = response.data as Map<String, dynamic>;
      final List dataList = payload['data'] as List? ?? [];

      return dataList
          .map((e) => HostOccupantModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<HostOccupantModel> fetchOccupantDetail(String occupancyId) async {
    try {
      // Endpoint: /api/host/occupancy/occupants/{id}
      final response = await apiClient.get(
        '/host/occupancy/occupants/$occupancyId',
      );
      final payload = response.data as Map<String, dynamic>;
      print('occupant payload:  $payload');
      final dataField = payload['data'] as Map<String, dynamic>? ?? {};
      return HostOccupantModel.fromJson(dataField);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<RoomModel> fetchRoomDetail(String roomId) async {
    try {
      final response = await apiClient.get('/rooms/$roomId');
      final payload = response.data as Map<String, dynamic>;
      final dataField = payload['data'] as Map<String, dynamic>? ?? {};
      return RoomModel.fromJson(dataField);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<List<HostOccupantModel>> fetchRoomOccupancyHistory(
    String roomId,
  ) async {
    try {
      // Endpoint: /api/host/occupancy/rooms/{roomId}/history
      final response = await apiClient.get(
        '/host/occupancy/rooms/$roomId/history',
      );
      final payload = response.data as Map<String, dynamic>;
      final List dataList = payload['data'] as List? ?? [];

      return dataList
          .map((e) => HostOccupantModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}
