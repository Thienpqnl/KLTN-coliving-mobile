import '../../domain/entities/shared_resource.dart';

abstract class SharedResourceState {}

class SharedResourceInitial extends SharedResourceState {}

class SharedResourceLoading extends SharedResourceState {}

class SharedResourceLoaded extends SharedResourceState {
  final List<SharedResourceEntity> resources;
  SharedResourceLoaded({required this.resources});
}

class BookingCreated extends SharedResourceState {
  final String message;
  BookingCreated({required this.message});
}

class BookingStatusUpdated extends SharedResourceState {
  final String message;
  BookingStatusUpdated({required this.message});
}

class SharedResourceFailure extends SharedResourceState {
  final String error;
  SharedResourceFailure(this.error);
}
