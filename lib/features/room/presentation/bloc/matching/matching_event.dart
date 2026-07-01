abstract class MatchingEvent {}

class FetchRoommateMatching extends MatchingEvent {
  final String userId;
  final String roomId;
  FetchRoommateMatching({required this.userId, required this.roomId});
}
