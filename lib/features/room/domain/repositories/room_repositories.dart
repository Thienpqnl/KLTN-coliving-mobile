import '../entities/room.dart';
import '../entities/ai_models.dart';

abstract class RoomRepository {
  // Backend Core APIs
  Future<List<RoomEntity>> getRooms({Map<String, dynamic>? filters});
  Future<RoomEntity> getRoomDetail(String roomId);

  // AI Service APIs
  Future<List<AIRecommendationEntity>> getAIRecommendations(
    String userId, {
    int topK,
  });
  Future<CompatibilityDetailEntity> getCompatibilityDetail(
    String userId,
    String roomId,
  );
  Future<List<RoommateMatchEntity>> getRoommateMatches(
    String userId,
    String roomId,
  );
}
