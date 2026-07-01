import '../entities/user.dart';

abstract class AuthRepository {
  Future<UserEntity> login({required String email, required String password});

  Future<UserEntity> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  });

  Future<UserEntity> getCurrentUser();

  Future<void> logout();
}
