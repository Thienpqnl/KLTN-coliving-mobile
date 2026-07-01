import 'package:dio/dio.dart';

class MissingPreferencesException implements Exception {
  final String message;

  MissingPreferencesException([this.message = 'Vui lòng điền thông tin sở thích trước']);

  @override
  String toString() => message;
}

bool isMissingPreferencesError(DioException error) {
  if (error.response?.statusCode != 400) return false;
  final data = error.response?.data;
  if (data is! Map<String, dynamic>) return false;
  final apiError = data['error']?.toString() ?? '';
  return apiError.contains('sở thích');
}

String extractApiErrorMessage(dynamic error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) return data['message'] as String;
      if (data['error'] is String) return data['error'] as String;
    }
    return error.message ?? 'Đã xảy ra lỗi kết nối';
  }
  return error.toString();
}
