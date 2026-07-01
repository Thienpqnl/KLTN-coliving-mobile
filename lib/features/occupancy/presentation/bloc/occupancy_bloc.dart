import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/occupancy_repository.dart';
import 'occupancy_event.dart';
import 'occupancy_state.dart';

class OccupancyBloc extends Bloc<OccupancyEvent, OccupancyState> {
  final OccupancyRepository repository;

  OccupancyBloc({required this.repository}) : super(OccupancyInitial()) {
    on<FetchOccupancy>((event, emit) async {
      emit(OccupancyLoading());
      try {
        final response = await repository.getOccupancy();
        emit(OccupancyLoaded(response: response));
      } catch (e) {
        emit(OccupancyFailure(e.toString()));
      }
    });
  }
}
