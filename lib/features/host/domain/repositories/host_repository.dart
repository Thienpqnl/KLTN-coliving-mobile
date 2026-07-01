import 'package:flutter_application_kltn/features/host/data/models/host_ai_evaluate_model.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_dashboard_data.dart';
import 'package:flutter_application_kltn/features/host/data/models/host_occupant_model.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_booking_entity.dart';
import 'package:flutter_application_kltn/features/host/domain/entities/host_stats_entity.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';

abstract class HostRepository {
  Future<List<RoomModel>> getHostRooms();
  Future<Map<String, dynamic>> createNewRoom(Map<String, dynamic> roomdata);
  Future<List<HostBookingEntity>> getHostBookings();
  Future<HostStatsEntity> getHostStats();
  Future<HostDashboardData> getHostDashboardData();
  Future<HostAiEvaluateModel> evaluateApplicant(String userId, String roomId);
  Future<List<HostOccupantModel>> getRoomOccupants(String roomId);
  Future<HostOccupantModel> getOccupantDetail(String occupancyId);
  Future<List<HostOccupantModel>> getRoomOccupancyHistory(String roomId);
  Future<RoomModel> getRoomDetail(String roomId);
}
