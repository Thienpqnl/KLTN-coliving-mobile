import '../../../domain/entities/room.dart';
import '../../../domain/entities/ai_models.dart';

abstract class DetailState {}

class DetailInitial extends DetailState {}

class DetailLoading extends DetailState {}

class RoomDetailLoaded extends DetailState {
  final RoomEntity room;
  final CompatibilityDetailEntity compatibility;
  RoomDetailLoaded({required this.room, required this.compatibility});
}

class DetailFailure extends DetailState {
  final String error;
  DetailFailure(this.error);
}
