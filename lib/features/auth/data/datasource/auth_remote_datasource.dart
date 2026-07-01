import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';
import 'package:flutter_application_kltn/features/auth/data/model/login_response.dart';
import 'package:flutter_application_kltn/features/auth/domain/entities/user.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  });

  Future<LoginResponseModel> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  });

  Future<UserEntity> getMe();

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      print('response:  $response');
      return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<LoginResponseModel> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      final response = await apiClient.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'fullName': fullName,
          'role': role,
        },
      );
      return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<UserEntity> getMe() async {
    try {
      final response = await apiClient.get('/auth/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post('/auth/logout');
    } catch (_) {
      // Logout vẫn xóa token local dù API lỗi
    }
  }
}
