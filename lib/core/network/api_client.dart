import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// HTTP client cho Next.js API: http://localhost:3000/api
class ApiClient {
  late final Dio dio;

  ApiClient({required TokenStorage tokenStorage}) {
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://192.168.1.73:3000/api',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) => dio.get(path, queryParameters: queryParameters);

  Future<Response<dynamic>> post(String path, {dynamic data}) =>
      dio.post(path, data: data);

  Future<Response<dynamic>> put(String path, {dynamic data}) =>
      dio.put(path, data: data);

  Future<Response<dynamic>> delete(String path) => dio.delete(path);
}
