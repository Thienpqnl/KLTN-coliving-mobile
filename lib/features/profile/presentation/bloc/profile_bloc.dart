import 'package:flutter_application_kltn/core/storage/token_storage.dart';
import 'package:flutter_application_kltn/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;
  final TokenStorage tokenStorage; // Để xóa token khi người dùng Đăng xuất

  ProfileBloc({required this.repository, required this.tokenStorage})
    : super(ProfileInitial()) {
    on<FetchProfileData>((event, emit) async {
      emit(ProfileLoading());
      try {
        final profile = await repository.getProfile();
        emit(ProfileLoaded(profile));
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });

    on<UpdateProfileSubmitted>((event, emit) async {
      emit(ProfileLoading());
      try {
        await repository.updateProfile(event.updatedProfile);
        emit(ProfileUpdateSuccess(event.updatedProfile));
      } catch (e) {
        emit(ProfileFailure(e.toString()));
      }
    });

    on<LogoutRequested>((event, emit) async {
      await tokenStorage.clear();
      emit(LogoutSuccess());
    });
  }
}
