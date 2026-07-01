import 'package:flutter_application_kltn/features/host/data/models/host_occupant_model.dart';
import 'package:flutter_application_kltn/features/room/data/model/room_model.dart';

abstract class HostRoomsState {
  const HostRoomsState();
}

class HostRoomsInitial extends HostRoomsState {}

class HostRoomsLoading extends HostRoomsState {}

class HostRoomsLoaded extends HostRoomsState {
  final List<RoomModel> rooms;
  const HostRoomsLoaded(this.rooms);
}

class CreateRoomSuccess extends HostRoomsState {
  final Map<String, dynamic> createdRoom;
  const CreateRoomSuccess(this.createdRoom);
}

class HostRoomsFailure extends HostRoomsState {
  final String error;
  const HostRoomsFailure(this.error);
}

class HostOccupancyDataLoading extends HostRoomsState {}

class HostOccupancyDataLoaded extends HostRoomsState {
  final List<HostOccupantModel> activeOccupants;
  final List<HostOccupantModel> historyOccupants;
  HostOccupancyDataLoaded({
    required this.activeOccupants,
    required this.historyOccupants,
  });
}

class HostOccupantDetailLoading extends HostRoomsState {}

class HostOccupantDetailLoaded extends HostRoomsState {
  final HostOccupantModel occupant;
  HostOccupantDetailLoaded(this.occupant);
}

class HostRoomDetailLoading extends HostRoomsState {}

class HostRoomDetailLoaded extends HostRoomsState {
  final RoomModel room;
  HostRoomDetailLoaded(this.room);
}
