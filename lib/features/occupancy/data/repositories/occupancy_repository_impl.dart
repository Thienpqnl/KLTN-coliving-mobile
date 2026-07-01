import '../../domain/entities/occupancy.dart';
import '../../domain/repositories/occupancy_repository.dart';
import '../datasources/occupancy_remote_datasource.dart';

class OccupancyRepositoryImpl implements OccupancyRepository {
  final OccupancyRemoteDataSource remoteDataSource;

  OccupancyRepositoryImpl({required this.remoteDataSource});

  @override
  Future<OccupancyResponse> getOccupancy() async {
    return await remoteDataSource.fetchOccupancy();
  }
}
