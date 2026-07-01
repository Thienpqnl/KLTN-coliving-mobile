class AIRecommendationEntity {
  final String roomId;
  final String title;
  final String districtId;
  final int price;
  final double recommendationScore;
  final String status;
  final String explanation;
  final ScoreBreakdown scoreBreakdown;
  final List<String> positiveReasons;
  final List<String> concerns;
  final RoomDetailsEntity roomDetails;

  AIRecommendationEntity({
    required this.roomId,
    required this.title,
    required this.districtId,
    required this.price,
    required this.recommendationScore,
    required this.status,
    required this.explanation,
    required this.scoreBreakdown,
    required this.positiveReasons,
    required this.concerns,
    required this.roomDetails,
  });

  factory AIRecommendationEntity.fromJson(Map<String, dynamic> json) {
    return AIRecommendationEntity(
      roomId: json['roomId'] ?? '',
      title: json['title'] ?? '',
      districtId: json['districtId'] ?? '',
      price: json['price'] ?? 0,
      recommendationScore:
          (json['recommendation_score'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? '',
      explanation: json['explanation'] ?? '',
      scoreBreakdown: ScoreBreakdown.fromJson(json['score_breakdown'] ?? {}),
      positiveReasons: List<String>.from(json['positive_reasons'] ?? []),
      concerns: List<String>.from(json['concerns'] ?? []),
      roomDetails: RoomDetailsEntity.fromJson(json['roomDetails'] ?? {}),
    );
  }
}

class ScoreBreakdown {
  final double finalScore;
  final double location;
  final double budget;
  final double lifestyleCompatibility;
  final double communityRating;

  ScoreBreakdown({
    required this.finalScore,
    required this.location,
    required this.budget,
    required this.lifestyleCompatibility,
    required this.communityRating,
  });

  factory ScoreBreakdown.fromJson(Map<String, dynamic> json) {
    return ScoreBreakdown(
      finalScore: (json['final_score'] as num?)?.toDouble() ?? 0.0,
      location: (json['location'] as num?)?.toDouble() ?? 0.0,
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      lifestyleCompatibility:
          (json['lifestyle_compatibility'] as num?)?.toDouble() ?? 0.0,
      communityRating: (json['community_rating'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RoomDetailsEntity {
  final String id;
  final String description;
  final String address;
  final String areaText;
  final String priceText;
  final double latitude;
  final double longitude;
  final List<RoomImageEntity> images;

  RoomDetailsEntity({
    required this.id,
    required this.description,
    required this.address,
    required this.areaText,
    required this.priceText,
    required this.latitude,
    required this.longitude,
    required this.images,
  });

  factory RoomDetailsEntity.fromJson(Map<String, dynamic> json) {
    var imageList = json['images'] as List? ?? [];
    return RoomDetailsEntity(
      id: json['id'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      areaText: json['areaText'] ?? '',
      priceText: json['priceText'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      images: imageList.map((img) => RoomImageEntity.fromJson(img)).toList(),
    );
  }
}

class RoomImageEntity {
  final String id;
  final String url;
  final int sortOrder;

  RoomImageEntity({
    required this.id,
    required this.url,
    required this.sortOrder,
  });

  factory RoomImageEntity.fromJson(Map<String, dynamic> json) {
    return RoomImageEntity(
      id: json['id'] ?? '',
      url: json['url'] ?? '',
      sortOrder: json['sortOrder'] ?? 0,
    );
  }
}

class CompatibilityDetailEntity {
  final double overallScore;
  final Map<String, dynamic> scores;
  final Map<String, dynamic> userInfo;
  final Map<String, dynamic> roomInfo;

  final String status;
  final String explanation;
  final List<dynamic> positiveReasons;
  final List<dynamic> concerns;

  CompatibilityDetailEntity({
    required this.overallScore,
    required this.scores,
    required this.userInfo,
    required this.roomInfo,
    required this.status,
    required this.explanation,
    required this.positiveReasons,
    required this.concerns,
  });
}

class RoommateMatchEntity {
  final String roommateId;
  final String roommateName;
  final double compatibilityScore;
  final List<dynamic> compatibilityReasons;
  final Map<String, dynamic> lifestyleMatch;

  RoommateMatchEntity({
    required this.roommateId,
    required this.roommateName,
    required this.compatibilityScore,
    required this.compatibilityReasons,
    required this.lifestyleMatch,
  });
}
