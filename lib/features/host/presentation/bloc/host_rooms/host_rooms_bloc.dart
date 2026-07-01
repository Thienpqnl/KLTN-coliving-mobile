import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'host_rooms_event.dart';
import 'host_rooms_state.dart';

class HostRoomsBloc extends Bloc<HostRoomsEvent, HostRoomsState> {
  final HostRepository repository;

  HostRoomsBloc({required this.repository}) : super(HostRoomsInitial()) {
    on<FetchHostRooms>((event, emit) async {
      emit(HostRoomsLoading());
      try {
        final rooms = await repository.getHostRooms();
        emit(HostRoomsLoaded(rooms));
      } catch (e) {
        emit(HostRoomsFailure(e.toString()));
      }
    });

    on<CreateRoomEvent>((event, emit) async {
      emit(HostRoomsLoading());
      try {
        final createdRoom = await repository.createNewRoom(event.roomData);
        emit(CreateRoomSuccess(createdRoom));
      } catch (e) {
        emit(HostRoomsFailure(e.toString()));
      }
    });
    on<FetchRoomOccupancyDataEvent>((event, emit) async {
      emit(HostOccupancyDataLoading());
      try {
        final results = await Future.wait([
          repository.getRoomOccupants(event.roomId),
          repository.getRoomOccupancyHistory(event.roomId),
        ]);

        final active = results[0];
        final history = results[1];

        emit(
          HostOccupancyDataLoaded(
            activeOccupants: active,
            historyOccupants: history,
          ),
        );
      } catch (e) {
        emit(HostRoomsFailure(e.toString()));
      }
    });
    on<FetchOccupantDetailEvent>((event, emit) async {
      emit(HostOccupantDetailLoading());
      try {
        final occupant = await repository.getOccupantDetail(event.occupancyId);
        emit(HostOccupantDetailLoaded(occupant));
      } catch (e) {
        emit(HostRoomsFailure(e.toString()));
      }
    });

    on<FetchRoomDetailEvent>((event, emit) async {
      emit(HostRoomDetailLoading());
      try {
        final room = await repository.getRoomDetail(event.roomId);
        emit(HostRoomDetailLoaded(room));
      } catch (e) {
        emit(HostRoomsFailure(e.toString()));
      }
    });
  }
}
