import 'package:flutter_application_kltn/core/storage/token_storage.dart';
import 'package:flutter_application_kltn/features/auth/data/datasource/auth_remote_datasource.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final loginModel = await remoteDataSource.login(
      email: email,
      password: password,
    );
    await tokenStorage.saveToken(loginModel.token);
    return loginModel.user;
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final loginModel = await remoteDataSource.register(
      email: email,
      password: password,
      fullName: fullName,
      role: role,
    );
    await tokenStorage.saveToken(loginModel.token);
    return loginModel.user;
  }

  @override
  Future<UserEntity> getCurrentUser() {
    return remoteDataSource.getMe();
  }

  @override
  Future<void> logout() async {
    await remoteDataSource.logout();
    await tokenStorage.clear();
  }
}
