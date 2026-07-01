import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUsecase {
  final AuthRepository repository;

  RegisterUsecase(this.repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) {
    return repository.register(
      email: email,
      password: password,
      fullName: fullName,
      role: role,
    );
  }
}
