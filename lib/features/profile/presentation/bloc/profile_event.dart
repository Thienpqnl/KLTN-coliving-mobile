import 'package:flutter_application_kltn/features/profile/domain/entitites/profile_entities.dart';

abstract class ProfileEvent {}

class FetchProfileData extends ProfileEvent {}

class UpdateProfileSubmitted extends ProfileEvent {
  final ProfileEntity updatedProfile;
  UpdateProfileSubmitted(this.updatedProfile);
}

class LogoutRequested extends ProfileEvent {}
