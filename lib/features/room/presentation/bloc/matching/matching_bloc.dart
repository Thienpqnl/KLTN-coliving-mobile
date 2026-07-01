import 'package:flutter_application_kltn/features/room/domain/repositories/room_repositories.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/matching/matching_event.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/matching/matching_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MatchingBloc extends Bloc<MatchingEvent, MatchingState> {
  final RoomRepository repository;
  MatchingBloc({required this.repository}) : super(MatchingInitial()) {
    on<FetchRoommateMatching>((event, emit) async {
      emit(MatchingLoading());
      try {
        final matches = await repository.getRoommateMatches(
          event.userId,
          event.roomId,
        );
        emit(RoommateMatchingSuccess(matches));
      } catch (e) {
        emit(MatchingFailure(e.toString()));
      }
    });
  }
}
