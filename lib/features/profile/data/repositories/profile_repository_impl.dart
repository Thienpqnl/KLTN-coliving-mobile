import 'package:flutter_application_kltn/core/network/api_client.dart';
import 'package:flutter_application_kltn/core/network/api_exception.dart';
import 'package:flutter_application_kltn/features/profile/domain/entitites/profile_entities.dart';

import '../../domain/repositories/profile_repository.dart';
import '../model/profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ApiClient apiClient;

  ProfileRepositoryImpl({required this.apiClient});
  @override
  Future<ProfileEntity> getProfile() async {
    try {
      final responses = await Future.wait([
        apiClient.get('/users/profile'),
        apiClient.get('/preferences'),
      ]);

      print('Response Profile: ${responses[0].data}');
      print('Response Preferences: ${responses[1].data}');

      // 1. Ép kiểu dữ liệu profile
      final userJson = responses[0].data['data'] as Map<String, dynamic>;

      // 2. Lấy preferences trực tiếp từ responses[1].data
      final preferences = (responses[1].data is Map<String, dynamic>)
          ? responses[1].data as Map<String, dynamic>
          : <String, dynamic>{};

      print('Parsed Preferences: $preferences');

      return ProfileModel.fromJsons(userJson, preferences);
    } catch (e) {
      print('Lỗi nghiêm trọng tại getProfile: $e');
      throw Exception(extractApiErrorMessage(e));
    }
  }

  @override
  Future<void> updateProfile(ProfileEntity profile) async {
    try {
      await apiClient.put(
        '/user/profile',
        data: {
          'fullName': profile.name,
          'phone': profile.phone,
          'address': profile.bio,
          'avatarUrl': profile.avatar,
        },
      );

      await apiClient.post(
        '/preferences',
        data: ProfileModel.toPreferencesPayload(profile),
      );
    } catch (e) {
      throw Exception(extractApiErrorMessage(e));
    }
  }
}
