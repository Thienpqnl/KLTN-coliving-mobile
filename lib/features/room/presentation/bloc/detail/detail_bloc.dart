import 'package:flutter_application_kltn/features/room/domain/repositories/room_repositories.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/detail/detail_event.dart';
import 'package:flutter_application_kltn/features/room/presentation/bloc/detail/detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DetailBloc extends Bloc<DetailEvent, DetailState> {
  final RoomRepository repository;

  DetailBloc({required this.repository}) : super(DetailInitial()) {
    on<FetchRoomDetailData>((event, emit) async {
      emit(DetailLoading());
      try {
        final room = await repository.getRoomDetail(event.roomId);
        final comp = await repository.getCompatibilityDetail(
          event.userId,
          event.roomId,
        );
        emit(RoomDetailLoaded(room: room, compatibility: comp));
      } catch (e) {
        emit(DetailFailure(e.toString()));
      }
    });
  }
}
