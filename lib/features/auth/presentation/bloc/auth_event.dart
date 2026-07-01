abstract class AuthEvent {}

class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  LoginSubmitted({required this.email, required this.password});
}

class RegisterSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  final String role;
  RegisterSubmitted({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
  });
}

class AppStarted extends AuthEvent {}
