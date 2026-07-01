class ProfileEntity {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? avatar;
  final String? bio;
  final bool verified;
  final String role;

  final int budgetMin;
  final int budgetMax;
  final List<String> roomType;
  final List<String> amenities;
  final List<String> neighborhoods;

  final String noiseLevel;
  final String cleanliness;
  final String social;
  final String sleepSchedule;
  final String guestPolicy;

  final String? lifestyleArchetype;
  final int? priorityCleanliness;
  final int? prioritySocialEnvironment;
  final bool? acceptSmokingRoommates;
  final bool? acceptPets;

  ProfileEntity({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.avatar,
    this.bio,
    required this.verified,
    required this.role,
    required this.budgetMin,
    required this.budgetMax,
    required this.roomType,
    required this.amenities,
    required this.neighborhoods,
    required this.noiseLevel,
    required this.cleanliness,
    required this.social,
    required this.sleepSchedule,
    required this.guestPolicy,
    this.lifestyleArchetype,
    this.priorityCleanliness,
    this.prioritySocialEnvironment,
    this.acceptSmokingRoommates,
    this.acceptPets,
  });

  ProfileEntity copyWith({
    String? name,
    String? phone,
    String? bio,
    String? avatar,
    int? budgetMin,
    int? budgetMax,
    List<String>? roomType,
    List<String>? amenities,
    List<String>? neighborhoods,
    String? noiseLevel,
    String? cleanliness,
    String? social,
    String? sleepSchedule,
    String? guestPolicy,
    String? lifestyleArchetype,
    int? priorityCleanliness,
    int? prioritySocialEnvironment,
    bool? acceptSmokingRoommates,
    bool? acceptPets,
  }) {
    return ProfileEntity(
      id: id,
      email: email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      verified: verified,
      role: role,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      roomType: roomType ?? this.roomType,
      amenities: amenities ?? this.amenities,
      neighborhoods: neighborhoods ?? this.neighborhoods,
      noiseLevel: noiseLevel ?? this.noiseLevel,
      cleanliness: cleanliness ?? this.cleanliness,
      social: social ?? this.social,
      sleepSchedule: sleepSchedule ?? this.sleepSchedule,
      guestPolicy: guestPolicy ?? this.guestPolicy,
      lifestyleArchetype: lifestyleArchetype ?? this.lifestyleArchetype,
      priorityCleanliness: priorityCleanliness ?? this.priorityCleanliness,
      prioritySocialEnvironment:
          prioritySocialEnvironment ?? this.prioritySocialEnvironment,
      acceptSmokingRoommates:
          acceptSmokingRoommates ?? this.acceptSmokingRoommates,
      acceptPets: acceptPets ?? this.acceptPets,
    );
  }
}
