import 'package:flutter_application_kltn/features/profile/domain/entitites/profile_entities.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final ProfileEntity profile;
  ProfileLoaded(this.profile);
}

class ProfileUpdateSuccess extends ProfileState {
  final ProfileEntity profile;
  ProfileUpdateSuccess(this.profile);
}

class LogoutSuccess extends ProfileState {}

class ProfileFailure extends ProfileState {
  final String error;
  ProfileFailure(this.error);
}
