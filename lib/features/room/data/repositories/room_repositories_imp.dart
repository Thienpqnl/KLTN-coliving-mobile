import 'package:flutter_application_kltn/features/room/data/datasources/room_remote_datasource.dart';
import 'package:flutter_application_kltn/features/room/domain/repositories/room_repositories.dart';

import '../../domain/entities/room.dart';
import '../../domain/entities/ai_models.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RoomRemoteDataSource remoteDataSource;

  RoomRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<RoomEntity>> getRooms({Map<String, dynamic>? filters}) async {
    return remoteDataSource.fetchRooms(filters);
  }

  @override
  Future<RoomEntity> getRoomDetail(String roomId) async {
    return remoteDataSource.fetchRoomDetail(roomId);
  }

  @override
  Future<List<AIRecommendationEntity>> getAIRecommendations(
    String userId, {
    int topK = 10,
  }) async {
    try {
      final rawList = await remoteDataSource.fetchAIRecommendations(topK: topK);

      return rawList.map((json) {
        final item = json as Map<String, dynamic>;

        // Đảm bảo ép đúng kiểu dữ liệu số thực (double), nếu null thì lấy 0.0
        final scoreRaw =
            (item['recommendation_score'] as num?)?.toDouble() ?? 0.0;

        // Bạn có thể giữ nguyên score gốc (0.7792) hoặc nhân 100 tùy theo cách UI muốn hiển thị
        // Ở đây hiển thị dạng phần trăm trực quan: 77.92%
        final finalScore = scoreRaw > 1 ? scoreRaw : scoreRaw * 100;

        return AIRecommendationEntity(
          roomId: item['roomId']?.toString() ?? '',
          title: item['title']?.toString() ?? 'Phòng gợi ý AI',
          districtId: item['districtId']?.toString() ?? '',
          price: _parseInt(item['price'] ?? item['roomDetails']?['priceValue']),
          recommendationScore: finalScore,
          status: item['status']?.toString() ?? 'Phù hợp',
          explanation: item['explanation']?.toString() ?? '',
          // Mapping object con ScoreBreakdown
          scoreBreakdown: ScoreBreakdown.fromJson(
            item['score_breakdown'] ?? {},
          ),
          // Ép kiểu mảng string an toàn
          positiveReasons: List<String>.from(item['positive_reasons'] ?? []),
          concerns: List<String>.from(item['concerns'] ?? []),
          // Mapping object chi tiết phòng
          roomDetails: RoomDetailsEntity.fromJson(item['roomDetails'] ?? {}),
        );
      }).toList();
    } catch (e) {
      throw Exception('Lỗi tầng RepositoryImpl: $e');
    }
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  Future<CompatibilityDetailEntity> getCompatibilityDetail(
    String userId,
    String roomId,
  ) async {
    try {
      final res = await remoteDataSource.fetchCompatibilityDetail(roomId);
      final scoresMap = res['scores'] as Map<String, dynamic>? ?? {};
      final reasonsMap = res['reasons'] as Map<String, dynamic>? ?? {};
      final userInfoMap = res['user_info'] as Map<String, dynamic>? ?? {};
      final roomInfoMap = res['room_info'] as Map<String, dynamic>? ?? {};

      return CompatibilityDetailEntity(
        overallScore: (res['overall_score'] as num?)?.toDouble() ?? 0.0,

        scores: scoresMap,

        userInfo: userInfoMap,
        roomInfo: roomInfoMap,
        status: reasonsMap['status'] as String? ?? 'Chưa xác định',
        explanation: reasonsMap['explanation'] as String? ?? '',

        positiveReasons: reasonsMap['positive_reasons'] as List<dynamic>? ?? [],
        concerns: reasonsMap['concerns'] as List<dynamic>? ?? [],
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<RoommateMatchEntity>> getRoommateMatches(
    String userId,
    String roomId,
  ) async {
    final rawList = await remoteDataSource.fetchRoommateMatches(roomId);
    return rawList.map((json) {
      final item = json as Map<String, dynamic>;
      return RoommateMatchEntity(
        roommateId: item['roommate_id']?.toString() ?? '',
        roommateName: item['name']?.toString() ?? 'Bạn cùng phòng',
        compatibilityScore:
            ((item['compatibility_score'] as num?)?.toDouble() ?? 0) * 100,
        compatibilityReasons: List<String>.from(
          item['compatibility_reasons'] ?? [],
        ),
        lifestyleMatch: {
          'cleanliness_level': item['cleanliness_level'],
          'social_level': item['social_level'],
          'accept_smoking': item['accept_smoking'],
          'accept_pets': item['accept_pets'],
        },
      );
    }).toList();
  }
}
