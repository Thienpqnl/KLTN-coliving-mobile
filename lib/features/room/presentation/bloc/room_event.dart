abstract class RoomEvent {}

class FetchHomeData extends RoomEvent {
  final String userId;
  FetchHomeData(this.userId);
}

class SearchRoomsTriggered extends RoomEvent {
  final Map<String, dynamic> filters;
  SearchRoomsTriggered(this.filters);
}

class GetAIRecommendationsTriggered extends RoomEvent {
  final String userId;
  GetAIRecommendationsTriggered({required this.userId});
}
