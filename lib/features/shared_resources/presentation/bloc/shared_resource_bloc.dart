import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/shared_resource_repository.dart';
import 'shared_resource_event.dart';
import 'shared_resource_state.dart';

class SharedResourceBloc
    extends Bloc<SharedResourceEvent, SharedResourceState> {
  final SharedResourceRepository repository;
  String? _currentRoomId;

  SharedResourceBloc({required this.repository})
    : super(SharedResourceInitial()) {
    on<FetchSharedResources>((event, emit) async {
      _currentRoomId = event.roomId;
      emit(SharedResourceLoading());
      try {
        final resources = await repository.getSharedResources(event.roomId);
        emit(SharedResourceLoaded(resources: resources));
      } catch (e) {
        emit(SharedResourceFailure(e.toString()));
      }
    });

    on<RefreshSharedResources>((event, emit) async {
      _currentRoomId = event.roomId;
      try {
        final resources = await repository.getSharedResources(event.roomId);
        emit(SharedResourceLoaded(resources: resources));
      } catch (e) {
        emit(SharedResourceFailure(e.toString()));
      }
    });

    on<CreateBooking>((event, emit) async {
      try {
        await repository.createBooking(
          resourceId: event.resourceId,
          title: event.title,
          startTime: event.startTime,
          endTime: event.endTime,
          roomId: _currentRoomId!,
        );
        emit(BookingCreated(message: 'Booking created successfully'));
        if (_currentRoomId != null) {
          final resources = await repository.getSharedResources(
            _currentRoomId!,
          );

          emit(SharedResourceLoaded(resources: resources));
        }
      } catch (e) {
        emit(SharedResourceFailure(e.toString()));
      }
    });

    on<UpdateBookingStatus>((event, emit) async {
      try {
        await repository.updateBookingStatus(event.bookingId, event.status);
        emit(
          BookingStatusUpdated(message: 'Booking status updated successfully'),
        );
        if (_currentRoomId != null) {
          final resources = await repository.getSharedResources(
            _currentRoomId!,
          );
          emit(SharedResourceLoaded(resources: resources));
        }
      } catch (e) {
        emit(SharedResourceFailure(e.toString()));
      }
    });
  }
}
