import '../../domain/entities/occupancy.dart';

abstract class OccupancyState {}

class OccupancyInitial extends OccupancyState {}

class OccupancyLoading extends OccupancyState {}

class OccupancyLoaded extends OccupancyState {
  final OccupancyResponse response;
  OccupancyLoaded({required this.response});
}

class OccupancyFailure extends OccupancyState {
  final String error;
  OccupancyFailure(this.error);
}
