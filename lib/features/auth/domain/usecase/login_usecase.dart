import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<UserEntity> execute({
    required String email,
    required String password,
  }) {
    return repository.login(email: email, password: password);
  }

  Future<UserEntity> getCurrentUser() {
    return repository.getCurrentUser();
  }
}
