import 'package:flutter_application_kltn/features/host/presentation/bloc/host_bookings/host_bookings_events.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_kltn/features/host/domain/repositories/host_repository.dart';
import 'host_bookings_state.dart';

class HostBookingsBloc extends Bloc<HostBookingsEvent, HostBookingsState> {
  final HostRepository repository;
  HostBookingsBloc({required this.repository}) : super(HostBookingsInitial()) {
    print("🏗️ HostBookingsBloc CONSTRUCTOR CALLED");
    on<FetchHostDashboardData>((event, emit) async {
      print("🔥 FetchHostDashboardData event received!");
      emit(HostBookingsLoading());
      try {
        print("📡 Calling repository...");
        final data = await repository.getHostDashboardData();
        print("✅ Data loaded: ${data.bookings.length} bookings");
        emit(HostDashboardLoaded(stats: data.stats, bookings: data.bookings));
      } catch (e) {
        print("❌ Error: $e");
        emit(HostBookingsFailure(e.toString()));
      }
    });
    on<EvaluateApplicantEvent>((event, emit) async {
      emit(HostAiEvaluateLoading());
      try {
        final report = await repository.evaluateApplicant(
          event.userId,
          event.roomId,
        );
        emit(HostAiEvaluateLoaded(report));
      } catch (e) {
        emit(HostBookingsFailure(e.toString()));
      }
    });
  }
}
