import '../network/api_client.dart';

class GeocodingService {
  final ApiClient apiClient;

  GeocodingService({required this.apiClient});

  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final response = await apiClient.get(
        '/reverse-geocode',
        queryParameters: {'lat': lat, 'lng': lng},
      );
      final data = response.data;
      if (data is Map) {
        return data['address']?.toString() ?? 'Không tìm thấy địa chỉ';
      }
      return 'Không tìm thấy địa chỉ';
    } catch (_) {
      return 'Không tìm thấy địa chỉ';
    }
  }
}
