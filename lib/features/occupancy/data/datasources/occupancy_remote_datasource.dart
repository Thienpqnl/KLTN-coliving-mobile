import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';
import 'package:flutter_application_kltn/features/occupancy/domain/entities/occupancy.dart';

import '../model/occupancy_model.dart';

abstract class OccupancyRemoteDataSource {
  Future<OccupancyResponse> fetchOccupancy();
}

class OccupancyRemoteDataSourceImpl implements OccupancyRemoteDataSource {
  final ApiClient apiClient;

  OccupancyRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<OccupancyResponse> fetchOccupancy() async {
    try {
      final response = await apiClient.get('/user/occupancy');
      return OccupancyModel.fromResponseJson(response.data);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}
