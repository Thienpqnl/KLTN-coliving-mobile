import 'package:flutter_application_kltn/core/network/api_exception.dart';
import 'package:flutter_application_kltn/features/room/domain/entities/ai_models.dart';
import 'package:flutter_application_kltn/features/room/domain/repositories/room_repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'room_event.dart';
import 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final RoomRepository repository;

  RoomBloc({required this.repository}) : super(RoomInitial()) {
    on<FetchHomeData>((event, emit) async {
      emit(RoomLoading());
      try {
        var aiRecs = <AIRecommendationEntity>[];
        var needsPreferences = false;

        try {
          aiRecs = await repository.getAIRecommendations(event.userId);
        } on MissingPreferencesException {
          needsPreferences = true;
        }

        final nearby = await repository.getRooms(
          filters: {'status': 'AVAILABLE'},
        );
        emit(
          HomeDataLoaded(
            aiRecommendations: aiRecs,
            nearbyRooms: nearby,
            needsPreferences: needsPreferences,
          ),
        );
      } catch (e) {
        emit(RoomFailure(e.toString()));
      }
    });
    on<SearchRoomsTriggered>((event, emit) async {
      emit(RoomLoading());
      try {
        final results = await repository.getRooms(filters: event.filters);
        emit(SearchRoomsSuccess(rooms: results));
      } catch (e) {
        emit(RoomFailure(e.toString()));
      }
    });

    on<GetAIRecommendationsTriggered>((event, emit) async {
      emit(RoomLoading());
      try {
        final aiResults = await repository.getAIRecommendations(event.userId);

        emit(AIRecommendationsSuccess(aiRecommendations: aiResults));
      } catch (e) {
        emit(RoomFailure(e.toString()));
      }
    });
  }
}
