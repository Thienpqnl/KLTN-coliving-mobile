import 'package:flutter_application_kltn/core/services/notification_service.dart';
import 'package:flutter_application_kltn/core/storage/token_storage.dart';
import 'package:flutter_application_kltn/features/auth/domain/usecase/register_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecase/login_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUsecase registerUseCase;
  final TokenStorage tokenStorage;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.tokenStorage,
  }) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
  }

  void _onLoginSubmitted(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await loginUseCase.execute(
        email: event.email,
        password: event.password,
      );

      await setupNotificationSubscriptions(user.id);

      emit(LoginSuccess(user: user));
    } catch (e) {
      emit(AuthFailure(errorMessage: e.toString()));
    }
  }

  void _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await registerUseCase.execute(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
        role: event.role,
      );
      emit(RegisterSuccess());
    } catch (e) {
      emit(AuthFailure(errorMessage: e.toString()));
    }
  }

  void _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await tokenStorage.getToken();
      print('token: $token');
      tokenStorage.clear();
      if (token != null && token.isNotEmpty) {
        final userEntity = await loginUseCase.getCurrentUser();
        await setupNotificationSubscriptions(userEntity.id);
        emit(LoginSuccess(user: userEntity));
      } else {
        emit(AuthFailure(errorMessage: 'Chưa đăng nhập'));
      }
    } catch (e) {
      await tokenStorage.clear();
      emit(AuthFailure(errorMessage: 'Phiên đăng nhập hết hạn'));
    }
  }

  Future<void> setupNotificationSubscriptions(String userId) async {
    final notificationService = NotificationService();
    await notificationService.registerDeviceToken(userId);
    await notificationService.subscribeToTopic('user_$userId');
  }
}
