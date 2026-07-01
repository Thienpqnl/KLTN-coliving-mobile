abstract class HostRoomsEvent {
  const HostRoomsEvent();
}

// Sự kiện lấy danh sách phòng trọ đã đăng
class FetchHostRooms extends HostRoomsEvent {}

// Sự kiện bấm nút đăng phòng mới
class CreateRoomEvent extends HostRoomsEvent {
  final Map<String, dynamic> roomData;
  const CreateRoomEvent(this.roomData);
}

class FetchRoomOccupancyDataEvent extends HostRoomsEvent {
  final String roomId;
  FetchRoomOccupancyDataEvent({required this.roomId});
}

class FetchOccupantDetailEvent extends HostRoomsEvent {
  final String occupancyId;
  FetchOccupantDetailEvent({required this.occupancyId});
}

class FetchRoomDetailEvent extends HostRoomsEvent {
  final String roomId;
  FetchRoomDetailEvent({required this.roomId});
}
