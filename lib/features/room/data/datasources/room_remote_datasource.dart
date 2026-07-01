import 'package:dio/dio.dart';
import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';

import '../model/room_model.dart';

abstract class RoomRemoteDataSource {
  Future<List<RoomModel>> fetchRooms(Map<String, dynamic>? queryParams);
  Future<RoomModel> fetchRoomDetail(String roomId);
  Future<List<dynamic>> fetchAIRecommendations({int topK = 10});
  Future<Map<String, dynamic>> fetchCompatibilityDetail(String roomId);
  Future<List<dynamic>> fetchRoommateMatches(String roomId);
}

class RoomRemoteDataSourceImpl implements RoomRemoteDataSource {
  final ApiClient apiClient;

  RoomRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<RoomModel>> fetchRooms(Map<String, dynamic>? queryParams) async {
    try {
      final response = await apiClient.get(
        '/rooms',
        queryParameters: queryParams,
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final List rooms = data['rooms'] as List? ?? [];
      return rooms
          .map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<RoomModel> fetchRoomDetail(String roomId) async {
    try {
      final response = await apiClient.get('/rooms/$roomId');
      return RoomModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<List<dynamic>> fetchAIRecommendations({int topK = 10}) async {
    try {
      final response = await apiClient.get(
        '/recommendations/rooms',
        queryParameters: {'top_k': topK},
      );
      return response.data as List<dynamic>;
    } on DioException catch (e) {
      if (isMissingPreferencesError(e)) {
        throw MissingPreferencesException(extractApiErrorMessage(e));
      }
      throw Exception(extractApiErrorMessage(e));
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<Map<String, dynamic>> fetchCompatibilityDetail(String roomId) async {
    try {
      final response = await apiClient.get('/rooms/$roomId/compatibility');
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      return response.data;
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<List<dynamic>> fetchRoommateMatches(String roomId) async {
    try {
      final response = await apiClient.get(
        '/recommendations/roommates',
        queryParameters: {'room_id': roomId},
      );
      return response.data as List<dynamic>;
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}

// GET /match-roommates/:user_id/:roomId
