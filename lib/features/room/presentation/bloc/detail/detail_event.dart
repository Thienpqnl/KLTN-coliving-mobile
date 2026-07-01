abstract class DetailEvent {}

class FetchRoomDetailData extends DetailEvent {
  final String userId;
  final String roomId;
  FetchRoomDetailData({required this.userId, required this.roomId});
}
