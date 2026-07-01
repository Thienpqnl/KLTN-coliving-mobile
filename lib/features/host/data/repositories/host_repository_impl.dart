import 'package:flutter_application_kltn/features/host/data/datasources/host_remove_datasources.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_ai_evaluate_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_booking_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_dashboard_data.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_occupant_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_stats_model.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_booking_entity.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_stats_entity.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';

class HostRepositoryImpl implements HostRepository {
  final HostRemoteDataSource remoteDataSource;
  HostRepositoryImpl({required this.remoteDataSource});
  @override
  Future<List<RoomModel>> getHostRooms() async {
    try {
      final roomModels = await remoteDataSource.fetchHostRooms();
      return roomModels;
    } catch (e) {
      throw Exception('Không thể tải danh sách phòng: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> createNewRoom(
    Map<String, dynamic> roomData,
  ) async {
    try {
      final responseData = await remoteDataSource.createRoom(roomData);
      return responseData;
    } catch (e) {
      throw Exception('Đăng tải phòng thất bại: ${e.toString()}');
    }
  }

  @override
  Future<List<HostBookingEntity>> getHostBookings() async {
    try {
      final bookingModels = await remoteDataSource.fetchHostBookings();
      return bookingModels;
    } catch (e) {
      throw Exception('Không thể lấy danh sách đơn đặt phòng: ${e.toString()}');
    }
  }

  @override
  Future<HostStatsEntity> getHostStats() async {
    try {
      final statsModel = await remoteDataSource.fetchHostStats();
      return statsModel;
    } catch (e) {
      throw Exception('Không thể lấy số liệu thống kê: ${e.toString()}');
    }
  }

  @override
  Future<HostDashboardData> getHostDashboardData() async {
    try {
      final results = await Future.wait([
        remoteDataSource.fetchHostStats(),
        remoteDataSource.fetchHostBookings(),
      ]);

      final statsModel = results[0] as HostStatsModel;
      final bookingModels = results[1] as List<HostBookingModel>;
      final statsEntity = statsModel.toEntity();
      final bookingEntities = bookingModels.map((m) => m.toEntity()).toList();
      return HostDashboardData(stats: statsEntity, bookings: bookingEntities);
    } catch (e) {
      throw Exception('Failed to load dashboard data: $e');
    }
  }

  @override
  Future<HostAiEvaluateModel> evaluateApplicant(
    String userId,
    String roomId,
  ) async {
    try {
      return await remoteDataSource.fetchEvaluateApplicant(userId, roomId);
    } catch (e) {
      throw Exception('Không thể đối soát dữ liệu AI: ${e.toString()}');
    }
  }

  @override
  Future<List<HostOccupantModel>> getRoomOccupants(String roomId) async {
    try {
      return await remoteDataSource.fetchRoomOccupants(roomId);
    } catch (e) {
      throw Exception(
        'Không thể tải danh sách người ở hiện tại: ${e.toString()}',
      );
    }
  }

  @override
  Future<HostOccupantModel> getOccupantDetail(String occupancyId) async {
    try {
      return await remoteDataSource.fetchOccupantDetail(occupancyId);
    } catch (e) {
      throw Exception('Không thể lấy chi tiết hồ sơ cư trú: ${e.toString()}');
    }
  }

  @override
  Future<List<HostOccupantModel>> getRoomOccupancyHistory(String roomId) async {
    try {
      return await remoteDataSource.fetchRoomOccupancyHistory(roomId);
    } catch (e) {
      throw Exception(
        'Không thể tải lịch sử cư trú của phòng: ${e.toString()}',
      );
    }
  }

  @override
  Future<RoomModel> getRoomDetail(String roomId) async {
    try {
      return await remoteDataSource.fetchRoomDetail(roomId);
    } catch (e) {
      throw Exception('Không thể tải chi tiết phòng: ${e.toString()}');
    }
  }
}
