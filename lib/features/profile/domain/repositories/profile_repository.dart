import 'package:flutter_application_kltn/features/profile/domain/entitites/profile_entities.dart';

abstract class ProfileRepository {
  Future<ProfileEntity> getProfile();
  Future<void> updateProfile(ProfileEntity profile);
}
