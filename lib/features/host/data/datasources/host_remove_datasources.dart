import 'package:flutter_application_kltn/features/host/data/models/host_ai_evaluate_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_booking_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_occupant_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_stats_model.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';

abstract class HostRemoteDataSource {
  // Lấy danh sách phòng do Host đăng tải (GET /api/rooms-upload)
  Future<List<RoomModel>> fetchHostRooms();

  // Tạo phòng trọ mới (POST /api/rooms-upload/create)
  Future<Map<String, dynamic>> createRoom(Map<String, dynamic> roomData);

  // Lấy danh sách khách đặt phòng gửi tới Host (GET /api/host/bookings)
  Future<List<HostBookingModel>> fetchHostBookings();

  // Lấy số liệu thống kê doanh thu, tỷ lệ lấp đầy (GET /api/host/bookings/stats)
  Future<HostStatsModel> fetchHostStats();
  // --- THÊM MỚI 4 API ---
  Future<HostAiEvaluateModel> fetchEvaluateApplicant(
    String userId,
    String roomId,
  );
  Future<List<HostOccupantModel>> fetchRoomOccupants(String roomId);
  Future<HostOccupantModel> fetchOccupantDetail(String occupancyId);
  Future<List<HostOccupantModel>> fetchRoomOccupancyHistory(String roomId);

  Future<RoomModel> fetchRoomDetail(String roomId);
}
