import '../entities/occupancy.dart';

abstract class OccupancyRepository {
  Future<OccupancyResponse> getOccupancy();
}
