import 'package:flutter_application_kltn/features/room/domain/entities/ai_models.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/room.dart';

abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class HomeDataLoaded extends RoomState {
  final List<AIRecommendationEntity> aiRecommendations;
  final List<RoomEntity> nearbyRooms;
  final bool needsPreferences;

  HomeDataLoaded({
    required this.aiRecommendations,
    required this.nearbyRooms,
    this.needsPreferences = false,
  });
}

class SearchRoomsSuccess extends RoomState {
  final List<RoomEntity> rooms;
  SearchRoomsSuccess({required this.rooms});
}

class RoomFailure extends RoomState {
  final String error;
  RoomFailure(this.error);
}

class AIRecommendationsSuccess extends RoomState {
  final List<AIRecommendationEntity> aiRecommendations;
  AIRecommendationsSuccess({required this.aiRecommendations});
}
