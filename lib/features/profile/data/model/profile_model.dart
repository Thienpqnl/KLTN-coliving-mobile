import 'package:flutter_application_kltn/features/profile/domain/entitites/profile_entities.dart';

class ProfileModel extends ProfileEntity {
  ProfileModel({
    required super.id,
    required super.email,
    required super.name,
    super.phone,
    super.avatar,
    super.bio,
    required super.verified,
    required super.role,
    required super.budgetMin,
    required super.budgetMax,
    required super.roomType,
    required super.amenities,
    required super.neighborhoods,
    required super.noiseLevel,
    required super.cleanliness,
    required super.social,
    required super.sleepSchedule,
    required super.guestPolicy,
    super.lifestyleArchetype,
    super.priorityCleanliness,
    super.prioritySocialEnvironment,
    super.acceptSmokingRoommates,
    super.acceptPets,
  });

  factory ProfileModel.fromJsons(
    Map<String, dynamic> profileJson,
    Map<String, dynamic> prefJson,
  ) {
    final preferredDistrict = prefJson['preferredDistrict']?.toString() ?? '';

    return ProfileModel(
      id: profileJson['id']?.toString() ?? '',
      email: profileJson['email']?.toString() ?? '',
      name:
          profileJson['fullName']?.toString() ??
          profileJson['name']?.toString() ??
          '',
      phone: profileJson['phone']?.toString(),
      avatar: profileJson['avatarUrl']?.toString(),
      bio: profileJson['address']?.toString(),
      verified: profileJson['status']?.toString() == 'ACTIVE',
      role: profileJson['role']?.toString() ?? 'CUSTOMER',

      budgetMin: _parseInt(prefJson['budgetMinVnd']),
      budgetMax: _parseInt(prefJson['budgetMaxVnd']),
      roomType: const ['private'],
      amenities: const [],
      neighborhoods: preferredDistrict.isNotEmpty
          ? [preferredDistrict]
          : ['Chưa chọn'],

      // CẬP NHẬT TẠI ĐÂY: Mapping chính xác ra các chuỗi để UI Profile xử lý điều kiện if/else dễ dàng
      noiseLevel: _mapNoiseLevel(prefJson['prioritySocialEnvironment']),
      cleanliness: _mapCleanliness(prefJson['priorityCleanliness']),
      social: _mapSocial(prefJson['prioritySocialEnvironment']),

      sleepSchedule: '10pm-6am',
      guestPolicy: prefJson['acceptSmokingRoommates'] == true
          ? 'sometimes'
          : 'no_guests',
      lifestyleArchetype:
          prefJson['lifestyleArchetype']?.toString() ?? 'Young Professional',
      priorityCleanliness: _parseInt(
        prefJson['priorityCleanliness'],
        fallback: 3,
      ),
      prioritySocialEnvironment: _parseInt(
        prefJson['prioritySocialEnvironment'],
        fallback: 3,
      ),
      acceptSmokingRoommates: prefJson['acceptSmokingRoommates'],
      acceptPets: prefJson['acceptPets'],
    );
  }

  static Map<String, dynamic> toPreferencesPayload(ProfileEntity profile) {
    return {
      'budgetMinVnd': profile.budgetMin,
      'budgetMaxVnd': profile.budgetMax,
      'preferredDistrict':
          profile.neighborhoods.isNotEmpty &&
              profile.neighborhoods.first != 'Chưa chọn'
          ? profile.neighborhoods.first
          : null,
      'lifestyleArchetype': profile.lifestyleArchetype ?? 'Young Professional',
      'priorityCleanliness': profile.priorityCleanliness ?? 3,
      'prioritySocialEnvironment': profile.prioritySocialEnvironment ?? 3,
      'acceptSmokingRoommates': profile.acceptSmokingRoommates ?? false,
      'acceptPets': profile.acceptPets ?? true,
    };
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? fallback;
  }

  static String _mapCleanliness(dynamic value) {
    final level = _parseInt(value, fallback: 3);
    return level >= 4 ? 'ưa sạch sẽ' : 'bình thường (sao cũng được)';
  }

  static String _mapSocial(dynamic value) {
    final level = _parseInt(value, fallback: 3);
    if (level <= 2) return 'thích riêng tư';
    if (level >= 4) return 'thích đông vui';
    return 'thân thiện';
  }

  static String _mapNoiseLevel(dynamic value) {
    final level = _parseInt(value, fallback: 3);
    return level <= 2 ? 'thích yên tĩnh' : 'thích sôi động';
  }
}
